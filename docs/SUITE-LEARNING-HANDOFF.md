# Suite Learning Handoff

App: Plant Diversity · pass 3 production closeout plus 2026-08-03, 2026-10-21, 2026-10-26 and 2026-12-05 source-refresh reviews

This file is the reusable learning package for the next companion app and the final Driver Cascade synthesis.

## 2026-12-06 climate layer 2026-12-3 addendum (branch `drivers/2026-12-3`)

- Make the receipt writer require the files the app cannot run without. The stage now copies `data/climate.rds` and `data/driver_priors.csv`, `scripts/write_release_receipts.mjs` stops when either is missing, and the promote step checks the staged receipt against the promoted tree, so two builds can no longer agree on a receipt that leaves a runtime file out.
- A rule that moves into the shared layer can bring a test the app did not run before. The layer keeps SRER's October to March row as a second driver at an August survey; the app counts it in the card's second p value and says so in one sentence, and never lists it as a result of its own.
- Shiny sends a custom message at once but holds queued input updates (`nav_select()`, `updateSelectInput()`) for the end of the flush, and `busy: idle` can arrive before that flush. A browser check that clicks a tab at "<site> ready", or at the idle edge, can be switched back by the queued `nav_select("tabs", "overview")`. Wait for the input value the flush sets, or send the ready message from `session$onFlushed()`.
- Classification: `suite-platform` (receipt stage, browser-check readiness), `scientific-contract` (the survey month inside the shared layer, the counted second row). Driver disposition stays `CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE`.

## 2026-12-05 refresh-review addendum (candidate `5309cd2`, run `47556769286`)

- A fetch lane that lives on a package cache hides a dependency it can no longer resolve. The R 4.1.1 lane kept `neonUtilities` 4.x only from its cache; when the cache expired, a fresh resolve gave 2.4.3, below the token floor, and the scheduled run `47524657662` failed. The fetch now runs on the build's R 4.5.2 and dated snapshot (PR #32).
- A recorded client version can go backwards when a lane moves to a dated snapshot: this receipt says `neonUtilities 4.0.1` where October's said 4.0.2. Review it as a provenance fact and let row identity show whether it mattered; here it moved nothing.
- A test that asserts a field is absent from the committed bundles stops the first refresh that adds the field. Run `47547107958` built the candidate and then failed on "the committed SRER bundle has no survey month"; PR #34 builds both cases inside the test.
- "Content changed" is not "observations changed". The content key named only `effort:<SITE>` at all 46 sites. The review proved the rows `identical()` per site, row order included, not only equal as multisets, and said plainly that the change is one new table.
- A refresh can change what the app shows without moving a number. Filling the feed's `survey_month` lifts the climate card's hold at SRER and JORN; the review measured both cards with the app's own functions and read them in a browser before writing them anywhere.
- The review gate requires the social card and OG image bytes to change with every source family. This candidate changes neither fact the card states (RELEASE-2026, records through 2024), so no honest change exists for those two files, and the pull request stays red on them until the lead decides (a gate that accepts a dated "reviewed, unchanged" entry, or an owner override).
- New data needs its own gate. `scripts/verify_bundle.R` does not require the per-bundle `effort` table, so a later refresh without it would pass and quietly return the monsoon-desert cards to their hold.
- Two builds that agree can agree on the same wrong receipt. The refresh hashes a staging copy of `data/`, PR #33 added `data/climate.rds` to the app without adding it to the stage, and the receipt script hashes whatever it finds, so both builds wrote a runtime receipt without that file and the determinism check passed. When a PR adds a runtime file, add it to the stage in the same PR, and check the receipt against the promoted tree (`node scripts/write_release_receipts.mjs --check`) before publishing.
- Classification: `app-local` (climate card result, cover footer), `suite-platform` (fetch lane on a dated snapshot, tests that read committed bundles, the art-byte gate, the receipt stage), `scientific-contract` (the effort table and `survey_month` take effect). Driver disposition stays `CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE`; the effort table is raw material for the sampled-opportunity gate but has not been reviewed as that ledger.

## 2026-10-26 finish-pass addendum (RELEASE-2026 candidate, PR #26)

- A guard and the script it guards must share one vocabulary. The content-key step's safety pattern never allowed a colon, and `scripts/content_key.R` reports `occ:<SITE>`; the first real run stopped there. Test a guard against the script's actual output, not the example in its comment.
- Check named files, not a directory's file count. The raw-inventory check required `data/source` to hold exactly one file and would have refused the build once NEON's change log was saved beside it.
- Replay the validator on the run's own raw artifact before re-dispatching. `gh run download` of the fetched raw files and a local build plus `verify_bundle.R` found the second defect in minutes; each CI round trip costs about 30 minutes.
- De-duplicate on the columns you keep. Taking `distinct()` with `endDate` and then dropping `endDate` left exact duplicates in the bundle; distinct on the retained columns removed 5,678 occurrence and 921 ground rows and moved no headline.
- Pinning the release changed no row: the unpinned query already returned the newest release. Pin it anyway, because a citation, a DOI and a release watch need the name.
- A runner can hang in `setup-r`. When cancel does not take, force-cancel the run and rerun only the failed jobs; the fetched raw artifact stays with the run.
- Classification: `app-local`, `scientific-contract` (sampled-quadrat cover denominator, duplicate removal), `suite-platform` (release pin, change log, content key, independent oracle). Driver disposition stays `CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE`.

## 2026-10-21 refresh-review addendum

- Candidate `a9fc28fdaebd318744dadde341c0cca55a91a899` (run `39546911504`, builder `280539c8713c16b6b13d47d5916e0f50a10edd24`) changed no occurrence or ground row at any of 46 sites, yet 43 of 46 `site_index` rows moved, because it is the first full refresh built under `plant-snapshot-v2`. A contract change moves indexes without a data change, and the review must say so with before/after values (SRER 161 to 203 species, CPER 70 to 33 plots) and the row-multiset evidence, rather than letting index movement read as new ecology.
- The publisher's stale-base guard works and must stay. Run `39542458760` built the same candidate, but PR #22 merged mid-run and the publisher refused to push a branch built on an older master. Do not merge to the watched branch while a refresh is between fetch and publish; if it happens, rerun the refresh on the new base.
- The runtime receipt covers `scripts/verify_bundle.R`, so changing the validator changes the receipt. A promotion commit may touch only the four release files (`data/search_index.rds`, `www/runtime-receipt.txt`, `docs/cover-receipt.txt`, `manifest.json`); validator edits belong in their own PR first (learned on PR #20).
- The semantic post-deploy smoke must anchor on a durable marker, not on user-facing copy. A copy rewrite (the v2 overview sentence) broke the insight-marker read until PR #22 (issue #21).
- Review oracles must be parameterized, not hardcoded to the last refresh's outcome. The row oracle now takes `PDE_EXPECTED_CHANGED_SITES`; the candidate oracle had to be rewritten to plant-snapshot-v2 because it still rebuilt the retired per-plot snapshot.
- Disposition stays `CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE`.

## 2026-08-03 refresh-review addendum

- Validated candidate `374fb704c548ca830f05c46d5fab1331e0027302` proves the first complete Plant Diversity query-snapshot receipt: 46 matching bundles/index rows, a durable 46-file raw SHA-256 inventory, actual build date, explicit query interval/ID, builder commit, and honest `neonRelease=NA` because no official release was selected.
- A query cutoff is not an observation year. The request closed 2026-07-31 while retained records end in 2024; public copy and exports must preserve both facts.
- Independent row-multiset review separated serialization/order change from ecology: 43 site row families are semantically unchanged, and only JORN, KONZ, and SRER gained rows. New latest surveys can lower a current snapshot while the historical family only grows; SRER's 203→161 snapshot species is not a deletion.
- The candidate's source-provenance gap is closed, but sampled-empty opportunity, measured Driver join, independent adapter, and old/new ingestion parity remain held. Disposition stays `CONTEXT / NO DRIVER BYTE CHANGE`.
- Pull-request validation must check out `${{ github.event.pull_request.head.sha || github.sha }}`, prove `HEAD` equals that literal SHA, and use the same SHA for base comparisons and artifact names. A merge-ref check cannot authorize release bytes or human-review surfaces.

## Product lessons

1. Lead with the decision or question, not the data product name. Plant's promise is scale-aware composition and introduced-cover review.
2. A companion app must state its suite role. Plant is context; Driver is integrator.
3. “Can tell / Cannot tell” belongs at the point of interpretation and below the cover fold; the poster face should stay brief enough to invite a non-scientist in.
4. Ten equal top-level tabs are not navigation. Group destinations by user intent and preserve direct deep links/values.
5. Every interactive chart needs a non-pointer alternative. The plot table is the canonical pattern.
6. Generated hero art works best when it is openly illustrative, tied to one product-native field object, and art-directed for separate desktop/mobile crops. Do not simulate documentary evidence.
7. A social image is a tested product surface, not a placeholder.

## Science lessons

1. Register the observation opportunity before calculating the metric. Occurrence rows cannot prove sampled zeros.
2. Choose one deterministic bout per plot-year before annual aggregation.
3. Standardize effort at the plot/panel/coverage level; Chao estimators are not generic effort corrections.
4. Keep grain in the metric name and UI.
5. Route contradictory classifications to Unknown/review; do not hide them with a mode.
6. A reference list inherits its spatial lookup scope. One centroid/soil unit cannot become site truth.
7. Short per-site annual records are context, not Driver edges, even after a search-corrected p-value.
8. Composition, phenology, and standing stock are different producer signals and should have different app owners.

## Data and release lessons

1. Refresh into isolated staging and require the full expected inventory before publishing.
2. A failure collector must exit non-zero.
3. Derived output must be byte-deterministic from explicit inputs and dates, with actual build date kept separate from query cutoff and source release.
4. The manifest is an exact file/package closure, not a place to rewrite package metadata.
5. Custom Shiny message handlers require exactly one payload parameter under current Shiny.
6. Vendor essential browser dependencies; optional basemap tiles must not be confused with core data dependencies.
7. “App ready” requires a semantic Shiny connection/site-load receipt. A `no-cors` fetch proves nothing.
8. Data/codebook/provenance must be generated from the exact exported frames and fail on undocumented columns.
9. Scheduled refreshes create review candidates, never direct-to-production commits.
10. Repository receipt and upstream vintage are different facts. Use fields such as `repositoryImportedAt` and `sourceBundleCommit`; keep unknown `builtAt`, `neonRelease`, and `sourceCutoff` values as `NA`.
11. Filesystem mtimes and manifest/runtime hashes prove neither source age nor upstream release. Content hashes identify exact bytes only.
12. A query-snapshot refresh requires one complete matching receipt across every expected bundle and its index, including query/snapshot identity, raw/source digest, and builder commit.
13. A skip-download run revalidates existing bytes and receipts without stamping a workflow date or invented source metadata.
14. A real Shiny `actionButton()` keeps its label as a text node inside `.action-label`; a sibling selector cannot hide that node. For compact icon-only presentation, retain the DOM text, zero the inherited visual font size, restore the icon's `em` basis, and prove a 44 x 44 px target at the actual 390/375/361/360/320 production widths.
15. Treat 360 px as a breakpoint seam, not a synonym for 320 px. The Plant release required a full-width status track plus fixed Help and theme columns at and below 360, while 361 remained the compact flex case.
16. Separate semantic row-multiset review from byte review. Deterministic ordering and a new R serialization can change every bundle byte while only a few sites gain ecological rows; report both layers.
17. Raw-file digests track upstream byte order, not content. In the 2026-10-21 refresh all 46 raw digests (and so the receipt ID) changed while every occurrence and ground row multiset stayed equal; a new receipt ID alone is not evidence that the data changed, so pair it with a row-multiset comparison.

## Pattern to carry to every next app

- Public cover: an artistic poster face with one dominant app-native object, a 3–7 word hook, one 6–12 word plain-language promise, and one CTA. Put role, verified facts, CAN/CANNOT, methods, provenance, release receipt, source/license/independence, and suite relationships below the fold; compose and validate the 1200 x 630 social image separately.
- In-app chrome: skip link, main/nav landmarks, persistent app/data status, 44px targets, visible focus, mobile intent-grouped navigation.
- Science package: `SCIENCE-CONTRACT.md`, hard fixtures, parity test, Driver disposition.
- Release package: bundle verifier, handler/cover static gates, exact manifest closure, offline core boot, deterministic build, semantic post-deploy smoke.
- Learning package: app-local handoff plus central Driver/Suite update after promotion.

## Driver changes to make after companion promotion

- Add Plant Diversity after promotion as **descriptive query-snapshot composition & invasion context**, not a productivity or inferential vote; the complete-receipt gate is closed, while opportunity, measured join, independent adapter, and ingestion parity remain held.
- Add source-app/contract/support/release links to every accepted Driver field.
- Add the four-state disposition (`promote`, `context`, `hold`, `reject`).
- Rebuild the Driver cover as the master artistic poster, with companion field motifs converging into one cascade; keep the final composition pending the suite cover review.
- Preserve unresolved findings as visible holds rather than laundering them into a polished edge.
