# Plant source receipt

Status: **December 2026 candidate of 2026-12-05; validated and reviewed, carried in the review PR for candidate `5309cd2`, not yet promoted**.

This receipt applies to the validated data candidate for NEON Plant Presence and Percent Cover (`DP1.10058.001`) built by refresh run `47556769286` at builder commit `9fa6709edc7a3dbd79a820ced30d1afc54474473` and published to `automation/plant-diversity-data-refresh` as candidate commit `5309cd24b8fda0f140371244d60480b30d61d2ef`. It supersedes the 2026-10-26 RELEASE-2026 receipt. Public production is master `9fa6709` (the PR #34 merge; live run `47556202729` confirmed its runtime receipt on Connect), which serves the 2026-10-26 receipt. This candidate is not production until the reviewed head passes exact-head CI, merge, Connect, Pages, export, responsive (desktop and 390/375/361/360/320), and semantic-health gates.

## Candidate identity

Every one of the 46 `data/sites/<SITE>.rds` bundles and `data/site_index.rds` carries the same embedded receipt (read from the committed bytes):

| Field | Candidate value | Meaning |
|---|---|---|
| `receipt_version` | `plant-source-receipt-v2` | complete embedded query-snapshot schema |
| `product` | `DP1.10058.001` | Plant Presence and Percent Cover |
| `built_at` | `2026-12-05` | actual bundle build date |
| `source_start` | `2013-01` | first month requested |
| `source_cutoff` | `2026-11-30` | closed query boundary; not the newest observation date |
| `source_receipt_id` | `PDE-DP1.10058.001-query-through-2026-11-30-sha256-bfb265d15db10e6b8fe93ad43ee4409a171cdf442698c3c311df6e5e649c5275` | immutable app-defined query-snapshot identity |
| `query_package` | `basic` | NEON query package |
| `neon_utilities_version` | `4.0.1` | fetch package version (was `4.0.2`; see below) |
| `source_digest` | `bfb265d15db10e6b8fe93ad43ee4409a171cdf442698c3c311df6e5e649c5275` | SHA-256 of the durable 46-line raw-file inventory |
| `builder_commit` | `9fa6709edc7a3dbd79a820ced30d1afc54474473` | exact code revision used to build the candidate |
| `neon_release` | `RELEASE-2026` | the official NEON release the fetch selected (DOI https://doi.org/10.48443/9g4s-hq52) |

`data/site_index.rds` and `data/search_index.rds` declare `snapshot_contract = plant-snapshot-v2`. The release is named once, in `R/plant_release.R`; the fetch requests it with `include.provisional = FALSE`, and the build rejects any consumed row whose `release` column differs. NEON's change log for the product is saved beside the raw files and committed as `data/source/neon-change-log.json`; the run read 19 entries, and the committed copy is byte-identical to master's.

The durable raw-source inventory is `data/source/plant-raw-SHA256SUMS.txt`: exactly 46 basename-scoped raw RDS SHA-256 entries, one per expected site. Its file SHA-256 equals `sourceDigest`. All 46 per-file digests are new. The raw files store the whole `loadByProduct` return and are run artifacts, not committed, so this review did not re-read them; the fetch runtime and the query boundary both differ from October's, and the retained rows are identical (below), so no retained observation changed.

The fetch package moved from `neonUtilities 4.0.2` to `4.0.1` because the fetch job now installs from the same dated 2026-07-15 package snapshot as the build job, on R 4.5.2 (PR #32, `532019b`). October's fetch ran on R 4.1.1 and took the newest CRAN release. 4.0.1 is the token floor the suite requires; 4.0.2 changed sensor-position stacking, which this observational product does not use, and the identical rows confirm the change moved nothing.

Refresh run `47556769286` (`workflow_dispatch` on master at `9fa6709`, `skip_download=false`, attempt 1) fetched the complete family, built it twice with identical bytes, and passed the 46 environment byte and schema checks, the independent oracle, the manifest and the offline source gate. Its content key reported `content_changed=true` with exactly one kind of change, `effort:<SITE>` at all 46 sites: no occurrence or ground content changed. The publisher force-updated the review branch from candidate `33ece13` (2026-11-07, never merged) to `5309cd2` and logged a warning for the replacement.

The bot commit's runtime receipt was wrong, and the review corrected it. The build step hashes a staging directory, and the staging step (`.github/workflows/refresh-data.yml`, the `cp -R data/env data/expected data/authority` line) does not copy `data/climate.rds`, which PR #33 added to the app. `scripts/write_release_receipts.mjs` hashes the data files it finds under that root and does not require that one, so both builds wrote the same `sha256:ab5bb6f9fd714b237b53a8ae058465e7cd7f96d7f10d63531cbdc398e392471e`: their agreement passed the determinism check, and no refresh step compares the receipt with the promoted tree. Recomputed over the candidate's own files the receipt is `sha256:99eaa1b4a49d9b8bb9622aef179a7bef20b82a350bd0d6254ff68450705231ac`; dropping `data/climate.rds` from that 162-file inventory reproduces the bot's value exactly, and the same recomputation on master reproduces master's committed receipt. The review commit wrote the corrected receipt and its `manifest.json` checksum with `node ci/manifest.mjs fix`, and `node scripts/write_release_receipts.mjs --check` passes. The review changed no data byte. Copying `data/climate.rds` into the stage, or checking the receipt after promotion, is a workflow change left to the owner. Branch `drivers/2026-12-3` (2026-12-06) does both, for `data/driver_priors.csv` as well, and the receipt script now stops when either file is missing.

Three earlier runs on 2026-12-05 did not produce this candidate. The scheduled run `47524657662` (at `8e54d0d`) failed in its fetch job; commit `532019b` records why: the R 4.1.1 fetch lane's package cache had expired, and a fresh resolve gave `neonUtilities 2.4.3`, below the token floor. After PR #32, dispatch `47541381356` (at `7acd928`) fetched through 2026-11-30, found no content change and published nothing. After the effort and climate-card PRs (#31, #33), dispatch `47547107958` (at `20f754a`) built a candidate and then stopped on a test that asserted the committed SRER bundle has no survey month ("plant_survey_month() is not the usual end month of the fixed bout's sampled visits"); PR #34 (`9fa6709`) builds both cases inside the test, and the next dispatch is the run above.

The query boundary and the observation records are different facts: retained records span 2013 to 2024 at the network level, and every one of the 46 sites still ends in 2024. RELEASE-2026 holds nothing newer for this product; provisional 2025 bouts at NEON are excluded. A later cutoff with no new rows is a newer request, not newer ecology. NEON suspended this product's field sampling for 2026 (change log 110012), and field operations at DELA ended on 2025-12-31 (change log 110614); the app shows both as notices.

## Complete-family and semantic review

The row oracle `scripts/review_refresh_rows.R` (`PDE_EXPECTED_CHANGED_SITES` empty) passed: occurrence and ground row multisets are unchanged at 46 of 46 sites, no row family changed by duplicate removal, and one retained schema covers every bundle. A direct comparison goes further: every site's `occ` and `ground` tables are `identical()` to master's, row order included. The family still holds 1,369,471 occurrence rows and 451,058 ground rows across 1,574 plots, with 5,840 species-level names (0 added, 0 removed).

The candidate oracle `scripts/review_refresh_candidate.R` (base R, no app helpers sourced) passed: 46-site identity, one bundle schema, one matching receipt across every bundle and `data/site_index.rds`, and independent plant-snapshot-v2 parity with the index. Every network total and every per-site headline is equal to production: snapshot species, plots, 400 m² richness, introduced and unknown cover, 1 m² incidence units and Chao2 at 46 of 46. `scripts/verify_bundle.R` passed on the candidate bytes.

No `site_index` value moves at any site; only its six receipt attributes changed. SRER is unchanged at 203 species / 33 plots / 9.6% introduced cover (10 introduced species): grain event 2023 bout 2 (species-area 5.5 / 12.3 / 26.7 / 42.6), cover event 2024 bout 1 over 198 sampled 1 m² quadrats (Chao2 191.9 from 157 species seen at 1 m²). JORN is unchanged at 66 / 33 / 0.2% (Chao2 46.5 from 39). The search index keeps its 7,546 taxon-site rows and site table unchanged and moves only its receipt fields. The completeness index, the 34 reference artifacts, the environment overlays, the authority file, the change log, `data/climate.rds` and `data/site_card_index.rds` are byte-identical to master.

What the candidate adds is one table. Each bundle is now `list(occ, ground, effort, meta)`: `effort` is the per-visit effort table the producer writes from this refresh on (`scripts/plant_effort_table.R`), one row per year, bout, plot and grain with the subplots that carry any raw row, the subplots NEON marked `samplingImpractical` (any value other than "OK"), those values, and the visit's end month. It holds 32,202 rows (270 at STER to 1,448 at OAES; SRER 1,320, JORN 1,378), and no raw row was excluded at the boundary. An independent base-R check found no invariant failure (grain, subplot counts, impractical count within subplots, end month inside the visit's year, 2013 to 2024) and an effort row for each of the 12,323 occurrence plot-year-bouts at 1 m². 4,333 rows (13.5%) carry at least one impractical subplot, at 42 sites (none at BLAN, HEAL, STER or TOOL; the highest share is CLBJ's 46.7%); "logistical" appears on 4,041 of them, then "management" (190), "other" (98), "location flooded" (74), "extreme weather" (12) and "location vulnerable to planned sampling" (3).

The Atlas feed `data/annual_signals.rds` keeps all 876 rows identical (46 sites, 2013 to 2024, 124 thin site-year rows, data through 2024). Its `survey_month` attribute, `NA` at all 46 sites on master, is now known at 46 of 46, measured from the effort table as the usual end month of the site's fixed bout: March at SJER, April at JORN, May at 3 sites, June at 14, July at 16, August at 6 (including SRER), September at 3 and October at 2 (DSNY, GUAN). An independent base-R recomputation agrees at 46 of 46.

The source bundle still does not preserve an explicit sampled-empty 1 m² opportunity ledger, so the receipt does not remove that estimator limitation. The effort table records which subplots were scheduled and which NEON could not sample; it has not been reviewed as that ledger.

## Superseded receipts

The 2026-10-26 RELEASE-2026 receipt (refresh run `40364543238`, data commit `c5ec0becef5e64f73cdb893b15ec5e1c7ee41d62`, on master since the PR #27 merge `d6a6d74` on 2026-12-05, which carried PR #26; production through master `9fa6709`) carried build date `2026-10-26`, cutoff `2026-09-30`, receipt ID `PDE-DP1.10058.001-query-through-2026-09-30-sha256-3e484580d6c3198cb9eff6c1e300a9da31fa18d82c91b31daae450408f19e6bc`, raw-inventory digest `3e484580d6c3198cb9eff6c1e300a9da31fa18d82c91b31daae450408f19e6bc`, builder commit `486304df47c87068386d306b597a0655351b19fc`, `neonUtilities 4.0.2` and `neonRelease=RELEASE-2026`.

The 2026-11-07 candidate `33ece13640840291ea5c63494ff54d8f0976c133` (scheduled run `42376613718`, built on master `d2b9f56` before the release pin; cutoff `2026-10-31`, raw-inventory digest `68a3746b81aa9eef1ecaf48ebd67183b4e70b69d6365d4883c461e64ba597f6d`, `neonUtilities 4.0.2`) was never merged; this candidate replaced it on the review branch.

The 2026-10-21 receipt (candidate `a9fc28fdaebd318744dadde341c0cca55a91a899`, production from the PR #23 merge `d39b8d4` until 2026-12-05) carried build date `2026-10-21`, cutoff `2026-09-30`, raw-inventory digest `d7e9e0de7d8e624cb4e4f9d6d64b4a41ae58f09ead497ce1307983b797811cc7`, builder commit `280539c8713c16b6b13d47d5916e0f50a10edd24`, `neonUtilities 4.0.2` and `neonRelease=NA` (no release was selected), from refresh run `39546911504`.

The 2026-08-03 candidate (`374fb704c548ca830f05c46d5fab1331e0027302`) carried build date `2026-08-03`, cutoff `2026-07-31`, raw-inventory digest `48167b04cc689fbcaaa3e83bdac7cc7ed1c8ac34f791e5e76d3f229862d61ac6`, builder commit `1734840a4f09e7acee356431ea1e57e9a637fb31` and `neonUtilities 4.0.1`, from scheduled run `30818211291`. These stay here as rollback history; they no longer describe the candidate.

The legacy family before them was introduced by repository commit `4ffcb24c3c1bf0dcab1f6c42fd3b9b5fe4de4e1e` on 2026-06-19 under frozen-family guard `8f967bf7d0369879d0e9d3ac1ce19717d755ae681bc8eaa6d1341c3ade1f2a8a`; its upstream build date, release, cutoff, query ID and raw-source digest were unknown. Repository dates, mtimes, manifest hashes and runtime hashes still may not substitute for upstream source fields.

## Permitted interpretation

After exact promotion, this source family may support descriptive ecological values under the registered observation, opportunity, estimator and support rules. Naming the release makes the source citable; it does not make raw richness an equal-effort national rank, turn ocular cover into ground share, create sampled-empty opportunities, establish causality or authorize a Driver vote. The survey month this candidate adds lets the app's climate card pick the stated rain season at the two monsoon-desert sites; that card stays a descriptive, short-record test.

Driver disposition remains **CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE**. An explicit opportunity ledger, a measured eligible Driver join, an independent adapter and old/new parity remain required before any ingestion decision.

## Contract for later refreshes

A later candidate is eligible only when one matching receipt is present across all 46 replacement bundles and `data/site_index.rds`. It must preserve:

1. the actual build date, separate from every source date;
2. query start/cutoff and an immutable query/snapshot identifier;
3. the pinned official NEON release from `R/plant_release.R`, with every consumed row carrying it; moving to a newer release is a reviewed change to that file (the weekly release watch opens one issue when NEON publishes one);
4. the durable per-file raw SHA-256 inventory and its content-bound aggregate `sourceDigest`;
5. builder commit, receipt schema/version, product, expected inventory, license, and failure record;
6. raw-row gates proving every consumed row belongs to the requested site and release and has a parseable `endDate` inside the registered interval;
7. NEON's change log for the product, with entries not in the committed copy reported;
8. atomic two-build, independent-oracle and exact-head validator evidence before publication; and
9. when the candidate was built after a snapshot, estimator or bundling contract change, an explicit statement that index movement is contract-driven, with the before and after index values for named sites and the row-multiset evidence that separates contract movement from data movement.

Partial, mixed, or disagreeing receipts fail closed. `skip_download=true` revalidates the committed inputs and existing receipt without changing any receipt field. It never stamps workflow time, repository time, file mtime, manifest hash, or runtime hash into source provenance. A candidate whose content equals the committed content (receipt or checksum churn only) publishes nothing.

A changed source family also triggers the human-claim gate. The review PR cannot pass until the canonical receipt, science/current-status documentation, Data Takeaways, Expert Review, Driver and suite handoffs, build handoff, empirical cover facts, social/OG artwork, image-provenance checksums, and cover receipt all carry reviewed changes. Exact artifact validation alone cannot authorize stale claims from the replaced family.
