# Plant Presence and Percent Cover: Expert Review

_NEON DP1.10058.001 · human source-family review for the December 2026 candidate `5309cd2` (built 2026-12-05)_

> **Review verdict:** the validated candidate `5309cd2` from refresh run `47556769286` carries the registered plant-snapshot-v2 estimator contract, one complete 46-site RELEASE-2026 receipt queried through 2026-11-30, and the same occurrence and ground rows as production, row for row; no headline or site-index value moves. It adds the per-visit effort table to every bundle and fills the Atlas feed's `survey_month`, which lets the climate card at SRER and JORN show a result for the first time (both suggestive). The row review and the candidate-metric oracle pass. It is eligible to proceed to literal-head CI and production review, not yet to be called deployed. Causal, productivity, health, management, equal-effort ranking, and Driver-vote claims remain out of scope.

The candidate keeps the release it was built from (RELEASE-2026, DOI 10.48443/9g4s-hq52) and NEON's change log for the product (19 entries, unchanged), so the source stays citable and NEON's own notices (the 2026 sampling suspension, the end of DELA field operations) still reach the app. The later query boundary adds no observation. The new effort table records which subplots NEON scheduled and which it could not sample; it strengthens the survey-design record, but it has not been reviewed as a sampled-empty opportunity ledger and does not manufacture survey opportunity or inference.

## Method fidelity

The app preserves the load-bearing parts of the NEON plant-diversity design:

- nested incidence at 1, 10, 100, and 400 m²;
- ocular cover only at 1 m²;
- species-level analysis separated from coarse taxonomic records;
- two labelled site events for current-state analyses (`plant-snapshot-v2`): a full-grain event for richness and species-area, a 1 m² cover event for cover-weighted figures;
- Unknown nativity retained as an explicit category;
- cover described as an overlapping relative index, never a ground-share partition.

The `snapshot_by_plot_year()` contract closes the multi-bout ambiguity for annual series. The 2026-10-18 audit found that the former per-plot `latest_snapshot()` selected 1 m²-only years at 40 of 46 sites because NEON surveys the 10 and 100 m² subplots biennially since 2019, so the current-state model was rewritten as two labelled site events (`site_snapshot()`): richness and species-area come from the latest full-grain `(year, bout)` with full-grain plots only; cover, Hill, Chao2 and the watchlist come from the latest complete 1 m² bout. Plots outside an event are reported as unsupported rather than carried forward from older years (CPER no longer keeps 36 plots last surveyed in 2013). The trade-off against a single event for everything is recorded in the science contract and the PR.

## Estimator review

### Species-area

The nested species-area curve remains the app's most direct quantity. It is computed per plot on the grain event and then summarized by scale. The 10 m² point is the mean over 10 m² subplots of each subplot's own rows plus its nested 1 m² quadrat; the former corner union merged both 10 m² subplots of a corner into a 10/20 m² mix (about +23% at SRER). The registered implementation counts only finite plot values in scale-specific `n`, and reports SD only when at least two plots support that scale.

### Chao2

Incidence-based Chao2 is the appropriate estimator family for 1 m² presence units, but the former implementation mixed a classic formula, a bias-corrected label, and an approximate interval. The promoted release registers one formula:

`S_obs + ((m - 1) / m) * Q1 * (Q1 - 1) / (2 * (Q2 + 1))`

The result is a lower-bound estimate of the 1 m² quadrat species pool; its difference from the 1 m² `S_obs` printed beside it is the estimated unseen component. It must never be read against the plot-wide species count, which includes 10 and 100 m² detections and exceeded Chao2 at 23 of 46 sites in the compare modal and PDF before this fix. `Q1`, `Q2`, `m`, and instability remain visible; no unsupported upper confidence limit is invented. It is not coverage-standardized, and its incidence-unit denominator remains limited by the absence of an explicit sampled-empty-quadrat table.

### Cover and Hill weights

Species and watchlist cover are aggregated across all known supported plots rather than only plots where the focal species occurs. Contradictory nativity records are routed to Unknown before nativity partitions are calculated. This is more defensible than present-only averaging.

One limitation remains: the bundles identify subplots through occurrence records, not through a complete survey-opportunity ledger. Known absences can contribute zero; unrecorded opportunity cannot. Hill numbers therefore remain cover-weighted descriptive profiles, not fully opportunity-standardized abundance estimates.

### Annual responses

Annual richness, total relative cover, introduced-cover share, and nativity trends use one selected bout per plot-year and recurrent plot panels. The annual richness response is mean 1 m² subplot richness per plot: the whole-plot list alternates with the biennial 10/100 m² schedule (SRER odd years 42.3, even years 16.7), so the former 400 m² annual series was a sampling-design sawtooth. The 2018, 2019 and 2026 design breaks (changeLog 16203, 16207, 110012) are drawn on every annual chart and no line crosses 2019. The environment screen requires at least 6 matched years and p < 0.10 before any pattern wording.

This is the correct contract for descriptive time series. It does not by itself solve short records, observation error, shared trends, or causal identification.

## Taxonomy, nativity, and reference review

- Coarse IDs remain available in the all-record export but are excluded from species estimands.
- A taxon recorded as both Native and Introduced is classified Unknown/review, not resolved by mode and not counted in both categories.
- USDA lower-48 nativity comparisons do not run at Alaska, Hawaiʻi, or Puerto Rico sites.
- State-occurrence matches no longer demote observed-not-reference species. Every such record remains review until per-match source, query, confidence, dataset, and license provenance are available.
- The NRCS list is explicitly scoped to one site reference coordinate and selected soil/ecological unit. It is not a site-wide expected flora.

The scientific framing follows from those constraints: reference overlap is completeness context; reference absence is not a NEON error; and observed-not-reference is a review list rather than proof of misidentification or range expansion.

## Environment review

The former seasonal Driver/Cascade interpretation has been removed from this app. The remaining environment screen is deliberately narrow:

- annual precipitation, temperature, flowering, and green-up only;
- exactly 12 non-missing monthly values per annual driver;
- recurrent plot-panel responses with one bout per plot-year;
- Spearman scans with circular-shift nulls;
- exploratory language regardless of effect size.

Fruiting intensity and incomplete seasonal aggregates are excluded. The app does not own a suite-level phenology result, does not fit a per-site causal edge, and does not promote its short annual associations to Driver.

The climate card added on 2026-12-05 (PRs #33 and #34, `R/climate.R`) is separate from this screen: each card states one driver for the site's climate setting from `data/driver_priors.csv` before any test, then tests it once against the yearly feed with thin years left out. In the monsoon desert NEON surveys in two rain seasons, so the card holds its result until the feed names the survey month. With this candidate it does. Recomputed with the app's functions on the candidate bytes and read in a browser: SRER (usual survey month August) uses July to September rain, r = +0.78 over 8 years (2016 to 2023), p = 0.019, detrended r = 0.79, interval 0.16 to 0.96, tier suggestive; JORN (April) uses October to March rain, r = +0.74 over 9 years (2015 to 2024), p = 0.028, or 0.056 across the card's two seasonal drivers, tier suggestive. Eight and nine years are short records with wide intervals; the card says "Suggestive, not settled", and that is the right reading. Neither result becomes an Atlas edge or a Driver vote. From the shared layer's version 2026-12-3 the survey month is applied inside `R/climate.R`, and at SRER the October to March row, whose season ended before the August survey, stays on the card as a second driver: the card reads "Suggestive, not settled: p = 0.019 for this one stated test and 0.036 when both seasonal drivers on this card are counted." That kept row reads opposite on its own (r = −0.82, 8 years) for an expectation written for a spring survey, so the app counts it in the second p and never lists it as a result or prints its tier (lead decision, 2026-12-05).

On 2026-12-15 (draft pull request #42) JORN's suggestive October to March result was found to belong to the spring survey with an August 2015 year in it: bout 1, JORN's fixed bout, was made in August in 2014 and 2015 and in spring from 2016 on. Every yearly series at the monsoon-desert sites now uses the late-summer survey, one visit per plot-year chosen by survey month, a rule set after both seasons had been viewed. At JORN (usual survey month September) the card uses July to September rain and finds no clear link, r = +0.37 over 8 years (2015 to 2023), p = 0.355 (printed 0.35), with October to March rain counted at r = −0.32, p = 0.47; the introduced-share card states no driver, in the shared layer's words. At SRER 2024 gains two October visits to 18 plots and joins the record: r = +0.78 over 9 years (2016 to 2024), p = 0.013, or 0.023 across both seasonal drivers, tier suggestive. A plot visited twice in late summer keeps one visit, the season's usual bout; merging both visits would put SRER 2024 at 5.62 species per quadrat (r = 0.77, p = 0.016) instead of 5.19.

## Export and parity review

The export contract is now materially stronger:

- full occurrences and the analysis snapshot are separate files;
- plot, ground, environment, expected/reference, and release provenance are separately scoped;
- the strict data dictionary is generated from the emitted frames and fails on unknown or duplicate columns;
- definitions, units, NA semantics, and estimands accompany every exported field;
- the PDF uses the same two labelled events as the app for richness, species-area, cover and Chao2.

These safeguards retain the 2026-07-19 production receipt. For the new source family, hard-assertion R fixtures, deterministic artifacts, exact manifest validation, offline sourcing, export/PDF inspection, and deployed semantic health must all rerun on the literal reviewed head before promotion.

## Plant source-provenance review

Every candidate site bundle and `data/site_index.rds` carries `plant-source-receipt-v2`: `builtAt=2026-12-05`, `sourceStart=2013-01`, `sourceCutoff=2026-11-30`, `neonRelease=RELEASE-2026`, receipt ID `PDE-DP1.10058.001-query-through-2026-11-30-sha256-bfb265d15db10e6b8fe93ad43ee4409a171cdf442698c3c311df6e5e649c5275`, raw-inventory digest `bfb265d15db10e6b8fe93ad43ee4409a171cdf442698c3c311df6e5e649c5275`, builder commit `9fa6709edc7a3dbd79a820ced30d1afc54474473`, `basic`, and `neonUtilities 4.0.1`. The durable raw inventory has exactly 46 scoped entries, all with new per-file digests, and the build rejects any consumed row from another release. `site_index.rds` and `search_index.rds` declare `snapshot_contract = plant-snapshot-v2`. The fetch package is one patch release older than October's (4.0.1, from the dated 2026-07-15 snapshot the fetch now shares with the build, against 4.0.2 from live CRAN); 4.0.1 meets the token floor, and the identical rows show the change moved nothing.

The query cutoff is a request boundary, not an observation date: retained records span 2013 to 2024, every site still ends in 2024, and NEON's provisional 2025 bouts are excluded. The 2026-10-26 RELEASE-2026 receipt (digest `3e484580d6c3198cb9eff6c1e300a9da31fa18d82c91b31daae450408f19e6bc`, production today), the 2026-10-21 receipt (digest `d7e9e0de7d8e624cb4e4f9d6d64b4a41ae58f09ead497ce1307983b797811cc7`, no release selected), the 2026-08-03 receipt (digest `48167b04cc689fbcaaa3e83bdac7cc7ed1c8ac34f791e5e76d3f229862d61ac6`) and the older legacy guard remain rollback history; the unmerged 2026-11-07 candidate `33ece13` was replaced on the review branch. Repository dates, mtimes, manifest/runtime hashes, and derived checksums remain ineligible substitutes for source fields.

The row oracle found the occurrence and ground row multisets unchanged at 46 of 46 sites under one retained schema, and every site's tables are `identical()` to master's, row order included: 1,369,471 occurrence and 451,058 ground rows across 1,574 plots, 5,840 species-level names. The refresh's own content key names one change only, `effort:<SITE>` at all 46 sites. The candidate oracle (`scripts/review_refresh_candidate.R`, base R, no app helpers sourced) passed identity, schema, receipt and plant-snapshot-v2 parity and found every network total and per-site headline equal to production; `scripts/verify_bundle.R`, which checks every headline against the independent `scripts/plant_oracle.R`, passed on the candidate bytes. The new effort table passed an independent check (no invariant failure in 32,202 rows; an effort row for each of the 12,323 occurrence plot-year-bouts at 1 m²), and the feed's `survey_month`, recomputed independently from it, agrees at 46 of 46 sites.

## Production evidence and remaining scientific limits

The candidate inventory contains 46 site bundles, plus 46 environment bundles, 34 site reference artifacts, a completeness index, the climate bundle and the site-card index that are all byte-identical to master. Refresh run `47556769286` establishes the data candidate; three earlier runs on 2026-12-05 stopped at the fetch lane's token floor (fixed by PR #32), published nothing because content had not changed, or stopped on a test that assumed the committed bundles had no survey month (fixed by PR #34). Master `9fa6709` is live on Connect with the 2026-10-26 RELEASE-2026 receipt (live run `47556202729` confirmed the exact runtime and cover receipts and passed the semantic smoke). Public/export QA still must confirm parity for the final reviewed head.

The following remain scientific limits rather than unfinished release gates:

1. an explicit sampled-opportunity artifact for empty 1 m² quadrats;
2. a measured eligible site-year Driver join and independent adapter; the source-receipt gate is satisfied by this candidate, but no Driver ingestion parity has been run;
3. a coverage-standardized cross-site estimator before any national richness ranking;
4. plot- or buffer-matched reference flora before stronger expected/observed conclusions.

Named site rankings, Chao2 values, invasion percentages, or association screens may be shown only when generated from the promoted code with their estimand, support, and query-snapshot receipt. They must not be detached from those qualifications or copied into Driver as causal, productivity, health, management, or vote-eligible evidence.

## Product honesty scorecard

| Dimension | Production assessment | Remaining condition |
|---|---|---|
| Observation model | Registered and validated | Preserve fixtures and export parity |
| Nested-scale fidelity | Repaired 2026-10-18: grain event and per-subplot 10 m² point | Preserve exact grain/support labels; regenerate `site_index` by refresh |
| Chao2 | Correctly labelled lower-bound contract | Add explicit sampled-opportunity data |
| Cover interpretation | Honest relative-index framing | Add explicit sampled-empty opportunity data |
| Nativity/QC | Conflicts and regional limits gated | Preserve authority provenance |
| Expected/reference flora | Correctly limited to one local reference | Build plot/buffer-matched references before stronger claims |
| Annual metrics | Recurrent plot-panel estimands validated | Preserve panel and bout support |
| Environment | Descriptive and non-causal; the climate card's monsoon-desert results are suggestive on 8 and 9 years | No Driver promotion from this screen or the card |
| Export/provenance | Complete 46-site RELEASE-2026 receipt, DOI and change log; raw inventory independently reconciled; per-visit effort table in every bundle | Preserve the release pin and the cutoff ≠ observation-year distinction; `verify_bundle.R` does not yet require the effort table, so a later refresh without it would pass and return the monsoon-desert cards to their hold |
| Release status | 2026-12-05 candidate `5309cd2` validated (rows identical to production, effort table and survey month added); its bot runtime receipt left out `data/climate.rds` and the review branch carries the corrected one; production is master `9fa6709` with the 2026-10-26 receipt | Require literal-head CI, export/PDF parity, merge, deploy, mobile, and post-deploy receipts; until the refresh stage copies `data/climate.rds`, every candidate's receipt needs regenerating on its review branch |

## Suite and Driver disposition

Plant Diversity is a composition context app, not a productivity or phenology authority. Its validated suite contribution may include common-grain plot richness, introduced-cover composition, cross-scale occurrence, reference completeness, and their support. After promotion these are descriptive query-snapshot context. The complete-receipt gate is closed; explicit sampled opportunity, a measured Driver join, an independent adapter, and old/new parity remain held.

The app must not contribute a productivity vote, management priority, per-site climate–richness edge, or phenology signal owned by the Phenology app. Driver disposition is **CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE** for this pass.

## Final recommendation

The December candidate's source review, row review and candidate-metric oracle pass, and its two additions (the effort table and the survey month) check out independently. It should proceed to literal-head CI and, only after a green exact reviewed commit, to merge and deployment verification. The last-known-good public release remains authoritative until app/export/PDF parity, responsive QA, Connect/Pages identity, and semantic health close. Missing sampled-empty opportunity and descriptive-only Driver status remain explicit; every later refresh must repeat the full handoff.
