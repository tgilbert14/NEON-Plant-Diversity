# Plant Diversity release and deployment runbook

Plant Diversity has two public surfaces:

- cover: <https://tgilbert14.github.io/NEON-Plant-Diversity/> from `docs/`;
- app: <https://019ee109-30ae-006e-cb3b-143afeac57e3.share.connect.posit.cloud/> on Posit Connect Cloud.

The application is bundle-only in production. Its core analysis must boot without NEON, Google Fonts, a JavaScript CDN, or any other runtime data request. Leaflet basemap tiles are optional visual context; their failure must not break tables, exports, or analysis.

This runbook does not assume that a push automatically republishes Connect content. A release is complete only after the exact promoted commit is visible in Connect and the public browser receipt passes.

## Release boundary

Before promotion, record:

- candidate commit SHA;
- R `4.5.2` and the dated package repository in `ci/app.conf`;
- plant source-receipt class and exact-family guard;
- either the registered legacy receipt (`builtAt=NA`, `neonRelease=NA`, `sourceCutoff=NA`, with separate `repositoryImportedAt` and `sourceBundleCommit`) or a complete matching refreshed receipt with actual build date, query cutoff/snapshot ID, the pinned NEON release (`neonRelease`, from `R/plant_release.R`), raw/source digests, and builder commit;
- site, environment, reference, authority, and index inventory;
- `manifest.json` SHA-256;
- CI run URL.

The reviewed candidate identity is registered in [Plant Source Receipt](docs/PLANT-SOURCE-RECEIPT.md): candidate `5309cd24b8fda0f140371244d60480b30d61d2ef` from refresh run `47556769286` carries 46 matching `plant-source-receipt-v2` records, build date `2026-12-05`, source interval `2013-01` through `2026-11-30`, NEON release `RELEASE-2026`, receipt/raw-inventory digest `bfb265d15db10e6b8fe93ad43ee4409a171cdf442698c3c311df6e5e649c5275`, builder commit `9fa6709edc7a3dbd79a820ced30d1afc54474473`, `neonUtilities 4.0.1`, and a `snapshot_contract = plant-snapshot-v2` site index. Its occurrence and ground rows are identical to production's; it adds the per-visit `effort` table to every bundle and fills the Atlas feed's `survey_month`. Retained observations end in 2024; the query cutoff is not an observation date. The normative gates are in [Build–Test Handoff](docs/BUILD-TEST-HANDOFF.md). Do not substitute a successful local page load for the R, byte, source, deployment, or public-browser receipts.

## Candidate validation

Open a review branch and PR. The `check` workflow (`.github/workflows/check.yml`, explained in `ci/README.md`; `bash ci/local.sh` runs the same steps) must pass. It:

1. parses all R sources and sources the full application with `PDE_LIVE=0`;
2. runs `scripts/test_science_contracts.R`, the build and raw portability contracts and the UI contracts;
3. validates exactly 46 plant and 46 environment bundles plus all cross-index/reference artifacts;
4. rebuilds `data/search_index.rds` from the committed bundles and requires it to equal the committed index as an R object;
5. requires the committed runtime and cover receipts to match the files they cover (`node scripts/write_release_receipts.mjs --check`);
6. requires the manifest's file checksums to match the files, and its package names, versions and sources to match what CI installs from the dated snapshot;
7. runs the JavaScript, cover, handler-arity and shell gates, and starts the app and loads its first page.

Plant source validation must either match the canonical frozen-family SHA-256 for the legacy 46-site bytes while preserving unknown source fields as `NA`, or validate one complete identical refreshed receipt across every plant bundle and `data/site_index.rds`. Partial or mixed receipt modes are ineligible for promotion.

For this candidate, refresh run `47556769286` (`workflow_dispatch` on master at `9fa6709`, `skip_download=false`) built and validated the artifact and published it to `automation/plant-diversity-data-refresh` as `5309cd2`, replacing the unmerged 2026-11-07 candidate `33ece13` with a logged warning. The review branch `review/2026-12-candidate` carries that commit unchanged plus the review surfaces and a corrected `www/runtime-receipt.txt` with its `manifest.json` checksum: the refresh hashed a staging directory without `data/climate.rds`, so the bot's receipt left that file out (Plant Source Receipt). Until the stage copies that file, regenerate the receipt with `node ci/manifest.mjs fix` on a candidate's review branch and confirm `node scripts/write_release_receipts.mjs --check` passes. The 2026-10-26 RELEASE-2026 candidate (run `40364543238`, data commit `c5ec0be`, production since the PR #27 merge `d6a6d74`), the 2026-10-21 candidate (`a9fc28fdaebd318744dadde341c0cca55a91a899`, run `39546911504`) and the 2026-08-03 candidate (`374fb704c548ca830f05c46d5fab1331e0027302`, run `30818211291`) are rollback history. Human review compares the master and candidate row families with `scripts/review_refresh_rows.R` (`PDE_EXPECTED_CHANGED_SITES` empty here: no row family changed at any site) and reconciles all 46 bundles to the indexes with `scripts/review_refresh_candidate.R`. CI must still rerun on the literal reviewed PR head; a green merge-ref build is not a substitute.

Do not merge to master while a refresh run is between its fetch and its publish. The first dispatch of the 2026-10-21 refresh, run `39542458760`, built the same candidate, but PR #22 merged mid-run and the publisher refused to push a branch built on a stale base. That guard is correct and must stay; the fix is to rerun the refresh on the new master, as run `39546911504` did.

Derived release bytes are never edited by hand. After changing, adding or removing a published file, run `node ci/manifest.mjs fix` and commit `www/runtime-receipt.txt`, `docs/cover-receipt.txt` and `manifest.json` with the change. It runs `node scripts/write_release_receipts.mjs` first (the `PRE_FIX` line in `ci/app.conf`) and needs no R. If `check` reports a real package difference, its failed step prints the commands that fetch the manifest that run built.

## Manifest contract

File checksums need no R:

```sh
node ci/manifest.mjs fix
Rscript --vanilla scripts/verify_bundle.R
```

`scripts/write_manifest.R` regenerates the package records and runs only under the pinned R 4.5.2 closure; `check` runs it and compares names, versions and sources, ignoring build stamps.

`manifest.json` must contain every runtime file and its current checksum, including vendored browser assets and the runtime receipt. That proves deployment closure, not plant-source vintage; manifest/runtime hashes and filesystem mtimes must never populate `builtAt`, `neonRelease`, or `sourceCutoff`. Ordinary repository packages use the dated Posit Package Manager snapshot. The pinned geospatial closure preserves exact absolute source URLs: seven packages, including `wk 0.9.5`, use immutable 2026-07-15 Posit source paths, while archived `terra 1.8-50` uses its complete CRAN Archive URL. Never use a relative `CRAN/...` path or rewrite package identity/provenance to make a restore appear newer.

## Promotion

1. Merge only the green reviewed PR.
2. Verify the merge commit on `master` and record it.
3. In Connect Cloud, confirm this content points at `tgilbert14/NEON-Plant-Diversity`, the intended branch/revision, and the committed manifest.
4. If Connect does not automatically build the promoted revision, trigger the in-scope republish from the logged-in content page.
5. Inspect the dependency/build log. A host HTTP 200 or successful package install is not yet an app-health receipt.
6. Require the public `runtime-receipt.txt` and `cover-receipt.txt` to match the exact promoted candidate, then verify the app in a real browser at desktop and 390 px mobile widths. Require:
   - Shiny connection (`data-app-ready="true"`);
   - a deep-linked SRER load (`?site=SRER`) with `data-site-ready="true"`;
   - zero console errors;
   - working grouped navigation, map/list fallback, plots, accessible Lab table, and downloads.
7. Verify the Pages cover, canonical URL, local hero crops, 1200×630 social card, suite links, and mobile layout.
8. Attach screenshots, manifest hash, commit, plant source-receipt identity, deployment identifier, and workflow URLs to the release receipt.

The cover intentionally does not pre-warm or probe the app. A no-CORS request cannot establish health and creates unwanted traffic; readiness is checked after launch and in the `live` browser smoke.

## Data refresh

`.github/workflows/refresh-data.yml` creates a review candidate, never a direct production update:

1. resolve an explicit closed query cutoff, an immutable query/snapshot ID, and the pinned NEON release named once in `R/plant_release.R` (today `RELEASE-2026`, DOI 10.48443/9g4s-hq52); the fetch requests that release with `include.provisional = FALSE` and rejects any row whose `release` differs;
2. fetch exactly 46 sites on R `4.5.2` (neonUtilities 4.0.1 or newer) into empty, read-only staging, rejecting raw rows whose `siteID`/canonical `plotID` or `endDate` falls outside the requested site and source interval, and save NEON's change log for the product as `neon-change-log.json` (it becomes `data/source/neon-change-log.json`; the validator warns on entries the committed copy does not have);
3. preserve `data/source/plant-raw-SHA256SUMS.txt` plus its aggregate source digest, then build twice on R `4.5.2` in separate roots with the actual build date and builder commit recorded separately from the source cutoff;
4. compare exact derived bytes, require one complete matching receipt across all 46 bundles and `data/site_index.rds`, and rebuild completeness plus the runtime receipt;
5. preserve the separately versioned environment overlays byte-for-byte while validating their site identity/schema/ranges; do not relabel them with the plant cutoff;
6. validate the complete inventory, science contracts, app boot, cover, handlers, and manifest;
7. compare the candidate's content with the committed content (occurrence and ground rows, site and search indexes, completeness index, change log); when only receipts or checksums moved, publish nothing and say so in the run summary;
8. otherwise, and only for a run on `master`, publish the candidate to `automation/plant-diversity-data-refresh` and open or update one issue, "Plant Diversity refresh candidate awaiting review". Automation never opens the PR; a person does. The issue closes itself once the branch is no longer ahead of `master`, and gets a weekly reminder while it waits.

Fresh source-family PRs are opened as drafts. The PR CI gate remains red until human-reviewed changes cover the source receipt, science/current-status docs, Data Takeaways and Expert Review, Driver/suite handoffs, build handoff, empirical cover facts, social/OG artwork, image-provenance checksums, and cover receipt; deleting a required surface also fails. The social card SVG and `docs/og-image.png` may stay unchanged when the release and newest record year they state are still true: add a dated heading ending "(no image change)" to `docs/IMAGE-PROVENANCE.md` saying what was checked, and the gate accepts the two images as reviewed. Once the branch contains a human review path, a later scheduled run must preserve it and post a newer-candidate notice instead of force-pushing. Artifact validation alone is not permission to retain claims from the previous source family.

`skip_download=true` means revalidate the committed inputs and their unchanged receipt; it is not permission to reuse an unknown or partial cache, and it must not stamp a workflow date, invented release/cutoff, file mtime, or derived hash into source provenance. Any failed or missing site exits non-zero. Old and new bundles must never be mixed.

`NEON_TOKEN` is required only by the scheduled fetch job and belongs in GitHub Actions secrets. It is never included in the app, manifest, logs, or exports. The gate job probes a NEON data endpoint with it before any download, so a missing or rejected token fails by name. Anyone running the fetch by hand keeps `NEON_TOKEN` in `~/.Renviron`, never in the repository; `.env.example` lists every variable the scripts read, with empty values.

### Release watch

The refresh workflow's `release_watch` job reads NEON's product page each week and opens one issue, "NEON <release> available for DP1.10058.001", when NEON lists a release newer than the pin. Moving to it is a reviewed change to `R/plant_release.R` (release and DOI) followed by a full refresh through the review branch. Nothing switches releases automatically.

### Code changes that move bundle-time values

`data/site_index.rds`, the bundles and the completeness index are built by the refresh producer, never by hand. When a code change moves any of them (a snapshot, denominator or bundler change), dispatch `refresh-data.yml` from the code branch with `skip_download=false`. A run on any ref other than `master` fetches, builds twice and validates as usual, uploads `plant-diversity-refresh-<sha>`, and stops before publishing. Download that artifact, inspect it, and commit its `data/`, `data-sample/demo.rds`, `www/runtime-receipt.txt` and `manifest.json` bytes unchanged on the code branch, then run `node scripts/write_release_receipts.mjs` and `node ci/manifest.mjs fix` if `check` reports stale receipts or checksums. The PR then carries code and data together, and the refresh-review surface gate applies to it.

## Connect content variables

- `CARTO_BASEMAP_KEY`: the suite's CARTO key for the basemap tiles. Set it in Connect Cloud on this content (Settings, Variables), then republish once; variables apply on restart. It is public by design (it travels in the tile URL), so restrict it by referrer in the CARTO dashboard to `share.connect.posit.cloud`. Without it the map falls back to the keyless Esri grey basemap, capped at zoom 16, and nothing errors. Verify by checking that tile requests go to `basemaps.cartocdn.com` with a key parameter, not by an HTTP 200.

## Repository settings (owner)

- Add a ruleset on `master`: require a pull request, require the `check` check from `check.yml`, and block force pushes and deletions. The refresh publisher never targets `master`, so the workflow needs no change.
- Turn on automatic deletion of head branches after merge.

## Platform limits

Connect Cloud sends no `Content-Security-Policy`, `Strict-Transport-Security` or `frame-ancestors` header, and the repository cannot set them. The app has no sign-in and no state-changing action, so framing risk is informational; output escaping (`htmltools::htmlEscape`) is the XSS control. If a custom domain ever fronts the app, set the headers at that proxy.

## Pages publication

GitHub Pages should publish `master` / `docs`. The cover contains no runtime CDN or health probe. After a branding or claim change, rerun:

```sh
node scripts/check_cover.mjs
node scripts/write_release_receipts.mjs --check
```

Visually inspect both hero crops and `docs/og-image.png`; static metadata checks cannot judge art direction or text legibility.

## Failure and rollback

`.github/workflows/live.yml` (job `live`, through `ci/live.sh`) runs the same receipt-exact smoke on every push to `master` and on demand. It also requires the served page title `NEON Plant Diversity Explorer` and `lang="en"`.

If dependency restore, cold start, semantic readiness, site load, export parity, or cover publication fails:

1. stop promotion;
2. preserve the failed logs/artifacts and root cause;
3. restore the last known-good revision through a normal revert and Connect republish;
4. confirm public recovery with the same browser receipt;
5. add the failure and prevention rule to `docs/SUITE-LEARNING-HANDOFF.md` and the central Driver learning log.

Never overwrite a known-good release with a partially validated refresh.
