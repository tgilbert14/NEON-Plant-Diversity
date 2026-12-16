# NEON Plant Diversity Explorer

An independent, unofficial R/Shiny app for NEON (National Ecological Observatory Network) plant presence
and percent cover data, product [DP1.10058.001](https://data.neonscience.org/data-products/DP1.10058.001),
at 46 terrestrial field sites. Pick a site to see how many plant species its plots hold from 1 m² out to
400 m², which plants cover the most ground, how much of that cover is introduced, and how the recorded flora
compares with a soil-survey reference list. Every figure names the survey it comes from, and every view
downloads with its provenance.

[![Shiny](https://img.shields.io/badge/built%20with-Shiny-1f9bcf?logo=rstudio)](https://shiny.posit.co/)
[![R](https://img.shields.io/badge/R-4.5.2-276DC3?logo=r)](https://www.r-project.org/)
[![Data](https://img.shields.io/badge/data-NEON%20DP1.10058.001-1a7f37)](https://data.neonscience.org/data-products/DP1.10058.001)

**Live:** the [app on Posit Connect Cloud](https://019ee109-30ae-006e-cb3b-143afeac57e3.share.connect.posit.cloud/)
and its [cover page](https://tgilbert14.github.io/NEON-Plant-Diversity/). In the NEON explorer suite this app
covers plant composition and invasion; the
[NEON Cross-Product Response Atlas](https://tgilbert14.github.io/NEON-Driver-Cascade/) ties the suite together.

![The app's first screen: the Plant Diversity Explorer header, the question "How much can one square hold?" beside an illustration of nested square survey frames in a grassland, a Pick a place button, and the line "NEON data through 2024 · RELEASE-2026 · DOI 10.48443/9g4s-hq52".](assets/hero-landing.jpg)

## Use it in a minute

1. **Pick a place.** Press *Pick a place* to reach the national map. Each dot is a NEON site, sized by the
   number of sampled plots and coloured by introduced cover (or, with *Colour: completeness*, by the share of
   the NRCS reference list found in 10 plots, so sites compare at equal effort). The site cards, the popup and
   *About this site* lead with mean species per 400 m² plot, then the site total with its plots and year
   ("203 species in 33 plots (2023)"). Tap a dot and press **Explore this site →**, or choose a state and site by
   name under the map. Santa Rita Experimental Range (SRER) in Arizona is selected to start.

   ![The national site-picker map with the popup for Santa Rita Experimental Range open: 203 species, 9.6% introduced cover, top family Poaceae, and the buttons Explore this site and About this site. The state and site menus below read Arizona and SRER.](assets/step-1-pick-a-site.jpg)

2. **Read the hero band.** Four tiles sum up the site: species and plots from the latest full-grain survey
   (2023 at SRER), introduced cover from the latest 1 m² bout (2024), and the number of introduced species.
   The line under the tiles names both surveys, and each tile opens the tab that explains it. *change site*
   returns to the map; *report card (PDF)* downloads a one-page summary.

   ![The SRER hero band: 203 species, 33 plots, 9.6% introduced cover and 10 introduced species, a receipt line reading "records 2016 to 2024 · RELEASE-2026 · query through 2026-09-30", the line naming both surveys, and NEON's notice that plant sampling was suspended for 2026.](assets/step-2-site-hero.jpg)

3. **See what covers the ground.** The Overview ranks the 20 plants with the most 1 m² cover, native in green
   and introduced in rust, under a one-line summary; a short "story so far" and the site's ground cover
   follow. *Download all data* saves a ZIP of CSVs with a data dictionary, and *Compare two sites* sets another
   site beside this one.

   ![The Overview bar chart for SRER: Descurainia pinnata and Eragrostis lehmanniana (the only introduced species in the top 20, in rust) have the most mean relative cover per supported plot in the 2024 bout, followed by Larrea tridentata and Prosopis velutina. Below it, four "story so far" bullets.](assets/step-3-what-covers-the-ground.jpg)

4. **Check introduced plants.** Open **Explore → Native vs Invasive**. The line follows introduced cover
   through the survey years on the same plots every year, in one bout. A year with too few plots surveyed is
   a hollow point and stays out of the line; NEON's lasting design changes are dashed lines and its gaps light
   bands. *How this site was sampled*, under the chart, lists the plots NEON surveyed each year and the dated
   notes behind the lines. Below it, the invasive watchlist ranks introduced species by mean 1 m² cover, with
   the plots each was found in out of the plots surveyed, and the cross-scale chart compares how many plots
   each one was found in at 1 m² and anywhere in the 400 m² plot.

   ![The Native vs Invasive tab for SRER: within a recurrent panel of 30 plots, introduced plants make up 10.8% of relative cover in 2024, down from 15.4% in 2016. Dashed lines mark NEON's 2018 and 2019 design changes and the line is broken at 2019. The invasive watchlist starts with Eragrostis lehmanniana.](assets/step-4-native-vs-invasive.jpg)

5. **Compare with the reference flora.** Open **Network & QC → Expected vs Observed**. The site's species
   are matched to the NRCS reference plant community for the soil unit at the site's reference point: the
   share of reference species detected, the reference dominants found, and the species found that the list
   does not include. A reference species that was not detected reads as completeness, never as an error. At
   the bottom, each data-quality flag opens the exact rows behind it.

   ![The Expected vs Observed tab for SRER: reference community Sandy Loam 12-16" p.z. Deep (R041XC318AZ); 52% of reference species detected (26 of 50), 7 of 9 reference dominants observed, 177 species observed but not in the reference, 84% of records identified to species; then the reference flora table led by Eragrostis lehmanniana, Prosopis velutina and Muhlenbergia porteri.](assets/step-5-expected-vs-observed.jpg)

6. **Pin a plot in the Diversity Lab.** Open **Plots → Diversity Lab**. Each dot is a plot, placed by its
   species count in 400 m² and its share of introduced cover. Tap a dot to pin its card, drag the card aside,
   and press *Download (with pinned cards)* to save the chart with the cards on it.

   ![The Diversity Lab scatter for SRER's 33 plots: species per 400 m² plot (2023) against % introduced cover (2024), with median crosshairs and corner labels. Plot 026 is pinned: 41 species, 38 native and 3 introduced, 13% introduced 1 m² cover, an Open plot profile button, and a gold leader line to its dot.](assets/step-6-diversity-lab.jpg)

7. **Open one plot's profile.** Press *Open plot profile* on a pinned card, pick a plot in
   **Plots → Plot Profile**, or press *Surprise me*. The profile shows the plot's species counts, its native and
   introduced cover, its own species-area curve and its top plants, with *Save plot card (PNG)* and
   *Download plot data (CSV)*.

   ![The Plot Profile for SRER plot 019: 85 species per 400 m² (2023), 81 native, 4 introduced, 5.5% introduced 1 m² cover and 12.2 total 1 m² cover (2024); a cover bar reading 94% native; the plot's species-area curve from 1 to 400 m²; and its top plants by 1 m² cover.](assets/step-7-plot-profile.jpg)

On a phone the app stacks into one column:

<img src="assets/phone-first-screen.jpg" width="280" alt="The first screen at phone width: the header with the status and help buttons, the illustration above the question How much can one square hold?, and a full-width Pick a place button.">

## Highlights

**Richness at every survey grain.** NEON nests 1 m² quadrats inside 10 m² and 100 m² subplots inside each
400 m² plot, so the species-area curve is measured, not modelled. Beside it, the Hill-number profile shows
how evenly cover is shared, and Chao2 gives a bias-corrected lower bound for species the 1 m² quadrats missed.

![The Diversity tab for SRER: the species-area curve climbs from about 6 species per 1 m² quadrat to 43 per 400 m² plot (2023), and the Hill profile shows 157 species with cover in 2024, 48 effectively common (q1) and 25 effectively dominant (q2).](assets/diversity-profile.jpg)

**Native and introduced, with the gaps in view.** Nativity comes from NEON's own status codes, and the share of
cover with unknown status sits next to every introduced-cover figure. The watchlist and the cross-scale view
are labelled as review leads, not proof of spread or a management priority.

**Expected vs Observed.** A reference plant list from the NRCS ecological site at each site's reference point
sorts what NEON found into confirmation (expected and found), review (found, not listed) and completeness
(expected, not found), never into errors. The data-quality cross-checks (nativity review, implausible cover,
repeated records) open the rows behind every flag and download them.

**Plots on the map.** Every plot on a satellite, terrain or light basemap, sized by richness and coloured by
introduced cover or richness. The selected plot glows gold.

![The site map for SRER on satellite imagery: plot markers sized by richness and shaded by 2024 introduced cover, with the hover label for plot 003 (29 species per 400 m² in 2023, 1.6% introduced 1 m² cover in 2024).](assets/plot-map.jpg)

**Short-record context.** Each site's annual plant estimates sit beside complete co-located NEON climate and
phenology years (precipitation, air temperature, flowering, green-up). The scan reports Spearman correlations
at lags of 0 to 2 years with a circular-shift p-value over the whole search. It draws no fitted line and
never feeds the Atlas. Where nothing can be scanned (a plant signal that is the same every year, or no
context series with six matching years), the tab says which.

![The Short-record context tab for SRER: "No clear pattern" between % introduced cover and air temperature (r -0.83, 1-year lead, 6 survey years, permutation p = 0.22), marked descriptive only, with a note that this r is the largest of 3 context series × 3 screened lags.](assets/short-record-context.jpg)

**Search the network and compare sites.** *Find a species* lists every bundled site where a plant was
recorded, with its mean 1 m² cover there. *Filter sites by cover* ranks sites by introduced or native cover
share. *Compare two sites* puts two sites side by side, with richness also shown on a common 400 m² grain.

**Downloads with their provenance.** Charts save as PNG with any pinned cards, tables as CSV, the hero links a
one-page PDF report card, and the whole-site ZIP carries the records behind every number (listed under Data).

**Keyboard and phone.** Hero tiles and QC flags work from the keyboard, the plot scatter has a sortable table
version, charts redraw when their tab opens, the layout holds at 320 px wide, and animation stops when the
system asks for reduced motion.

## How the numbers work

| Number | Definition | Caveat |
| --- | --- | --- |
| Survey events | Richness, plots and the species-area curve use the latest *full-grain survey*: one year and bout with 1, 10 and 100 m² records. Cover, Hill numbers, Chao2 and the watchlist use the latest complete *1 m² bout*. | Since 2019 NEON surveys the 10 and 100 m² subplots every other year, and the two events are often different years (2023 and 2024 at SRER). Both are named in the hero band, the PDF and every export. |
| Species (hero) | Distinct species-level names in the full-grain survey across all of the site's plots. Genus-only ("sp.") and ambiguous ("A/B") records are left out. | More plots find more species, so this total is not effort-standardized. Compare sites with mean species per 400 m² plot. |
| Site cards, map popup, About | Mean species per 400 m² plot in the full-grain survey, then the total with its plots and year, for example "72.1 species per 400 m² plot" and "230 species in 10 plots (2023)" at STEI. | The per-plot mean depends on effort much less than the total, which grows with the plots NEON surveyed (STEI found 311 species in 30 plots in 2021). |
| Introduced species (hero) | Distinct species-level names with introduced status in the full-grain survey. | The same effort caveat as the species count. |
| Species-area curve | Mean species per plot at 1 m² (quadrat), 10 m² (subplot including its nested 1 m² quadrat), 100 m² (corner including its nested 10 and 1 m² records) and 400 m² (the whole plot). | Describes how mean richness changes across the measured grains. Its slope or flattening at 400 m² does not reveal total site richness or prove sampling completeness. |
| Mean cover | A species' summed 1 m² cover in a plot divided by the plot's sampled 1 m² quadrats, then averaged over supported plots, so absence from a sampled quadrat counts as zero. A quadrat holding only a coarse ID or only ground cover still counts as sampled. | Ocular layers overlap, so cover is a relative index, not a percent of ground. A quadrat with no record of any kind cannot be seen in the bundle and stays unknown, not zero. |
| Introduced cover % | Introduced species' share of summed mean 1 m² cover in the 1 m² bout. One definition serves the hero, the national picker and the plot map, and the share of cover with unknown status is printed beside it. | A relative index, not a percent of ground: a plot at 30% introduced cover has not necessarily lost 30% of its ground to introduced plants. |
| Nativity | NEON's `nativeStatusCode`: N native, I introduced, anything else unknown. A taxon recorded as both native and introduced at a site counts as unknown and goes to review. | The unknown rate is published so the invasion numbers can be read with that gap in view. |
| Hill numbers | Effective numbers of species on summed 1 m² cover: q0 = richness, q1 = exp(Shannon), q2 = inverse Simpson. Evenness = q1/q0; below 0.25 the app says a few species dominate the cover. | The weights are ocular cover with overlapping layers, so q1 and q2 are relative measures. |
| Chao2 | Bias-corrected incidence estimator over the 1 m² quadrats of the 1 m² bout: S_obs + ((m - 1)/m) × Q1(Q1 - 1)/(2(Q2 + 1)), where Q1 and Q2 count species found in exactly one and two quadrats (Chao 1987; Chao & Chiu 2016). Flagged unstable when Q2 < 3. Printed with its support, for example "102 from 93 seen in 59 1 m² quadrats". | A lower bound for the 1 m² quadrats only: compare it with the 1 m² count shown beside it, not with the plot-wide species count. No upper bound is estimated, and it does not standardize sites to equal effort or coverage. |
| Introduced cover over time | One fixed bout per site for the whole record, the bout with the most plot-years; at monsoon-desert sites (JORN, SRER) the late-summer survey, one visit per plot-year, chosen by survey month (rule set on 2026-12-15). A year with fewer plots than max(5, half the site's median plots a year) is drawn hollow and left out; each remaining year's value is the mean plot-level share over the plots observed in every remaining year (the recurrent panel), with the panel size shown. Under 5 such plots there is no trend. | Descriptive registered endpoints, not a trend test. Dashed lines mark NEON's lasting design changes and light bands its gaps; no line crosses a gap, a hollow year or 2019. |
| Watchlist | Introduced species ranked by mean 1 m² cover across supported plots (absence counts as zero), then by the number of plots where each was found, shown as found/surveyed (25/33). | A transparent reason to review a species first, not a management prescription. |
| Cross-scale occurrence | For each introduced species, the plots where it was found in 1 m² quadrats against the plots where it appeared anywhere in the 400 m² plot. | A gap can reflect detectability, spatial patchiness or sampling support. It is not a spread estimate. |
| Reference species detected | Share of the NRCS reference species list (aggregate codes dropped, synonyms collapsed to the accepted USDA symbol) found among the site's species-level records in the full-grain survey, with the plots behind it. Not reported where the plots' main land-cover class is cultivated crops. The national map is coloured by the mean share found in 10 of those plots (200 random sets of 10, or every set when there are fewer), because the full share grows with the plots surveyed; a site with under 10 plots is grey. | Completeness, never error: NEON samples about 400 m² per plot, while the reference lists a whole ecological site's potential vegetation from one reference point. When 10% or more of records are coarser than species, the share is labelled a floor. |
| Reference dominants | Species making up the top 50% of the ecological site's reference production (NRCS air-dry lb/ac at normal precipitation). | An app convention, not an NRCS designation. Forest ecological sites carry no per-species production, so dominants are not ranked there. |
| Short-record association | Spearman correlation between an annual plant estimate (the same fixed bout and recurrent panel, hollow years left out) and a complete 12-month context series at lags of 0, 1 or 2 years, with at least 6 matched years. The p-value comes from circular shifts of the plant series over the whole series × lag search (or one series' lags when a single series is chosen). Any verdict other than "no clear pattern" needs p < 0.10 and an absolute r of at least 0.45. | Descriptive only: no fitted line, and never an edge in the NEON Cross-Product Response Atlas. |

What these numbers do not establish:

- productivity, biomass, ecosystem health, impact or cause, from richness;
- percent of bare ground, from overlapping ocular cover layers;
- temporal spread, from a cross-scale occurrence gap;
- equal-effort national rankings, from raw site richness;
- a site-wide expected flora, from one NRCS reference coordinate;
- an Atlas edge, from a handful of within-site annual points.

The full rules are in the [Science Contract](docs/SCIENCE-CONTRACT.md), with the
[Data Takeaways](docs/DATA-TAKEAWAYS.md) and the [Expert Review](docs/EXPERT-REVIEW.md).

### This site's climate driver

The Diversity tab and the Native vs Invasive tab each open with one card of three lines: the site's
climate setting with one measured fact, the driver stated for that setting before any test, and what
this site's yearly record says about it. At Konza: "Grassland and savanna: a year's rain covers 87% of
evaporative demand. Expected main driver: April to September rain. No clear link yet in these 8 years,
2016 to 2023: r = +0.08, p = 0.82. A record this short can only show one beyond about r = ±0.71."

- The driver comes from a table (`data/driver_priors.csv`, version 2026-12-3 of the suite's shared
  layer `R/climate.R`) through the site's setting, which is set by rule from 30-year Daymet normals.
  Nothing on the card is chosen by its correlation. Every setting that states no driver says what it
  waits for ("Waiting for ...").
- The responses are the yearly feed: species per 1 m² quadrat and the introduced share of cover, on a
  fixed bout (the late-summer survey at monsoon-desert sites) and plot panel, with thin years left out.
- 30 of 46 sites state no weather driver for species per quadrat (perennial understory does not turn
  over year to year) and the card says so.
- In the monsoon desert (Santa Rita, Jornada) NEON surveys in spring and again after the summer rains,
  and the two surveys follow different rain seasons. Since the December 2026 refresh the feed carries
  each site's usual survey month, and the shared layer picks the season under way at that month, or else
  the one that ended most recently. Santa Rita's yearly survey is usually in August, so its card uses July
  to September rain: species per quadrat was higher in wetter years, r = +0.78 over 8 years (2016 to
  2023), suggestive, with p = 0.019 for that one stated test and 0.036 when both seasonal drivers on the
  card are counted. The second is October to March rain, which ended before the survey: it is counted in
  that p but not listed as a result, because it is stated for a spring survey. Jornada's survey is usually
  in April, so its card uses October to March rain: r = +0.74 over 9 years (2015 to 2024), suggestive, and
  April to September rain is one click away there with no clear link (r = +0.08); July to September rain
  comes after the April survey and is not tested. At Santa Rita no weather driver is stated for introduced
  plants at a late-summer survey.
- Under 6 usable years the card counts the years so far ("5 of 6 years so far.") and gives no
  correlation. A link on the card is a correlation over a short record, nothing more.

## Data

- **Product:** NEON Plant presence and percent cover,
  [DP1.10058.001](https://data.neonscience.org/data-products/DP1.10058.001), basic package.
- **Release pin:** RELEASE-2026, DOI [10.48443/9g4s-hq52](https://doi.org/10.48443/9g4s-hq52), named once in
  `R/plant_release.R`.
- **Last refresh:** the bundles were built on 2026-12-05 by refresh run `47556769286` from a query spanning
  2013-01 to the closed cutoff 2026-11-30 (neonUtilities 4.0.1). Their rows are the same as the 2026-10-26
  build's; this refresh added each bundle's per-visit effort table. Records end in 2024; NEON's provisional
  2025 bouts are not included. The full receipt is in [docs/PLANT-SOURCE-RECEIPT.md](docs/PLANT-SOURCE-RECEIPT.md).
- **Sites:** 46 of the 47 sites where NEON publishes this product. Pu'u Maka'ala (PUUM, Hawai'i) is not
  bundled yet: its nativity authority entries, NRCS reference lookup and environment overlay need their own
  build. NEON suspended field sampling for this product in 2026 (change log 110012) and ended field operations
  at Dead Lake (DELA) on 2025-12-31 (change log 110614); the app shows both as NEON notices.
- **Also bundled:** 46 co-located climate and phenology context files (`data/env/`, receipt in
  [docs/ENVIRONMENT-CONTEXT-RECEIPT.md](docs/ENVIRONMENT-CONTEXT-RECEIPT.md)), 34 NRCS reference plant lists
  with a completeness index (`data/expected/`), the USDA PLANTS nativity authority (`data/authority/`),
  NEON's change log for the product (`data/source/`), and `data/annual_signals.rds`, the annual feed for the
  Atlas (below).
- **Cite NEON as:** NEON (National Ecological Observatory Network). Plant presence and percent cover
  (DP1.10058.001), RELEASE-2026. https://doi.org/10.48443/9g4s-hq52. Dataset accessed from
  https://data.neonscience.org. CC BY 4.0.
- **Licenses:** NEON data are CC BY 4.0. NRCS reference data are U.S. federal public domain.

The whole-site ZIP (*Download all data*) holds:

- `occurrences_all.csv`: every bundled taxon record, including coarse IDs (`is_species` marks analysis eligibility);
- `analysis_snapshot.csv`: the full-grain survey behind richness, species-area and cross-scale figures;
- `cover_snapshot.csv`: the 1 m² bout behind cover, Hill numbers, Chao2 and the watchlist;
- `plots_snapshot.csv`: one row per plot, richness from the full-grain survey and cover from the 1 m² bout;
- `ground_cover_all.csv` and `environment_context.csv`;
- `expected_vs_observed.csv` and `reference_provenance.csv`, when a reference list is bundled;
- `qc_flags.csv`: every data-quality flag row;
- `sampling_effort.csv`: plots and 1 m² quadrats surveyed each year in the site's fixed bout (the late-summer survey at monsoon-desert sites), plots surveyed at
  every grain, and whether the year is in the trends;
- `sampling_notes.csv`: the dated design changes, gaps and plot cuts for the site, each with its NEON source
  (also in every chart and table ZIP);
- `provenance.csv`: source receipt, release DOI, bundle checksum, estimator contract, product and license;
- `plant_raw_source_SHA256SUMS.txt`: the per-file raw-source checksum inventory;
- `data_dictionary.csv` (meaning, type, unit, blank meaning and estimand for every column) and `README.txt`.

## Run it locally

From a clone of this repository, with R 4.5.2:

```sh
Rscript -e 'pkgs <- c("shiny", "bslib", "bsicons", "dplyr", "tidyr", "stringr", "tibble", "plotly", "leaflet", "DT", "shinyjs", "shinycssloaders", "RColorBrewer", "htmltools"); need <- setdiff(pkgs, rownames(installed.packages())); if (length(need)) install.packages(need)'
Rscript -e 'shiny::runApp(".", port = 7411)'
```

Then open <http://127.0.0.1:7411>. The app reads only the committed bundles and needs no NEON token. Only
the map tiles come from the internet (Esri tiles, or CARTO when `CARTO_BASEMAP_KEY` is set). These commands
were last run on 2026-12-05 with R 4.5.2 on macOS (arm64) and shiny 1.14.0. Connect Cloud installs the exact
versions pinned in `manifest.json` (for example bslib 0.11.0, plotly 4.12.0 and terra 1.8-50), which can
differ from a local library.

Check a change the way CI does:

```sh
Rscript --vanilla scripts/test_science_contracts.R
Rscript --vanilla scripts/test_ui_contracts.R
Rscript --vanilla scripts/test_build_script_portability.R
Rscript --vanilla scripts/test_raw_portability.R
Rscript --vanilla scripts/verify_bundle.R
node scripts/check_custom_message_handlers.mjs
node scripts/check_cover.mjs
```

`verify_bundle.R` also checks every file checksum in `manifest.json`, so after a change to an app file it
fails locally until the release files from CI are promoted (see [AGENTS.md](AGENTS.md)).

## How it refreshes and deploys

Posit Connect Cloud serves the app from `master`, and GitHub Pages serves the cover from `docs/` on
`master`. A reviewed merge to `master` is the deploy; no workflow pushes there.

- **`refresh-data.yml`** runs every Saturday at 13:17 UTC (06:17 in Arizona) and proceeds only in the first
  week of the month, by Phoenix date. It checks the `NEON_TOKEN` secret against a NEON data endpoint before
  any download, fetches the pinned release in a job with read-only permissions, builds the 46 bundles twice
  under R 4.5.2 with the indexes and the Atlas feed and requires identical bytes, and validates them
  (`verify_bundle.R`, the release pin, NEON's
  change log, the manifest, an offline boot). Only then does one restricted job push the review branch
  `automation/plant-diversity-data-refresh`, and only when plant content changed: receipt or checksum churn
  alone publishes nothing. It warns when it replaces a candidate that was still waiting, and it keeps one
  issue, "Plant Diversity refresh candidate awaiting review", open until the branch is merged. A person opens
  the pull request as a draft, reviews it and merges it. A `skip_download` run revalidates the committed bytes
  without fetching.
- The same workflow opens one issue, "NEON RELEASE-YYYY available for DP1.10058.001", when NEON publishes a
  release newer than the pin. Moving to it is a reviewed change to `R/plant_release.R` plus a full refresh.
- **`check`** runs on every pull request and every push to `master`, and is the one check a pull request
  has to pass. It parses every R file, runs the science, portability and UI contract tests and the handler
  and cover checks, compares the search index and the Atlas feed with a rebuild of the committed bundles,
  checks the release
  receipts, runs `verify_bundle.R`, starts the app and loads its first page, and checks `manifest.json`.
  [`ci/README.md`](ci/README.md) explains each step. Before you push, run the same steps with
  `bash ci/local.sh`. If you changed a file the app publishes, run `node ci/manifest.mjs fix`
  (it rewrites the release receipts, then the manifest) and commit the receipts and `manifest.json` with the change.
- **`live`** runs after every push to `master`. It waits until Connect and Pages serve the committed runtime
  and cover receipts, checks the page title and language, and loads SRER in a headless browser; a failure
  opens a "Production health" issue.

More detail: [DEPLOY.md](DEPLOY.md), [docs/BUILD-TEST-HANDOFF.md](docs/BUILD-TEST-HANDOFF.md) and
[docs/project-status.md](docs/project-status.md).

## Repo layout

```
global.R                  packages, theme, bundle loaders, constants, the suite registry
ui.R                      page shell: cover poster, national picker, hero band, tabs
server.R                  reactive flow and every chart, table, modal and download
R/plant_helpers.R         survey events, cover, Hill numbers, Chao2, nativity, cross-scale, annual series, codebook
R/sampling_notes.R        dated design changes, gaps and plot cuts per site (charts, sampling view, PDF, exports)
R/expected_qc.R           Expected vs Observed and the data-quality flags
R/env_helpers.R           short-record context: annual series, Spearman scan, circular-shift null
R/map_picker.R            the national site-picker map
R/report_pdf.R            the one-page PDF report card
R/plant_release.R         NEON release pin, DOI, citation and change-log reader
R/source_receipt.R        the source receipt carried by bundles and exports
R/site_metadata.R         site names, states and NEON domains
R/ui_helpers.R            small markup helpers (labels, receipts, notices, scope chips)
www/                      suite chrome (styles.css, app.js, pincards.js, dialog-focus.js), plant.css, vendored JS, poster art
data/sites/               46 per-site bundles, list(occ, ground, effort, meta)
data/site_index.rds       national picker index (changes only at a refresh)
data/site_card_index.rds  site-card headline: mean species per plot and its year (scripts/build_site_card_index.R)
data/annual_signals.rds   annual feed for the Atlas (scripts/build_annual_signals.R, checked against a rebuild by CI)
data/search_index.rds     network search index (checked against a rebuild by CI)
data/env/                 46 co-located climate and phenology bundles
data/expected/            34 NRCS reference lists, completeness index, provenance
data/authority/           USDA PLANTS nativity authority
data/source/              NEON change log and the raw-source checksum inventory
data-sample/demo.rds      small demo bundle
scripts/                  fetch, bundle, index, manifest and receipt writers; tests; verify_bundle.R
docs/                     cover page (index.html), science contract, receipts, handoff, status
assets/                   README screenshots (not deployed)
manifest.json             Connect Cloud manifest, generated by scripts/write_manifest.R
.github/workflows/        check.yml, live.yml, refresh-data.yml
ci/                       what the check and live workflows run (see ci/README.md)
DEPLOY.md                 release and recovery runbook
AGENTS.md                 rules for automated contributors
```

## The rest of the suite

Each app is built on a different NEON data product. Plant Diversity supplies composition and invasion context.
For the Atlas it publishes `data/annual_signals.rds` (suite contract `neon-annual-signals-v1`): per site and
year, mean species per 1 m² quadrat and the introduced share of 1 m² cover, in the site's fixed bout (the late-summer survey at monsoon-desert sites), with the
1 m² quadrat-visits behind each value, a `thin` flag for years below the effort floor, and each site's usual
survey month for that bout (`survey_month`, known at all 46 sites from the December 2026 refresh). The feed is context;
Driver votes still wait on an explicit sampled-opportunity ledger, a measured join, an independent adapter and
old/new parity ([docs/DRIVER-KNOWLEDGE-PACKAGE.md](docs/DRIVER-KNOWLEDGE-PACKAGE.md)).

| App | NEON product | Links |
| --- | --- | --- |
| NEON Cross-Product Response Atlas | cross-product synthesis | [cover](https://tgilbert14.github.io/NEON-Driver-Cascade/) · [app](https://019ee1cf-a484-44eb-a181-cd495df24b3b.share.connect.posit.cloud/) |
| Small Mammal Tracker | DP1.10072.001 | [cover](https://tgilbert14.github.io/NEON-Small-Mammal-Tracker-App/) · [app](https://019ec337-7100-317e-5052-c3bf32ffcb79.share.connect.posit.cloud/) |
| Breeding Bird Explorer | DP1.10003.001 | [cover](https://tgilbert14.github.io/NEON-Breeding-Birds/) · [app](https://019ee116-75d9-5940-8ccd-9b8c7afabce4.share.connect.posit.cloud/) |
| Plant Phenology Explorer | DP1.10055.001 | [cover](https://tgilbert14.github.io/NEON-Plant-Phenology-Explorer/) · [app](https://019ee118-bf17-1622-bd5d-e59cab3b36a7.share.connect.posit.cloud/) |
| Vegetation Structure Explorer | DP1.10098.001 | [cover](https://tgilbert14.github.io/NEON-Vegetation-Structure-Explorer/) · [app](https://019ee110-8fd3-abae-aee3-02ea8e4274c8.share.connect.posit.cloud/) |
| Ground Beetle Tracker | DP1.10022.001 | [cover](https://tgilbert14.github.io/NEON-Ground-Beetle-Tracker/) · [app](https://019ec8ff-2a4b-e0e9-871d-07a047a571d3.share.connect.posit.cloud/) |
| Water Chemistry Analyte Viewer | DP1.20093.001 | [cover](https://tgilbert14.github.io/NEON-WaterChemistry-Analyte-Viewer-App/) · [app](https://019ebf59-b2ff-a20a-cb35-6d227ca6261a.share.connect.posit.cloud/) |
| Mosquito Pulse | DP1.10043.001 | [cover](https://tgilbert14.github.io/NEON-Mosquito-Pulse/) · [app](https://019ef0b1-0099-c999-1edc-4d47826044cc.share.connect.posit.cloud/) |
| My Little Inverts | DP1.20120.001 | [cover](https://tgilbert14.github.io/NEON-My-Little-Inverts/) · [app](https://019ef4fb-c6c4-7ddf-2667-7e1021b2ef10.share.connect.posit.cloud/) |

Built by Desert Data Labs, Tucson, AZ ([desertdatalabs@gmail.com](mailto:desertdatalabs@gmail.com)).
Independent and unofficial; not endorsed by NEON, Battelle, NSF, USDA or NRCS.

## License

The code in this repository is released under the [MIT License](LICENSE): use it, change it and share it, and keep the copyright and license notice with any copy. Copyright (c) 2026 Desert Data Labs LLC.

The NEON data shown here is not covered by that license. It belongs to the National Ecological Observatory Network and is used under [NEON's data policy](https://www.neonscience.org/data-samples/data-policies-citation), which asks that you cite the data product and release you use.
