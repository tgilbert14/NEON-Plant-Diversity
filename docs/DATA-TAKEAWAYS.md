# NEON Plant Diversity Explorer: Data Takeaways and Validation Status

_Human source-family review for NEON DP1.10058.001 · December 2026 candidate `5309cd2`, built 2026-12-05 (supersedes the 2026-10-26 RELEASE-2026 family)._

> **Status:** the validated candidate `5309cd2` from refresh run `47556769286` (builder `9fa6709`) carries one complete 46-site receipt and has passed the independent row review and the candidate-metric oracle. It is not yet production: master `9fa6709` (the PR #34 merge, serving the 2026-10-26 RELEASE-2026 receipt; live run `47556202729` passed) remains authoritative until the reviewed head passes CI, merge, Connect, Pages, export, responsive, and semantic-health gates in [BUILD-TEST-HANDOFF.md](BUILD-TEST-HANDOFF.md).

## What is verified in the repository

The current artifact inventory contains:

- 46 site bundles in `data/sites/`;
- 46 monthly environment bundles in `data/env/`;
- 34 site-specific NRCS reference artifacts in `data/expected/`, with unavailable sites represented separately rather than as zero overlap;
- a site index, search index, and plant authority artifact;
- hard-assertion science fixtures in `scripts/test_science_contracts.R` and bundle/release checks in `scripts/verify_bundle.R`.

These are inventory facts, not ecological findings. The candidate's 46 plant bundles and `data/site_index.rds` carry one matching [Plant Source Receipt](PLANT-SOURCE-RECEIPT.md): NEON RELEASE-2026 (DOI 10.48443/9g4s-hq52), built 2026-12-05 from a `basic` query spanning 2013-01 through closed cutoff 2026-11-30 with `neonUtilities 4.0.1`, raw-inventory digest `bfb265d15db10e6b8fe93ad43ee4409a171cdf442698c3c311df6e5e649c5275`, and builder commit `9fa6709edc7a3dbd79a820ced30d1afc54474473`. Each bundle is `list(occ, ground, effort, meta)`. `data/site_index.rds` and `data/search_index.rds` declare `snapshot_contract = plant-snapshot-v2`; `data/source/neon-change-log.json` holds NEON's change log for the product. Retained observations end in 2024, and provisional 2025 bouts at NEON are excluded.

## Candidate change review

This candidate changed no observation and no headline. The row oracle `scripts/review_refresh_rows.R` (with `PDE_EXPECTED_CHANGED_SITES` empty) found the occurrence and ground row multisets unchanged at 46 of 46 sites under one retained schema, and a direct comparison found every site's `occ` and `ground` tables `identical()` to master's, row order included: 1,369,471 occurrence rows and 451,058 ground rows across 1,574 plots, 5,840 species-level names (0 added, 0 removed), records ending in 2024 at every site. The query reached two months further (cutoff 2026-11-30) and RELEASE-2026 holds nothing newer. The candidate oracle `scripts/review_refresh_candidate.R` (base R, no app helpers sourced) passed identity, schema, receipt and plant-snapshot-v2 parity, and found every network total and every per-site headline equal to production. No `site_index` or search-index value moves, only their receipt fields; the completeness index, 34 reference artifacts, environment overlays and climate bundle are byte-identical to master's.

Two things are new. Every bundle gains the per-visit `effort` table: 32,202 plot-visit rows by grain, none excluded at the raw boundary, with an effort row for each of the 12,323 occurrence plot-year-bouts at 1 m². 4,333 rows (13.5%) record at least one subplot NEON could not sample, at 42 sites, mostly for "logistical" reasons (4,041 rows); BLAN, HEAL, STER and TOOL have none, and CLBJ has the highest share (46.7%). And the Atlas feed `data/annual_signals.rds`, whose 876 rows are unchanged, now carries `survey_month` at 46 of 46 sites (NA on master): the usual end month of each site's fixed bout, from March at SJER to October at DSNY and GUAN; an independent base-R recomputation agrees at every site.

The survey month releases the climate card at the two monsoon-desert sites, where production shows "No result is shown here yet": NEON surveys plants there twice in some years, the two surveys follow different rain seasons, and production's feed does not say which month its series falls in. Recomputed with the app's own functions on the candidate bytes and read in a browser: SRER's yearly survey is usually in August, so its species-per-quadrat card uses July to September rain, and species per quadrat was higher in years with a wetter July to September, r = +0.78 over 8 years (2016 to 2023; p = 0.019 for the one stated test, 0.036 when both seasonal drivers on the card are counted, from the shared layer's version 2026-12-3), tier suggestive. JORN's survey is usually in April, so its card uses October to March rain: r = +0.74 over 9 years (2015 to 2024; p = 0.028 for the one stated test, 0.056 across the card's two seasonal drivers), tier suggestive. At SRER no weather driver is stated for introduced plants at a late-summer survey; at JORN the introduced-share card finds no clear link (r = −0.01, p = 0.99). These are short within-site records read against one driver stated before any test: descriptive context, not an Atlas edge, and not settled.

Update, 2026-12-15 (draft pull request #42): JORN's suggestive winter-rain result above belonged to the spring survey with an August 2015 year in it. JORN's fixed bout, bout 1, was made in spring (April or May) from 2016 on, but in August in 2014 and 2015, so that series mixed seasons. From 2026-12-15 every yearly series at the monsoon-desert sites uses the late-summer survey: one visit per plot-year, July to December by its survey month in the bundle's effort table, a rule set after both seasons had been viewed. JORN's species-per-quadrat card then uses July to September rain and finds no clear link, r = +0.37 over 8 years (2015 to 2023; p = 0.355, printed 0.35), with 2014 (1 plot) and 2024 (10 plots) below the floor; winter rain, counted on the card, reads r = −0.32 (p = 0.47); the introduced-share card states no driver. SRER keeps its result with one more year: 2024 gains two October visits to 18 plots and leaves the thin years, and the card reads r = +0.78 over 9 years (2016 to 2024; p = 0.013 for the one stated test, 0.023 across both seasonal drivers), tier suggestive. The feed moves only at JORN and SRER.

The 2026-10-26 RELEASE-2026 family (duplicate removal only; six introduced-cover values moved 0.1 to 0.5 points under the sampled-quadrat denominator), the 2026-10-21 candidate (no row change, 43 of 46 index rows moved to plant-snapshot-v2, SRER 161 to 203 species) and the 2026-08-03 candidate (JORN, KONZ and SRER gaining rows under the retired per-plot latest-year snapshot) are kept only as history; the correction below says why the latest-year values were wrong.

## Production QA example: SRER

**Correction, 2026-10-18 (audit item 3, P0).** The 2026-08 review above selected each plot's latest year, and at SRER that year (2024) carries 1 m² rows only: NEON has surveyed the 10 and 100 m² subplots every other year since 2019 (changeLog 16204/16207). The former "161 species across 33 plots" and the species-area 6.5 / 8.2 / 8.2 / 17.9 were 1 m² lists under a 400 m² label; the claim that the view "retains the registered grains" was false. Forty of 46 sites were affected (988 of 1,574 current-snapshot plots had no 10/100 m² rows).

Under `plant-snapshot-v2` SRER reports two labelled events. Grain event 2023 · bout 2 · 33 plots: 203 species-level names and a species-area of 5.5 / 12.3 / 26.7 / 42.6 (the 10 m² point is the per-10 m² subplot union; the former corner union gave 15.2 by merging two 10 m² subplots). Cover event 2024 · bout 1 · 33 plots: 9.6% introduced relative cover, Chao2 191.9 from 157 species seen at 1 m². Two contrasting sites: CPER keeps its 33 plots surveyed in 2024 and drops 37 plots last surveyed in 2013/2014 (92 species at 400 m², Chao2 73.1 from 58 at 1 m², 0.4% introduced), where the old snapshot pooled 70 plots across 2013–2024 for 102 species; JORN (2024 · bout 1 · 33 plots for both events) shows 66 species at 400 m² and Chao2 46.5 beside its 1 m² count of 39, where the old compare modal printed Chao2 61.9 under a species row of 80. STER and KONA (every plot `cultivatedCrops`) no longer receive a "reference flora detected" percentage; their completeness status is "cropland: no native reference applies". The full 46-site before/after table is in the PR for this change. None of these values is an effort-standardized national rank, productivity signal, management grade, or temporal trend.

## Registered product contract

### Current-state analyses

- `snapshot_by_plot_year()` deterministically selects one bout for each plot-year and is required to be invariant to input row order.
- `site_snapshot()` selects two labelled site events: the grain event (latest year with 1, 10 and 100 m² rows; one bout; full-grain plots only) carries richness, species-area, plot lists and the Expected-vs-Observed presence set; the cover event (latest complete 1 m² bout) carries relative cover, Hill, Chao2 and the watchlist. App, PDF and exports print both labels. `latest_snapshot()` is a deprecated alias of the grain event.
- Richness always travels with its grain and its event. The nested 1, 10, 100, and 400 m² curve is a direct description of the NEON sampling design, not an interpolation; the 10 m² point is the mean over 10 m² subplots of their own rows plus the nested 1 m² quadrat.
- Chao2 is printed beside its own 1 m² S_obs and is never compared with the plot-wide species count.
- Cover is an ocular relative index from 1 m² records. Vegetation layers may overlap, so cover is never described as a fraction of ground.

### Annual analyses

- Annual plant responses first select one deterministic bout per plot-year.
- Each response is calculated at plot level and summarized over the recurrent plot panel represented in every included year.
- Annual outputs carry plot, sampling-unit, and selected-bout support. Changing plot effort is not allowed to masquerade as a temporal trend. The annual richness response is mean 1 m² subplot richness, because the biennial 10/100 m² schedule made the 400 m² series a sawtooth (SRER odd years 42.3, even years 16.7); the 2018, 2019 and 2026 design breaks are drawn on every annual chart.
- Richness is a composition measure. It is not productivity, biomass, ecosystem health, or a Driver vote.

### Estimators and QC

- Chao2 uses the registered finite-sample bias-corrected incidence formula and is reported as a lower bound. The promoted app no longer publishes the earlier classic-form estimate or an unsupported symmetric confidence interval.
- Species-area support counts only finite plot estimates at each scale; SD is unavailable when fewer than two plots support a scale.
- Contradictory Native/Introduced NEON records resolve to Unknown and remain in review rather than contributing to both categories.
- USDA nativity mismatch checks are gated outside the lower 48.
- Every observed species absent from the NRCS list remains in review. State-occurrence data cannot demote a record until exact match, query, dataset, and license provenance is bundled.
- Cross-scale introduced occurrence describes detections at different grains. It is not evidence of establishment, spread, impact, or management priority.

### Environment context

- Only annual precipitation, temperature, flowering, and green-up are registered as app-level environment context.
- An annual value requires 12 non-missing monthly values. Fruiting intensity, incomplete seasonal windows, and the former winter/monsoon per-site Driver read are excluded.
- Association screens use recurrent plot responses, complete annual windows, Spearman correlation, and circular-shift nulls that preserve response order.
- Results remain descriptive short-record co-movement. At least 6 matched years and circular-shift p < 0.10 are required before any pattern wording. No fitted line, causal wording, or per-site Driver/Cascade edge is authorized.

## Known limitations

### Sampling opportunity

The occurrence bundles do not contain an explicit table of sampled-but-vegetation-empty quadrats. Cover functions can include species zeros across known supported subplots and plots, but cannot claim complete structural-zero correction. A missing survey opportunity remains unknown, not zero. Chao2's incidence-unit count has the same opportunity limitation.

### Cross-site comparison

Raw site richness reflects site-specific plot support. Mean plot richness at the common 400 m² grain is descriptive, but no coverage-standardized cross-site estimator is registered. Chao2 is a within-sample lower bound and cannot substitute for rarefaction or coverage standardization.

### Expected/reference flora

Each current expected list comes from one site reference coordinate, one intersecting soil map unit, and its selected ecological class. It is a local comparison list, not a census of every plot or the whole site. “Reference but not detected” is completeness context, never an error finding.

### Authority provenance

The plant authority supports accepted-symbol and lower-48 nativity review, but state-occurrence provenance is not sufficient to alter review classifications. No fuzzy or undocumented geographic match is promoted as authoritative.

### Empirical validation

The candidate review compared the refreshed bundles and the complete receipt with master. The source-provenance gap stays closed: `builtAt=2026-12-05`, `sourceStart=2013-01`, `sourceCutoff=2026-11-30`, `neonRelease=RELEASE-2026`, `neonUtilitiesVersion=4.0.1`, and the immutable source receipt/raw digest `bfb265d15db10e6b8fe93ad43ee4409a171cdf442698c3c311df6e5e649c5275` are present across every bundle and index. The independent oracle reproduces SRER under plant-snapshot-v2 on the candidate bytes: 203 species and species-area 5.5 / 12.3 / 26.7 / 42.6 in grain event 2023 bout 2; 9.6% introduced and Chao2 191.9 from 157 at 1 m² over 198 sampled quadrats in cover event 2024 bout 1. The local app on these bytes shows the receipt line "records 2016 to 2024 · RELEASE-2026 · query through 2026-11-30 · receipt …9c5275" for SRER; export and PDF parity must still be confirmed on the reviewed head before promotion. Query cutoff is not observation vintage; no retained record is later than 2024.

These values may be reported only as descriptive results for the exact promoted bytes with estimand and support attached. File mtimes and manifest/runtime hashes still cannot replace source fields, and complete provenance does not repair missing sampled-empty quadrat opportunity.

## Export and reproducibility contract

The whole-site ZIP distinguishes source records from analysis frames:

- `occurrences_all.csv` retains every bundled taxon record, including coarse IDs;
- `analysis_snapshot.csv` contains the grain-event records and `cover_snapshot.csv` the cover-event records, each with its event label;
- `plots_snapshot.csv` contains plot-level snapshot estimates;
- `ground_cover_all.csv` and `environment_context.csv` remain clearly scoped as bundled context;
- expected/reference and release provenance are exported separately;
- the data dictionary is derived from emitted frames and fails on undocumented or duplicate columns. It includes definitions, types, units, NA semantics, and estimands.

The PDF must use the same snapshot as the app and exports. Bundle checksum, estimator contract, source license, and reference scope are part of the release receipt.

## What the app may and may not claim

The promoted app may describe:

- grain-specific plant composition;
- relative ocular cover and nativity composition with support;
- cross-scale occurrence as a detection/grain pattern;
- Chao2 as an incidence lower bound;
- overlap with one local NRCS ecological-site reference;
- exploratory annual environment co-movement when all support gates pass.

It may not claim:

- productivity, biomass, health, causal response, or management priority from richness or cover;
- complete sampled-zero correction;
- a site-wide expected flora;
- effort-standardized national richness rankings;
- a per-site climate-to-plant Driver edge;
- a suite-level empirical result inherited from another app.

## Release and Driver disposition

The data candidate passed refresh run `47556769286` producer/validator gates (builder `9fa6709`; three earlier runs that day stopped on the fetch lane's token floor, published nothing because content had not changed, or stopped on a test pinned to the old bundles, fixed in PRs #32 and #34), the independent 46-site row review and the candidate-metric oracle. Its runtime receipt left out `data/climate.rds`, which the refresh stage does not copy; the review branch carries the corrected receipt and changes no data byte ([Plant Source Receipt](PLANT-SOURCE-RECEIPT.md)). Exact-head CI, real app/export/PDF parity, desktop/390/375/361/360/320 review, merge, Connect/Pages identity, and semantic post-deploy health remain required before this section can be closed as production evidence. The last known-good public production release is master `9fa6709` with the 2026-10-26 RELEASE-2026 family, which reached master through the PR #27 merge `d6a6d74` (carrying PR #26) on 2026-12-05.

Driver/Cascade disposition is **CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE**. Common-grain plot richness, introduced-cover composition, cross-scale occurrence, reference completeness, support, and uncertainty may be handed off after promotion as descriptive query-snapshot context. The candidate satisfies the source-receipt gate, but ingestion and inference still require explicit sampled opportunity, a measured eligible Driver join, an independent adapter, and old/new parity. Productivity votes, per-site climate–richness edges, management inference, and phenology signals owned by the Phenology app remain excluded.
