# Plant Diversity Science Contract

Status: registered estimator contract; source-family review updated for the December 2026 candidate `5309cd2` (refresh run `47556769286`, built 2026-12-05). Public production is master `9fa6709` (the PR #34 merge, serving the 2026-10-26 RELEASE-2026 receipt; live run `47556202729` passed) until this candidate passes exact-head CI, merge, deployment, and public verification. This document is normative; UI copy, exports, PDF output, tests, and Driver handoff must agree with it. The 2026-12 effort contract (fixed bout, effort floor, sampling notes, equal-effort completeness, the Atlas annual feed) took effect with the PR #31 merge `5dde8ae` on 2026-12-05; this candidate is the first refresh built under it and the first whose bundles carry the per-visit effort table.

## Observation model

- Product: NEON Plant presence and percent cover (`DP1.10058.001`).
- Spatial grain: nested 1, 10, 100, and 400 m² incidence; ocular cover only at 1 m².
- Sampling design change: since 2019 NEON surveys the 10 and 100 m² subplots every other year (NEON changeLog 16204/16207); 1 m² quadrats are surveyed every year. A plot's latest year is therefore often a 1 m²-only year and is not a 400 m² plot list.
- Current-state unit (`plant-snapshot-v2`): two labelled site events, each one `(year, bout)` at one site with the plots surveyed in it.
  - Grain event: the site's latest year with rows at 1, 10 and 100 m²; the bout with the most full-grain plots (tie: later bout); only plots carrying all three scales. Every richness, species-area, incidence and plot-list figure uses it.
  - Cover event: the site's newest year whose best-covered bout holds at least max(3, half the grain event's plots) plots with 1 m² records; scale-1 rows only. Every cover-weighted figure (relative cover, Hill, Chao2, watchlist) uses it.
  - Mixed tables carry presence columns from the grain event and cover columns from the cover event, each labelled. No per-plot latest-year selection remains; a plot outside an event is reported as unsupported, never silently included.
  - Registered local choices: a 1 m² quadrat whose parent 10 m² subplot carries no rows still counts as one surveyed 10 m² unit whose list is its own quadrat (NEON's coarser lists need not repeat nested species; effect at most 0.12 species per site); a row with no bout belongs to an event only when nothing in that year carries a bout; nativity conflicts are resolved within each event; the grain event is the latest full-grain year even when an earlier year had more full-grain plots, and the plot count travels with every figure (ABBY 11, OAES 12, WOOD 8 full-grain plots in their latest full-grain year).
- Annual unit: one fixed bout per site for the whole record, then a plot-level response. The fixed bout is the bout with the most 1 m² plot-years at the site (tie: the later bout; `annual_fixed_bout()`). Where NEON surveys a site twice in some years, every annual value uses that bout, a plot-year without it is left out, and one line under the chart names the bout. In the committed bundles CPER, GRSM, STER and WOOD use bout 1 and OAES bout 2. Monsoon-desert sites (the climate layer's own setting, today JORN and SRER; ruling of 2026-12-15) use the late-summer survey instead: a visit belongs to a season by its survey month in the bundle's effort table (January to June spring, July to December late summer), because bout number is not season (JORN's bout 1 visits in 2014 and 2015 were made in August); a plot-year with two late-summer visits keeps the one with the season's usual bout number, and never both; a plot-year with no late-summer visit is left out; a bundle without the effort table keeps the fixed bout and says so. `annual_survey_rule()` is the one selection step: the feed, the climate card, the trends, the effort table, the PDF, the exports and the notes all read its one table, and the line under each chart at those sites reads "At monsoon-desert sites this series uses the late-summer survey, after the main rain season. The rule was set on 2026-12-15, after both seasons had been viewed." The annual richness response is mean 1 m² subplot richness, because the biennial 10/100 m² schedule would otherwise impose a sawtooth.
- Effort floor: a year is thin when its fixed-bout survey covers fewer than max(5, half the site's median plots per year) plots (`annual_plot_effort()`). A thin year is drawn as a hollow point at the mean over every plot surveyed that year, with the note "{year}: {n} plots surveyed, below this site's effort floor; not in the trend panel.", and it stays out of every trend, correlation, ranking and panel.
- Cross-year estimand: mean plot-level response over the recurrent plot panel, the plots observed in every year that passes the floor. A panel under 5 plots gives no trend; the chart says "Annual trend unavailable: too few plots were surveyed in every year."
- Design marks (`R/sampling_notes.R`, the one table behind every chart, the *How this site was sampled* view, the PDF and `sampling_notes.csv`): each lasting design change inside a chart's years is a thin dashed line (on the annual 1 m² charts, the 2019 cut from 8 to 6 quadrats per plot, changeLog 16204 and 16207); each gap is a light band (2020 COVID-19 at the sites it emptied or thinned, changeLog 17950; TOOL 2020 to 2021, 68518; YELL 2022, 68519; 2026, 110012). Labels are at most 40 characters and never overprint. No line is drawn across a gap, a thin year or 2019 (`trend_segments()`). The 2018 half-plot change (16203) touched only the 10 and 100 m² grains and is listed in the view, not drawn on the 1 m² charts.
- Cover interpretation: relative ocular index with potentially overlapping vegetation layers; never a fraction of bare ground.
- 1 m² sampling units: a plot's units in the cover event are its quadrats that carry any occurrence row (any taxon rank, coarse IDs included) or any ground-cover row in that event. A quadrat that held only bare soil, litter or rock is a sampled unit with zero plant cover. (Before 2026-10-22 only quadrats with a species-level record counted, so JORN used 155 of its 198 sampled quadrats.)
- Known opportunity limitation: a quadrat with neither a plant record nor a ground-cover record stays unknown, not zero. No function may claim a complete structural-zero correction until an explicit sampled-opportunity table exists.
- Duplicate records: the bundle drops exact duplicate rows (every retained column) at build time; the bout is the survey event, so identical records dated apart within one bout count once. Rows that still share plot, subplot, grain, year, bout and taxon with different cover stay, are summed as before, and are listed by the duplicate-record QC flag ("verify, not wrong").

## Plant source-receipt contract

The candidate plant data are a receipt-complete 46-site `DP1.10058.001` snapshot of NEON RELEASE-2026. Every site bundle and `data/site_index.rds` carries `plant-source-receipt-v2` with build date `2026-12-05`, source interval `2013-01` through closed cutoff `2026-11-30`, NEON release `RELEASE-2026` (DOI https://doi.org/10.48443/9g4s-hq52), immutable receipt ID `PDE-DP1.10058.001-query-through-2026-11-30-sha256-bfb265d15db10e6b8fe93ad43ee4409a171cdf442698c3c311df6e5e649c5275`, raw-inventory digest `bfb265d15db10e6b8fe93ad43ee4409a171cdf442698c3c311df6e5e649c5275`, builder commit `9fa6709edc7a3dbd79a820ced30d1afc54474473`, `basic` query package, and `neonUtilities 4.0.1`. Its occurrence and ground rows are identical to the 2026-10-26 family's, and no site-index value moves. See [Plant Source Receipt](PLANT-SOURCE-RECEIPT.md).

`data/site_index.rds` declares `snapshot_contract = plant-snapshot-v2`, so `scripts/verify_bundle.R` reconciles it under the two-event rule and against the independent oracle in `scripts/plant_oracle.R`, which rebuilds every headline from this text in base R without sourcing the app helpers.

The fetch selects NEON RELEASE-2026 explicitly (named once in `R/plant_release.R`) with `include.provisional = FALSE`, so `neonRelease=RELEASE-2026`, and the build rejects any consumed row from another release. NEON's change log for the product is committed beside the raw inventory; the app shows the entries that start after the records end (110012, sampling suspended for 2026; 110614, DELA field operations ended 2025-12-31). The closed 2026-11-30 cutoff states what the query requested; retained observations span 2013 to 2024 (provisional 2025 bouts at NEON are excluded) and must not be presented as 2026 observations. Repository dates, file mtimes, manifest/runtime hashes, and derived checksums remain ineligible substitutes for source fields.

After exact promotion, these bytes may support descriptive ecological values under the estimand and support rules below. A complete query receipt closes the former source-provenance hold, but does not invent sampled-empty 1 m² opportunities, standardize national effort, establish causal currentness, or authorize a Driver vote. Every later refresh must again carry one complete matching receipt across all 46 bundles and `data/site_index.rds`; revalidation without download preserves the existing receipt and never stamps new provenance.

## Registered estimands

| Estimand | Unit | Support | Permitted interpretation |
|---|---|---|---|
| Nested species-area | mean species / plot at 1, 10, 100, 400 m² (grain event) | finite plot count per scale; 10 m² = mean over 10 m² subplots of their own rows plus the nested 1 m² quadrat; 100 m² = corner union; 400 m² = plot union | grain-specific community richness |
| Plot richness | species / 400 m² plot (grain event) | full-grain plot snapshot | composition, not productivity or health |
| Site card headline | mean species per 400 m² plot (grain event), then "{S} species in {n} plots ({year})" | `mean_plot_richness` and `grain_year` in `data/site_card_index.rds`; `n_species` and `n_plots` in `data/site_index.rds` | the per-plot mean compares sites; the total grows with the plots surveyed and is shown with them |
| Native/introduced cover | mean relative ocular cover / supported plot (cover event) | supported plot and known 1 m² records | within-site composition context |
| Annual richness series | mean 1 m² subplot richness per plot over the recurrent panel of non-thin years | plot, 1 m² unit, the site's fixed bout; thin years hollow and out; design lines and gap bands drawn | descriptive registered endpoints |
| Introduced-cover annual series | mean plot share over the recurrent panel of non-thin years | plot, 1 m² unit, the site's fixed bout; thin years hollow and out | descriptive registered endpoints |
| Hill q0/q1/q2 | effective species from 1 m² cover weights | cover event | richness/evenness/dominance profile |
| Ground cover | mean ocular cover of each abiotic or canopy class over the cover event's sampled 1 m² units (a class absent from a unit counts zero), with the share of units where it was recorded | cover event units | ground context; `overstory` is a canopy layer reported apart from soil, litter, rock, biocrust and standing dead, never as a share of ground |
| Bias-corrected Chao2 | incidence lower bound (cover event) | 1 m² incidence units, uniques, doubletons; always printed as "{Chao2} from {S_obs} seen in {m} 1 m² quadrats" | total-richness floor for the 1 m² quadrat species; its gap from the 1 m² S_obs is the estimated unseen component; never compared with the plot-wide species count |
| Cross-scale introduced occurrence | plot detections at 1 vs 400 m² | plot lists at both grains | detectability/patchiness review lead |
| Expected/reference completeness | overlap with single-point NRCS list (presence from the grain event, cover from the cover event) | reference ID, coordinate, list size, grain-event plots (`n_plots`); unavailable (`NA`, status `cropland: no native reference applies`) where the sampled plots are cultivated crops | reference-list completeness context |
| Equal-effort completeness (`pct_detected_r10`) | mean share of the NRCS list found in 10 grain-event plots, over 200 random sets of 10 plots (every set when there are 200 or fewer), seeded by site code (`completeness_r10()`) | 10 or more grain-event plots; `NA` below 10 plots and where the reference does not apply | the national map colour; compares sites at equal effort |
| Annual environment association | Spearman scan over complete years | recurrent plots, complete months, at least 6 matched years | descriptive short-record co-movement only; any pattern wording requires circular-shift p < 0.10 |

## Estimator rules

### Snapshot selection

`snapshot_by_plot_year()` must be invariant to input row order. Bout selection is deterministic and exported. `site_snapshot()` returns the grain event, the cover event and their labels; `grain_snapshot()` and `cover_snapshot()` are its halves. `latest_snapshot()` is a deprecated alias of `grain_snapshot()` so no caller can obtain a 1 m²-only year under a 400 m² label. The former per-plot latest-year rule survives only as `legacy_plot_latest_snapshot()`, used by the release validator to read a `data/site_index.rds` that still declares no `snapshot_contract` attribute (bundle-time; regenerated by the next refresh). Site events must be invariant to input row order; bout ties resolve to the later bout; an all-missing bout is one unspecified bout.

### Cover denominators

The 1 m² sampling-unit denominator is determined before filtering to a focal species. Species absent from a known supported plot contribute zero at the plot aggregation step. Missing survey opportunity remains missing, not zero. Every surface that prints a species' mean cover (species table, invasive watchlist, network search index, Expected-vs-Observed buckets and their CSVs) uses this one recipe (`species_summary()`); presence-conditional means are not permitted. The denominator is the plot's sampled 1 m² units defined above. Plot-species means are not rounded before nativity or site sums (the 2 dp per-plot rounding found by the oracle on 2026-10-21 was removed on 2026-10-22); values are rounded only where they are printed. A present species whose mean is below 0.1 prints as "<0.1", never 0, and the watchlist export carries the supported-plot denominator.

### Chao2

The finite-sample bias-corrected incidence estimator is:

`S_obs + ((m - 1) / m) * Q1 * (Q1 - 1) / (2 * (Q2 + 1))`

where `m` is the number of incidence units, `Q1` uniques, and `Q2` doubletons. It is a lower-bound estimator. Unstable cases are flagged; no unsupported symmetric confidence interval is promoted as definitive. It is never labelled effort-corrected or coverage-standardized.

### QC flags

Three data-quality flags are reported, each a review lead rather than an error verdict: a NEON-versus-USDA nativity disagreement (lower 48 only), a 1 m² quadrat visit whose cover sums above 250%, and a duplicate record (one taxon recorded twice in one quadrat visit with different cover). Every flag opens its full row list in the app and exports it, and `qc_flags.csv` carries all three in the completeness-report and all-data ZIPs.

### Independent oracle

`scripts/plant_oracle.R` recomputes each headline (species count, plots, introduced cover, introduced species, the species-area curve, Chao2 and its S_obs) in base R from the contract text, without the app's helpers. `scripts/verify_bundle.R` fails when the oracle, the app helpers and `data/site_index.rds` disagree for any site.

### Cross-site comparison

Raw site richness remains visible only with support: a total is always printed with its plots and year. Mean richness per 400 m² plot is the common-grain descriptive row and leads every site card, map popup and *About this site*. Reference completeness is compared across sites only at equal effort (`pct_detected_r10`). Plot counts in search and watchlist tables read found/surveyed (n/N). A future coverage-standardized estimator requires an explicit registered implementation and fixtures; Chao2 cannot substitute for it.

### Sampling notes

`SAMPLING_NOTES` (`R/sampling_notes.R`) holds one row per dated design change, gap, plot cut or method change: `site` (a code or "all"), `start`, `end` (NA for a change that persists), `kind` (design, gap, site, method), `label` (at most 40 characters), `text` (one sentence, at most 30 words), `source_label`, `source_url`. Every row cites NEON's change log for the product or is measured from the committed bundles; a measured 2021 to 2024 plot cut with no change-log entry reads "Fewer plots surveyed (n = {n}); not explained in NEON's change log." `sampling_notes_for(site)` returns a site's rows, oldest first. `scripts/verify_bundle.R` recomputes every stated count from the bundles and fails when one moves; `scripts/test_science_contracts.R` requires a note for every thin 2020 to 2024 year. Every chart and table ZIP carries `sampling_notes.csv`; the all-data ZIP also carries `sampling_effort.csv` (plots and 1 m² quadrats per year in the fixed bout, plots at every grain, and whether the year is in the trends).

### Per-visit effort table (producer)

From the 2026-12 refresh the producer (`scripts/plant_effort_table.R`, called by `scripts/bundle_plant_data.R`) writes `effort` into every site bundle: one row per year, bout, plot and grain with the subplots that carry any raw row, the subplots NEON marked `samplingImpractical` (any value other than "OK"), the distinct impractical values, and the visit's end month. It separates a plot surveyed with no plant from one never scheduled. The app does not read the table itself and works without it; the Atlas feed reads its end month for `survey_month`, and the app's climate card reads that attribute (below). The December 2026 candidate (`5309cd2`) is the first family that carries it: 32,202 rows across the 46 bundles, none excluded at the raw boundary, 4,333 (13.5%) with at least one impractical subplot. `scripts/verify_bundle.R` checks the feed and, from 2026-12-05, requires the table with its eight columns in every bundle, so a family without it cannot quietly put the monsoon-desert climate cards back on hold.

### Atlas annual feed

`scripts/build_annual_signals.R` writes `data/annual_signals.rds` under the suite contract `neon-annual-signals-v1` (`plant_annual_signals_feed()`): a plain data frame with columns `site`, `year`, `signal`, `value`, `unit`, `effort`, `effort_unit`, `thin`, `note`, one row per site, year and signal, no row for an unsampled year. Signals: `plant_richness_m2`, mean species per 1 m² quadrat, averaged within each plot and then over every plot surveyed that year in the site's fixed bout, or at monsoon-desert sites in the late-summer survey; `plant_intro_pct`, the introduced share of summed 1 m² relative cover as a mean per plot over the same plots and quadrats. `effort` is the 1 m² quadrat-visits behind the value; `thin` follows the effort floor above and its value stays filled; `note` names the fixed bout at a two-bout site ("late-summer survey only (July to December)" at a monsoon-desert site) and the floor reason on a thin row, "" otherwise. Attributes: `contract`, `product`, `release`, `data_through`, `thin_rule`, `signals` (one sentence per signal) and `survey_month` (named integer by site, the usual end month of the survey the feed uses, measured from the bundle's effort table; `NA` before the first refresh that wrote the table, and known at 46 of 46 sites from the December 2026 candidate; SRER 8 and JORN 9 under the late-summer rule, JORN 4 before it). The app's climate card passes `survey_month` to the shared layer (`climate_driver_test(..., survey_month = )` in `R/climate.R`, version 2026-12-3), which picks the rain season at the two monsoon-desert sites: the season under way at the survey month, otherwise the one that ended most recently, counting only seasons that pair with the same year (October to March ending in it, July to September in it). A survey in July to December therefore leads with the July to September rain row for species per quadrat; the October to March row, which ended before the survey, stays as a second driver and is counted in the card's second p value, but the app never lists it as a result of its own or prints its tier, because that row is stated for a spring survey (lead decision, 2026-12-05). A survey in January to June leads with the October to March row, and the July to September row, which comes after the survey, is not tested. At a late-summer survey the winter-annual row for introduced cover states no driver and waits for a spring survey. While the month is `NA` the card shows no result there. There is no build date in the file: the same bundles give an identical object, and `ci/test.sh` fails when a rebuild is not `identical()` to the committed file. The values are plot-level means over every plot surveyed, not the app's recurrent-panel trend, so the Atlas reads them as context with the thin rows left out of every test.

### Nativity and reference authority

- Contradictory Native/Introduced NEON statuses resolve to Unknown/review.
- USDA lower-48 mismatch checks are disabled outside the lower 48.
- Fuzzy or undocumented state-occurrence matches may not demote a review record.
- The current NRCS list represents one reference coordinate/soil unit near the site centre, not every plot or the whole site flora.

### Environment context

- Annual precipitation, temperature, flowering, and green-up require 12 complete monthly values.
- Fruiting intensity and incomplete seasonal windows are excluded.
- Response years use the site's fixed bout and the recurrent plot panel of non-thin years; thin years are drawn hollow and never enter a correlation; the richness response is mean 1 m² subplot richness.
- Circular-shift nulls preserve ordered response structure. At least 6 matched years are required to scan, and any wording other than "no clear pattern" requires p < 0.10.
- The default response shown is introduced-cover share; richness is offered under its 1 m² label.
- No fitted line, causal wording, or Driver edge is allowed from this per-site screen.

## Parity requirements

For a selected site and snapshot, the following must match exactly:

- app headline values, each carrying its event label;
- report PDF values, carrying the same two labels;
- `analysis_snapshot.csv` (grain event), `cover_snapshot.csv` (cover event) and `plots_snapshot.csv`;
- the annual charts, `sampling_effort.csv` and the PDF's annual figures (fixed bout, floor, panel);
- `data/annual_signals.rds` against a rebuild from the committed bundles (`identical()`);
- science fixture outputs;
- reference and provenance receipts, including the matching query-snapshot fields and durable raw-source inventory digest.

Any mismatch blocks release.

## Driver disposition

Current status: **CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE.** The candidate closes the plant source-receipt gate, but current Driver ingestion and inferential promotion remain held on explicit sampled opportunity, a measured eligible join, an independent adapter, and old/new parity. The Atlas annual feed (`data/annual_signals.rds`) is published as context under `neon-annual-signals-v1`; it does not lift this hold.

Eligible after exact promotion as descriptive query-snapshot context: common-grain plot richness, introduced-cover composition, cross-scale occurrence, reference completeness, support, and uncertainty. Excluded: productivity vote, per-site climate–richness edges, management priority, and phenology signals owned by the Phenology app.
