#!/usr/bin/env Rscript

# Non-network release gate for all Plant Diversity runtime bytes: 46 plant
# bundles, 46 environmental overlays, derived indexes, static reference data,
# demo, explicit receipts, and the exact Posit Connect manifest.

suppressPackageStartupMessages(library(dplyr))

`%||%` <- function(a, b) if (is.null(a) || length(a) == 0L) b else a
problems <- character(0)
note <- function(message) problems[[length(problems) + 1L]] <<- message
read_checked <- function(path) {
  if (!file.exists(path)) {
    note(sprintf("missing file: %s", path))
    return(NULL)
  }
  result <- tryCatch(readRDS(path), error = function(error) error)
  if (inherits(result, "error")) {
    note(sprintf("%s failed to load: %s", path, conditionMessage(result)))
    return(NULL)
  }
  result
}

source("R/site_metadata.R")
source("R/plant_release.R")
source("R/source_receipt.R")
source("R/plant_helpers.R")
source("R/expected_qc.R")
source("R/sampling_notes.R")
source("scripts/plant_oracle.R")
source("R/climate.R")
# The climate layer's site settings decide which survey each yearly series uses
# (annual_survey_rule(): the late-summer survey at monsoon-desert sites).
annual_settings <- tryCatch(annual_site_settings(climate_load("data/climate.rds", priors = NULL)),
                            error = function(e) NULL)
EXPECTED_SITES <- sort(as.character(neon_sites$site))
EXPECTED_R_PLATFORM <- "4.5.2"
EXPECTED_REPOSITORY <-
  "https://packagemanager.posit.co/cran/__linux__/jammy/2026-07-15"
EXPECTED_REFERENCE_SITE_COUNT <- 34L
EXPECTED_BUILD_DATE <- trimws(Sys.getenv("PDE_EXPECT_BUILD_DATE", ""))
EXPECTED_RELEASE <- trimws(Sys.getenv("PDE_EXPECT_RELEASE", ""))
EXPECTED_RELEASE_MISSING <- identical(
  trimws(Sys.getenv("PDE_EXPECT_RELEASE_MISSING", "0")), "1"
)
EXPECTED_SOURCE_START <- trimws(Sys.getenv("PDE_EXPECT_SOURCE_START", ""))
EXPECTED_SOURCE_CUTOFF <- trimws(Sys.getenv("PDE_EXPECT_SOURCE_CUTOFF", ""))
EXPECTED_SOURCE_RECEIPT_ID <- trimws(Sys.getenv("PDE_EXPECT_SOURCE_RECEIPT_ID", ""))
EXPECTED_QUERY_PACKAGE <- trimws(Sys.getenv("PDE_EXPECT_QUERY_PACKAGE", ""))
EXPECTED_NEON_UTILITIES_VERSION <-
  trimws(Sys.getenv("PDE_EXPECT_NEON_UTILITIES_VERSION", ""))
EXPECTED_SOURCE_DIGEST <- trimws(Sys.getenv("PDE_EXPECT_SOURCE_DIGEST", ""))
EXPECTED_BUILDER_COMMIT <- trimws(Sys.getenv("PDE_EXPECT_BUILDER_COMMIT", ""))

REQUIRED_RUNTIME_PACKAGES <- c(
  "shiny", "bslib", "bsicons", "dplyr", "tidyr", "stringr", "tibble",
  "plotly", "leaflet", "DT", "shinyjs", "shinycssloaders", "RColorBrewer",
  "htmltools", "digest"
)
FORBIDDEN_RUNTIME_PACKAGES <- c("neonUtilities", "arrow", "rsconnect")
EXPECTED_GEO_PINS <- c(
  terra = "1.8-50", sf = "1.1-1", s2 = "1.1.11", units = "1.0-1",
  wk = "0.9.5", classInt = "0.4-11", raster = "3.6-32", sp = "2.2-1"
)
EXPECTED_GEO_URLS <- c(
  terra = "https://cran.r-project.org/src/contrib/Archive/terra/terra_1.8-50.tar.gz",
  sf = "https://packagemanager.posit.co/cran/2026-07-15/src/contrib/sf_1.1-1.tar.gz",
  s2 = "https://packagemanager.posit.co/cran/2026-07-15/src/contrib/s2_1.1.11.tar.gz",
  units = "https://packagemanager.posit.co/cran/2026-07-15/src/contrib/units_1.0-1.tar.gz",
  wk = "https://packagemanager.posit.co/cran/2026-07-15/src/contrib/wk_0.9.5.tar.gz",
  classInt = "https://packagemanager.posit.co/cran/2026-07-15/src/contrib/classInt_0.4-11.tar.gz",
  raster = "https://packagemanager.posit.co/cran/2026-07-15/src/contrib/raster_3.6-32.tar.gz",
  sp = "https://packagemanager.posit.co/cran/2026-07-15/src/contrib/sp_2.2-1.tar.gz"
)

OCC_REQUIRED <- c(
  "plotID", "subplotID", "scale", "year", "bout", "taxonID",
  "scientificName", "taxonRank", "family", "nativeStatusCode", "nativity",
  "percentCover", "is_species", "plotType", "nlcdClass", "lat", "lng"
)
GROUND_REQUIRED <- c(
  "plotID", "subplotID", "year", "bout", "otherVariables", "percentCover"
)
# The per-visit effort table (scripts/plant_effort_table.R), in every bundle
# from the December 2026 family on. The climate card's survey month comes from
# it (plant_survey_month()), so a family without it would pass every other
# check and quietly put the monsoon-desert cards back on hold.
EFFORT_REQUIRED <- c(
  "year", "bout", "plotID", "scale", "n_subplots", "n_subplots_impractical",
  "sampling_impractical", "end_month"
)
SITE_INDEX_REQUIRED <- c(
  "site", "richness", "n_plots", "pct_introduced", "dominant_family", "lat", "lng"
)
# The site-card headline (2026-12): mean species per 400 m2 plot and its year,
# in data/site_card_index.rds beside the site index.
SITE_INDEX_CARD <- c("mean_plot_richness", "grain_year")
ANNUAL_SIGNAL_COLUMNS <- c(
  "site", "year", "signal", "value", "unit", "effort", "effort_unit", "thin", "note"
)
SEARCH_TAXA_REQUIRED <- c(
  "scientificName", "site", "family", "nativity", "mean_cover",
  "n_plots", "year_min", "year_max"
)

# ---- plant site bundles -----------------------------------------------------
site_files <- list.files("data/sites", pattern = "[.]rds$", full.names = TRUE)
site_codes <- sort(sub("[.]rds$", "", basename(site_files)))
if (!identical(site_codes, EXPECTED_SITES))
  note(sprintf("plant site set mismatch: missing=[%s] extra=[%s]",
               paste(setdiff(EXPECTED_SITES, site_codes), collapse = ","),
               paste(setdiff(site_codes, EXPECTED_SITES), collapse = ",")))

bundles <- list()
bundle_metas <- list()
for (path in site_files) {
  site <- sub("[.]rds$", "", basename(path))
  bundle <- read_checked(path)
  if (is.null(bundle)) next
  bundles[[site]] <- bundle
  if (!is.list(bundle) || !all(c("occ", "ground", "meta") %in% names(bundle))) {
    note(sprintf("%s is not an occ/ground/meta bundle", path))
    next
  }
  if (!is.data.frame(bundle$occ) || nrow(bundle$occ) == 0L) {
    note(sprintf("%s has an empty/non-data-frame occurrence table", path))
  } else {
    missing <- setdiff(OCC_REQUIRED, names(bundle$occ))
    if (length(missing)) note(sprintf("%s occurrence lacks: %s", path, paste(missing, collapse = ",")))
    if ("scale" %in% names(bundle$occ) &&
        any(!bundle$occ$scale %in% c(1L, 10L, 100L), na.rm = TRUE))
      note(sprintf("%s has a scale outside 1/10/100 m2", path))
    if (all(c("scale", "percentCover") %in% names(bundle$occ)) &&
        any(bundle$occ$scale != 1L & !is.na(bundle$occ$percentCover)))
      note(sprintf("%s carries cover at a presence-only scale", path))
    if ("percentCover" %in% names(bundle$occ) &&
        any(bundle$occ$percentCover < 0 | bundle$occ$percentCover > 100, na.rm = TRUE))
      note(sprintf("%s has plant cover outside 0..100", path))
    if ("nativity" %in% names(bundle$occ) &&
        any(!bundle$occ$nativity %in% c("Native", "Introduced", "Unknown")))
      note(sprintf("%s has an unsupported nativity bucket", path))
    # PD-18: the bundler drops exact duplicate rows; none may remain
    n_dup <- sum(duplicated(as.data.frame(bundle$occ)))
    if (n_dup) note(sprintf("%s occurrence carries %d exact duplicate rows", path, n_dup))
  }
  if (!is.data.frame(bundle$ground)) {
    note(sprintf("%s ground cover is not a data frame", path))
  } else {
    missing <- setdiff(GROUND_REQUIRED, names(bundle$ground))
    if (length(missing)) note(sprintf("%s ground lacks: %s", path, paste(missing, collapse = ",")))
    if ("percentCover" %in% names(bundle$ground) &&
        any(bundle$ground$percentCover < 0 | bundle$ground$percentCover > 100, na.rm = TRUE))
      note(sprintf("%s has ground cover outside 0..100", path))
    n_dup <- sum(duplicated(as.data.frame(bundle$ground)))
    if (n_dup) note(sprintf("%s ground carries %d exact duplicate rows", path, n_dup))
  }
  if (!is.data.frame(bundle$effort) || !nrow(bundle$effort)) {
    note(sprintf("%s has no per-visit effort table (scripts/plant_effort_table.R)", path))
  } else {
    missing <- setdiff(EFFORT_REQUIRED, names(bundle$effort))
    if (length(missing)) note(sprintf("%s effort lacks: %s", path, paste(missing, collapse = ",")))
  }
  meta <- bundle$meta
  if (!is.list(meta) ||
      !all(c("site", "lat", "lng", "years") %in% names(meta)) ||
      !identical(as.character(meta$site), site)) {
    note(sprintf("%s metadata is incomplete or identifies another site", path))
  } else {
    if (!is.numeric(meta$lat) || !is.numeric(meta$lng) ||
        length(meta$lat) != 1L || length(meta$lng) != 1L ||
        !is.finite(meta$lat) || !is.finite(meta$lng) ||
        abs(meta$lat) > 90 || abs(meta$lng) > 180)
      note(sprintf("%s metadata lacks a valid finite coordinate", path))
    if (is.data.frame(bundle$occ) && "year" %in% names(bundle$occ) &&
        !identical(sort(unique(as.integer(bundle$occ$year))), sort(as.integer(meta$years))))
      note(sprintf("%s metadata years differ from its occurrence table", path))
    bundle_metas[[site]] <- meta
  }
}
cat(sprintf("plant bundles: %d expected, %d readable\n",
            length(EXPECTED_SITES), length(bundles)))

# ---- plant-snapshot-v2 grain gate ------------------------------------------
# Every site must yield a grain event F whose plots all carry 1, 10 and 100 m^2
# rows, F must be the site's newest full-grain year, and the cover event Q must
# be non-empty and 1 m^2 only.
SNAPSHOT_CONTRACT <- "plant-snapshot-v2"
snapshots <- list()
for (site in names(bundles)) {
  occ <- bundles[[site]]$occ
  if (!is.data.frame(occ) || !nrow(occ) ||
      !all(c("plotID", "year", "scale", "bout") %in% names(occ))) next
  ss <- tryCatch(site_snapshot(occ, ground = bundles[[site]]$ground), error = function(error) error)
  if (inherits(ss, "error")) {
    note(sprintf("%s snapshot events failed: %s", site, conditionMessage(ss)))
    next
  }
  snapshots[[site]] <- ss
  grain_tbl <- ss$grain; cover_tbl <- ss$cover
  gev <- attr(grain_tbl, "event", exact = TRUE)
  if (is.null(gev) || !nrow(grain_tbl)) {
    note(sprintf("%s has no full-grain (1/10/100 m2) grain event", site))
  } else {
    full <- tapply(as.numeric(grain_tbl$scale), as.character(grain_tbl$plotID),
                   function(x) all(c(1, 10, 100) %in% x))
    if (!all(full) || !setequal(names(full), gev$plotIDs))
      note(sprintf("%s grain event contains a plot without all of 1/10/100 m2", site))
    events <- site_events(occ)
    newest_full <- suppressWarnings(max(events$year[events$n_plots_full > 0]))
    if (!is.finite(newest_full) || gev$year < newest_full)
      note(sprintf("%s grain event is older than its newest full-grain year", site))
    if (length(unique(grain_tbl$year)) != 1L)
      note(sprintf("%s grain event spans more than one year", site))
  }
  if (is.null(attr(cover_tbl, "event", exact = TRUE)) || !nrow(cover_tbl) || any(as.numeric(cover_tbl$scale) != 1))
    note(sprintf("%s has an empty or non-1 m2 cover event", site))
}

# ---- independent oracle vs app helpers --------------------------------------
# scripts/plant_oracle.R rebuilds every headline from the contract text in base
# R; the app helpers (snapshot_headlines()) must agree exactly on every site.
oracles <- list()
for (site in names(snapshots)) {
  o <- tryCatch(oracle_site_metrics(bundles[[site]]$occ, bundles[[site]]$ground),
                error = function(error) error)
  if (inherits(o, "error")) { note(sprintf("%s oracle failed: %s", site, conditionMessage(o))); next }
  oracles[[site]] <- o
  h <- snapshot_headlines(snapshots[[site]])
  same <- function(a, b) isTRUE(all.equal(as.numeric(unname(a)), as.numeric(unname(b)),
                                          tolerance = 1e-10, check.attributes = FALSE))
  checks <- c(
    species = same(h$species, o$richness), plots = same(h$n_plots, o$n_plots),
    pct_introduced = same(h$pct_introduced, o$pct_introduced),
    introduced_species = same(h$n_introduced_species, o$n_introduced_species),
    species_area = same(h$species_area, o$species_area),
    chao2 = same(h$chao2, o$chao2), S_obs = same(h$S_obs, o$S_obs))
  if (!all(checks))
    note(sprintf("%s app headlines differ from the independent oracle: %s", site,
                 paste(names(checks)[!checks], collapse = ",")))
}

# ---- sampling effort (2026-12): the dated notes ----------------------------
# R/sampling_notes.R states measured plot counts.  A refresh that moves a stated
# count fails here, so a person rewrites the note.  A year that newly falls
# below (or rises above) a site's effort floor only warns: the charts mark it
# hollow on their own, and a person decides whether it needs a dated note.
annual_pm <- list()
thin_now <- list()
for (site in names(bundles)) {
  occ <- bundles[[site]]$occ
  if (!is.data.frame(occ) || !nrow(occ) || !all(c("plotID", "year", "scale") %in% names(occ))) next
  pm <- tryCatch(annual_metrics_for(bundles[[site]], if (length(annual_settings)) unname(annual_settings[site]) else NA_character_),
                 error = function(error) error)
  if (inherits(pm, "error")) {
    note(sprintf("%s annual metrics failed: %s", site, conditionMessage(pm)))
    next
  }
  annual_pm[[site]] <- pm
  eff <- annual_plot_effort(pm)
  years <- sort(unique(as.integer(occ$year)))
  one_m <- occ[occ$scale %in% 1L, , drop = FALSE]
  any_bout <- c(tapply(as.character(one_m$plotID), as.integer(one_m$year),
                       function(p) length(unique(p))))
  if (!(2020L %in% years) && min(years) < 2020L && max(years) > 2020L)
    thin_now[[length(thin_now) + 1L]] <- data.frame(site = site, year = 2020L, n_plots = 0L,
                                                    stringsAsFactors = FALSE)
  if (!is.null(eff)) for (y in intersect(2020:2024, eff$year)) {
    i <- match(y, eff$year)
    n_any <- unname(any_bout[as.character(y)])
    if (eff$thin[i] && !is.na(n_any) && n_any < attr(eff, "floor"))
      thin_now[[length(thin_now) + 1L]] <- data.frame(site = site, year = as.integer(y),
                                                      n_plots = as.integer(eff$n_plots[i]),
                                                      stringsAsFactors = FALSE)
  }
  listed <- SAMPLING_THIN_YEARS[SAMPLING_THIN_YEARS$site == site, , drop = FALSE]
  for (j in seq_len(nrow(listed))) {
    y <- listed$year[j]
    n <- if (!(y %in% years)) 0L else if (!is.null(eff) && y %in% eff$year)
      as.integer(eff$n_plots[match(y, eff$year)]) else NA_integer_
    if (!identical(n, listed$n_plots[j]))
      note(sprintf("R/sampling_notes.R says %s surveyed %d plots in %d; the bundle has %s. Rewrite that note and its SAMPLING_THIN_YEARS row",
                   site, listed$n_plots[j], y, if (is.na(n)) "no fixed-bout survey" else n))
  }
}
if (length(annual_pm) == length(EXPECTED_SITES)) {
  thin_now <- if (length(thin_now)) do.call(rbind, thin_now) else SAMPLING_THIN_YEARS[0, ]
  thin_key <- function(x) paste(x$site, x$year)
  newly <- setdiff(thin_key(thin_now), thin_key(SAMPLING_THIN_YEARS))
  no_longer <- setdiff(thin_key(SAMPLING_THIN_YEARS), thin_key(thin_now))
  if (length(newly) || length(no_longer))
    cat(sprintf("::warning title=Plant sampling notes::below the effort floor now: [%s]; no longer below it: [%s]. Review the dated notes in R/sampling_notes.R.\n",
                paste(newly, collapse = ", "), paste(no_longer, collapse = ", ")))
}
# The distributed-plot counts and the YELL gap the site notes state.
if (all(c("BLAN", "SERC", "ORNL", "YELL") %in% names(bundles))) {
  distributed <- function(site, years) {
    occ <- bundles[[site]]$occ
    d <- occ[occ$plotType %in% "distributed", , drop = FALSE]
    n <- c(tapply(as.character(d$plotID), as.integer(d$year), function(p) length(unique(p))))
    unname(n[as.character(years)])
  }
  if (!identical(distributed("BLAN", 2016:2024), c(rep(20L, 5), 16L, rep(20L, 3))))
    note("BLAN distributed plots no longer read 20 a year in 2016 to 2024 except 16 in 2021: rewrite its note in R/sampling_notes.R")
  if (!identical(distributed("SERC", c(2019L, 2021:2024)), rep(30L, 5)))
    note("SERC distributed plots no longer read 30 a year in 2019 and 2021 to 2024: rewrite its note in R/sampling_notes.R")
  ornl_after <- distributed("ORNL", 2019:2024); ornl_before <- distributed("ORNL", 2014:2018)
  if (anyNA(ornl_after) || anyNA(ornl_before) || !identical(range(ornl_after), c(23L, 25L)) ||
      !identical(range(ornl_before), c(25L, 30L)))
    note("ORNL distributed plots no longer read 23 to 25 a year in 2019 to 2024 against 25 to 30 before: rewrite its note in R/sampling_notes.R")
  if (2022L %in% as.integer(bundles$YELL$occ$year))
    note("YELL now has a 2022 plant survey; its note says the flood stopped it: rewrite the note in R/sampling_notes.R")
}

# ---- environmental overlays ------------------------------------------------
env_files <- list.files("data/env", pattern = "[.]rds$", full.names = TRUE)
env_codes <- sort(sub("[.]rds$", "", basename(env_files)))
if (!identical(env_codes, EXPECTED_SITES))
  note(sprintf("environment site set mismatch: missing=[%s] extra=[%s]",
               paste(setdiff(EXPECTED_SITES, env_codes), collapse = ","),
               paste(setdiff(env_codes, EXPECTED_SITES), collapse = ",")))
for (path in env_files) {
  site <- sub("[.]rds$", "", basename(path))
  env <- read_checked(path)
  if (is.null(env)) next
  required <- c(
    "siteID", "ym", "date", "precip_mm", "temp_c", "temp_min", "temp_max",
    "flowering_pct", "flowering_pct_n", "greenup_pct", "greenup_pct_n",
    "fruiting_pct", "fruiting_pct_n", "source")
  if (!is.data.frame(env) || nrow(env) == 0L)
    note(sprintf("%s is an empty/non-data-frame environment bundle", path))
  else {
    missing <- setdiff(required, names(env))
    if (length(missing)) note(sprintf("%s environment lacks: %s", path, paste(missing, collapse = ",")))
    if ("siteID" %in% names(env) &&
        any(is.na(env$siteID) | as.character(env$siteID) != site))
      note(sprintf("%s contains rows for another site", path))
    if ("source" %in% names(env) &&
        (!is.character(env$source) || any(is.na(env$source) | !nzchar(trimws(env$source)))))
      note(sprintf("%s has missing or noncharacter source provenance", path))
    if ("ym" %in% names(env)) {
      ym <- as.character(env$ym)
      if (anyDuplicated(ym)) note(sprintf("%s has duplicate monthly keys", path))
      if (any(is.na(ym) | !grepl("^[0-9]{4}-(0[1-9]|1[0-2])$", ym)))
        note(sprintf("%s has invalid YYYY-MM keys", path))
    }
    if (all(c("ym", "date") %in% names(env))) {
      dates <- suppressWarnings(as.Date(env$date))
      if (any(is.na(dates)) || any(format(dates, "%Y-%m") != as.character(env$ym)))
        note(sprintf("%s date values do not match the monthly keys", path))
    }
    numeric_columns <- intersect(
      c("precip_mm", "temp_c", "temp_min", "temp_max", "rh_pct", "vswc_pct",
        "flowering_pct", "flowering_pct_n", "greenup_pct", "greenup_pct_n",
        "fruiting_pct", "fruiting_pct_n"), names(env))
    for (column in numeric_columns) {
      value <- env[[column]]
      if (!is.numeric(value)) {
        note(sprintf("%s has nonnumeric %s storage", path, column))
      } else if (any(!is.na(value) & !is.finite(value))) {
        note(sprintf("%s has a non-finite %s value", path, column))
      }
    }
    if ("precip_mm" %in% names(env) && is.numeric(env$precip_mm) &&
        any(env$precip_mm < 0, na.rm = TRUE))
      note(sprintf("%s has negative monthly precipitation", path))
    bounded <- intersect(c("rh_pct", "vswc_pct", "flowering_pct", "greenup_pct", "fruiting_pct"), names(env))
    for (column in bounded) {
      value <- env[[column]]
      if (is.numeric(value) && any(value < 0 | value > 100, na.rm = TRUE))
        note(sprintf("%s has %s outside 0..100", path, column))
    }
    counts <- intersect(c("flowering_pct_n", "greenup_pct_n", "fruiting_pct_n"), names(env))
    for (column in counts) {
      if (is.numeric(env[[column]]) &&
          any(env[[column]] < 0 | env[[column]] != floor(env[[column]]), na.rm = TRUE))
        note(sprintf("%s has negative or non-integer %s support", path, column))
    }
    if (all(c("temp_min", "temp_max") %in% names(env)) &&
        is.numeric(env$temp_min) && is.numeric(env$temp_max) &&
        any(env$temp_min > env$temp_max, na.rm = TRUE))
      note(sprintf("%s has temp_min above temp_max", path))
  }
}
cat(sprintf("environment bundles: %d expected, %d found\n",
            length(EXPECTED_SITES), length(env_files)))

# ---- site and search indexes ------------------------------------------------
site_index <- read_checked("data/site_index.rds")
site_card <- read_checked("data/site_card_index.rds")
missing_card <- SITE_INDEX_CARD
if (!is.null(site_card)) {
  if (!is.data.frame(site_card) || !identical(sort(as.character(site_card$site)), EXPECTED_SITES) ||
      anyDuplicated(as.character(site_card$site))) {
    note("site_card_index must be a data frame with one row for each of the 46 sites")
  } else {
    missing_card <- setdiff(SITE_INDEX_CARD, names(site_card))
    if (length(missing_card))
      note(sprintf("site_card_index lacks: %s (run scripts/build_site_card_index.R)",
                   paste(missing_card, collapse = ",")))
  }
}
if (!is.null(site_index)) {
  if (!is.data.frame(site_index) || nrow(site_index) != length(EXPECTED_SITES)) {
    note("site_index must be a 46-row data frame")
  } else {
    missing <- setdiff(SITE_INDEX_REQUIRED, names(site_index))
    if (length(missing)) note(sprintf("site_index lacks: %s", paste(missing, collapse = ",")))
    extra_card <- intersect(SITE_INDEX_CARD, names(site_index))
    if (length(extra_card))
      note(sprintf("site_index carries site-card columns that belong in site_card_index: %s",
                   paste(extra_card, collapse = ",")))
    if (!identical(sort(as.character(site_index$site)), EXPECTED_SITES))
      note("site_index site set differs from site_metadata")
    if (anyDuplicated(as.character(site_index$site))) note("site_index contains duplicate sites")
    if (all(c("site", "lat", "lng") %in% names(site_index))) {
      if (!is.numeric(site_index$lat) || !is.numeric(site_index$lng) ||
          any(!is.finite(site_index$lat)) || any(!is.finite(site_index$lng)) ||
          any(abs(site_index$lat) > 90) || any(abs(site_index$lng) > 180)) {
        note("site_index coordinates must be finite numeric latitude/longitude")
      }
      metadata <- neon_sites[match(site_index$site, neon_sites$site), ]
      if (any(abs(site_index$lat - metadata$lat) > 1.5, na.rm = TRUE) ||
          any(abs(site_index$lng - metadata$lng) > 1.5, na.rm = TRUE))
        note("site_index coordinates are implausibly far from canonical site coordinates")
    }
    # site_index is bundle-time: it is compared under the snapshot contract its
    # attribute declares.  No attribute = built before plant-snapshot-v2 (the
    # retired per-plot latest-year rule) and awaiting the next full refresh.
    index_contract <- attr(site_index, "snapshot_contract", exact = TRUE)
    index_rule <- if (is.null(index_contract)) "legacy" else
      if (identical(index_contract, SNAPSHOT_CONTRACT)) "v2" else NA_character_
    if (is.na(index_rule))
      note(sprintf("site_index declares unknown snapshot_contract '%s'",
                   paste(index_contract, collapse = ",")))
    if (identical(index_rule, "legacy"))
      cat("::warning title=Plant Diversity site index::site_index.rds predates plant-snapshot-v2 (per-plot latest-year rule); it awaits the next full refresh and is reconciled against legacy_plot_latest_snapshot().\n")
    if (!is.na(index_rule) && length(bundles) == length(EXPECTED_SITES) &&
        !length(setdiff(SITE_INDEX_REQUIRED, names(site_index)))) {
      for (site in EXPECTED_SITES) {
        row <- site_index[site_index$site == site, , drop = FALSE]
        if (identical(index_rule, "legacy")) {
          snapshot <- legacy_plot_latest_snapshot(bundles[[site]]$occ)
          cover_table <- snapshot
        } else {
          ss <- snapshots[[site]] %||% site_snapshot(bundles[[site]]$occ, ground = bundles[[site]]$ground)
          snapshot <- ss$grain
          cover_table <- ss$cover
        }
        species <- species_level_only(snapshot)
        expected_richness <- length(unique(species$scientificName))
        expected_plots <- length(unique(snapshot$plotID))
        expected_invasion <- site_invasion(cover_table)
        if (identical(index_rule, "v2") && !is.null(oracles[[site]])) {
          # the independent oracle (same 1-dp rounding the index publishes)
          o <- oracles[[site]]
          if (!identical(as.integer(row$richness), as.integer(o$richness)) ||
              !identical(as.integer(row$n_plots), as.integer(o$n_plots)) ||
              !isTRUE(all.equal(as.numeric(row$pct_introduced), as.numeric(o$pct_introduced),
                                tolerance = 1e-10)))
            note(sprintf("site_index differs from the independent oracle at %s (richness %s/%s, plots %s/%s, pct_introduced %s/%s)",
                         site, row$richness, o$richness, row$n_plots, o$n_plots,
                         row$pct_introduced, o$pct_introduced))
          # the site-card headline, rebuilt in base R from the oracle's grain event
          if (!length(missing_card)) {
            ev <- oracle_events(bundles[[site]]$occ)
            g <- bundles[[site]]$occ[ev$grain_keep, , drop = FALSE]
            g <- g[oracle_is_species(g), , drop = FALSE]
            plots <- if (is.null(ev$grain)) character(0) else ev$grain$plots
            per_plot <- vapply(plots, function(p)
              length(unique(as.character(g$scientificName[g$plotID == p]))), integer(1))
            want_mean <- if (length(plots)) mean(per_plot) else NA_real_
            want_year <- if (is.null(ev$grain)) NA_integer_ else as.integer(ev$grain$year)
            card <- site_card[site_card$site == site, , drop = FALSE]
            if (!isTRUE(all.equal(as.numeric(card$mean_plot_richness), want_mean, tolerance = 1e-10)) ||
                !identical(as.integer(card$grain_year), want_year))
              note(sprintf("site_card_index mean species per plot or grain year differs from the independent oracle at %s (%s/%s, %s/%s)",
                           site, card$mean_plot_richness, want_mean, card$grain_year, want_year))
          }
        }
        families <- sort(table(species$family[!is.na(species$family)]),
                         decreasing = TRUE)
        expected_family <- if (length(families)) names(families)[1L] else NA_character_
        actual_family <- as.character(row$dominant_family)
        same_family <- (length(actual_family) == 1L) &&
          ((is.na(actual_family) && is.na(expected_family)) ||
           identical(actual_family, expected_family))
        same_invasion <- isTRUE(all.equal(as.numeric(row$pct_introduced),
                                          as.numeric(expected_invasion),
                                          tolerance = 1e-10, check.attributes = FALSE))
        if (nrow(row) != 1L || row$richness != expected_richness ||
            row$n_plots != expected_plots || !same_invasion || !same_family ||
            !isTRUE(all.equal(as.numeric(row$lat), as.numeric(bundles[[site]]$meta$lat),
                              tolerance = 1e-10)) ||
            !isTRUE(all.equal(as.numeric(row$lng), as.numeric(bundles[[site]]$meta$lng),
                              tolerance = 1e-10)))
          note(sprintf("site_index metrics differ from the %s site bundle (%s rule)",
                       site, index_rule))
      }
    }
  }
}

source_status <- tryCatch(
  resolve_plant_source_set(
    "data/sites", site_index, EXPECTED_SITES, bundle_metas,
    require_bundle_metas = TRUE
  ),
  error = function(error) {
    note(sprintf("plant source receipt failed: %s", conditionMessage(error)))
    NULL
  }
)
if (!is.null(source_status)) {
  if (EXPECTED_RELEASE_MISSING && !is.na(source_status$neon_release))
    note("plant source receipt claims an official NEON release when none was selected")
  if (EXPECTED_RELEASE_MISSING && nzchar(EXPECTED_RELEASE))
    note("refresh expectations conflict about whether an official NEON release exists")
  expected_receipt <- c(
    built_at = EXPECTED_BUILD_DATE,
    neon_release = EXPECTED_RELEASE,
    source_start = EXPECTED_SOURCE_START,
    source_cutoff = EXPECTED_SOURCE_CUTOFF,
    source_receipt_id = EXPECTED_SOURCE_RECEIPT_ID,
    query_package = EXPECTED_QUERY_PACKAGE,
    neon_utilities_version = EXPECTED_NEON_UTILITIES_VERSION,
    source_digest = EXPECTED_SOURCE_DIGEST,
    bundle_commit = EXPECTED_BUILDER_COMMIT
  )
  for (field in names(expected_receipt)) {
    expected <- expected_receipt[[field]]
    if (nzchar(expected) && !identical(source_status[[field]], expected))
      note(sprintf("plant source %s differs from its expected refresh receipt", field))
  }
}

# ---- pinned release and NEON change log -------------------------------------
if (!is.null(source_status) && !is.na(source_status$neon_release)) {
  if (!source_status$neon_release %in% PLANT_NEON_RELEASES$release)
    note(sprintf("plant source release %s is not a registered DP1.10058.001 release",
                 source_status$neon_release))
  log_path <- "data/source/neon-change-log.json"
  if (!file.exists(log_path)) {
    note("data/source/neon-change-log.json is missing for a release-pinned family")
  } else {
    raw_log <- tryCatch(jsonlite::fromJSON(log_path, simplifyVector = FALSE),
                        error = function(error) NULL)
    ids <- if (is.null(raw_log)) NULL else
      suppressWarnings(as.numeric(vapply(raw_log$changeLogs %||% list(), function(x)
        as.character(x$id %||% NA), character(1))))
    issues <- if (is.null(raw_log)) NULL else vapply(raw_log$changeLogs %||% list(), function(x)
      as.character(x$issue %||% NA), character(1))
    if (is.null(raw_log) || !identical(raw_log$product, "DP1.10058.001") ||
        !length(ids) || anyNA(ids) || any(ids != floor(ids)) || anyDuplicated(ids) ||
        is.unsorted(ids, strictly = TRUE) || any(is.na(issues) | !nzchar(trimws(issues))))
      note("data/source/neon-change-log.json is not a parsable DP1.10058.001 change log (unique sorted integer ids with issue text)")
  }
}

if (!is.null(source_status))
  tryCatch(
    verify_plant_durable_source_inventory(source_status, EXPECTED_SITES),
    error = function(error)
      note(sprintf("plant raw-source inventory failed: %s", conditionMessage(error)))
  )

search <- read_checked("data/search_index.rds")
if (!is.null(search)) {
  search_receipt_fields <- c(
    "built_at", "repository_imported_at", "neon_release", "source_start",
    "source_cutoff", "source_receipt_id", "source_digest",
    "source_receipt_basis", "source_provenance_class",
    "source_bundle_commit", "query_package", "neon_utilities_version"
  )
  if (!is.list(search) ||
      !all(c("taxa", "sites", search_receipt_fields) %in% names(search))) {
    note("search_index lacks the complete source-receipt schema")
  } else if (!is.data.frame(search$taxa) || !nrow(search$taxa) ||
             !is.data.frame(search$sites) || !nrow(search$sites)) {
    note("search_index taxa and sites must be non-empty data frames")
  } else {
    search_contract <- search$snapshot_contract
    if (!is.null(search_contract) && !identical(search_contract, SNAPSHOT_CONTRACT))
      note(sprintf("search_index declares unknown snapshot_contract '%s'",
                   paste(search_contract, collapse = ",")))
    # plots_with_cover arrived with plant-snapshot-v2; an index regenerated by the
    # pinned validator carries snapshot_contract and must carry it.
    taxa_required <- if (is.null(search_contract)) SEARCH_TAXA_REQUIRED else
      c(SEARCH_TAXA_REQUIRED, "plots_with_cover")
    missing <- setdiff(taxa_required, names(search$taxa))
    if (length(missing)) note(sprintf("search taxa lacks: %s", paste(missing, collapse = ",")))
    if (all(c("site", "scientificName") %in% names(search$taxa))) {
      keys <- paste(search$taxa$site, search$taxa$scientificName, sep = "\r")
      if (anyDuplicated(keys)) note("search taxa contains duplicate site/species rows")
      if (any(!as.character(search$taxa$site) %in% EXPECTED_SITES))
        note("search taxa contains an unknown site")
      if (length(bundles) == length(EXPECTED_SITES)) {
        expected_keys <- sort(unique(unlist(lapply(names(bundles), function(site) {
          grain_tbl <- (snapshots[[site]] %||% site_snapshot(bundles[[site]]$occ, ground = bundles[[site]]$ground))$grain
          species <- species_level_only(grain_tbl)
          paste(site, species$scientificName, sep = "\r")
        }))))
        if (!identical(sort(keys), expected_keys))
          note("search taxon keys differ from the grain events of the complete site bundles")
        if (identical(search_contract, SNAPSHOT_CONTRACT) && !length(missing)) {
          rebuilt_taxa <- dplyr::bind_rows(lapply(names(bundles), function(site)
            search_taxa_for_site(site, bundles[[site]])))
          rk <- paste(rebuilt_taxa$site, rebuilt_taxa$scientificName, sep = "\r")
          j <- match(keys, rk)
          value_cols <- c("family", "nativity", "mean_cover", "n_plots", "plots_with_cover")
          # mean_cover is stored unrounded (PD-14/PD-22); summation order may
          # differ across BLAS/platforms only at binary-noise level.  An index
          # built before that change stored 2 dp, so 0.01 is still tolerated
          # there. The validator's own two-build check requires identical bytes.
          same <- !anyNA(j) && all(vapply(value_cols, function(column) {
            a <- as.data.frame(search$taxa)[[column]]; b <- rebuilt_taxa[[column]][j]
            if (identical(column, "mean_cover"))
              all((is.na(a) & is.na(b)) | (!is.na(a) & !is.na(b) & abs(a - b) <= 0.01 + 1e-9))
            else isTRUE(all.equal(a, b, tolerance = 1e-10, check.attributes = FALSE))
          }, logical(1)))
          if (!same) note("search taxon presence/cover values differ from search_taxa_for_site(F, Q)")
        }
      }
    }
    if (!is.null(site_index) && is.data.frame(site_index) &&
        !isTRUE(all.equal(as.data.frame(search$sites), as.data.frame(site_index),
                          check.attributes = FALSE)))
      note("search sites differ from site_index")
    if (!is.null(source_status)) {
      status_fields <- c(
        built_at = "built_at",
        repository_imported_at = "repository_imported_at",
        neon_release = "neon_release",
        source_start = "source_start",
        source_cutoff = "source_cutoff",
        source_receipt_id = "source_receipt_id",
        source_digest = "source_digest",
        source_receipt_basis = "receipt_basis",
        source_provenance_class = "provenance_class",
        source_bundle_commit = "bundle_commit",
        query_package = "query_package",
        neon_utilities_version = "neon_utilities_version"
      )
      for (field in names(status_fields)) {
        if (!identical(search[[field]], source_status[[status_fields[[field]]]]))
          note(sprintf("search %s differs from the resolved source family", field))
      }
    }
  }
}

# ---- the Atlas feed: data/annual_signals.rds (2026-12) ----------------------
# Contract "neon-annual-signals-v1", built by scripts/build_annual_signals.R from
# the app's own functions.  It must equal a rebuild from the current bundles
# (ci/test.sh also requires identical() bytes-as-object) and name their release.
annual_signals <- read_checked("data/annual_signals.rds")
if (!is.null(annual_signals)) {
  column_types <- c(site = "character", year = "integer", signal = "character",
                    value = "numeric", unit = "character", effort = "numeric",
                    effort_unit = "character", thin = "logical", note = "character")
  if (!identical(class(annual_signals), "data.frame") ||
      !identical(names(annual_signals), ANNUAL_SIGNAL_COLUMNS) || !nrow(annual_signals) ||
      !all(mapply(function(column, type) identical(class(annual_signals[[column]]), type),
                  names(column_types), column_types))) {
    note("data/annual_signals.rds is not the plain site/year/signal data frame of neon-annual-signals-v1")
  } else {
    wanted_attrs <- c("names", "row.names", "class", "contract", "product", "release",
                      "data_through", "thin_rule", "signals", "survey_month")
    if (!setequal(names(attributes(annual_signals)), wanted_attrs))
      note(sprintf("data/annual_signals.rds attributes are [%s], not the contract's set",
                   paste(sort(names(attributes(annual_signals))), collapse = ",")))
    if (!identical(attr(annual_signals, "contract", exact = TRUE), ANNUAL_SIGNALS_CONTRACT) ||
        !identical(attr(annual_signals, "product", exact = TRUE), "DP1.10058.001"))
      note("data/annual_signals.rds declares the wrong contract or product")
    if (anyNA(annual_signals[, c("site", "year", "signal", "unit", "effort_unit", "thin", "note")]) ||
        !all(is.finite(annual_signals$value)) || !all(is.finite(annual_signals$effort)) ||
        any(annual_signals$effort < 0) ||
        !all(annual_signals$signal %in% names(ANNUAL_SIGNAL_UNITS)) ||
        !all(annual_signals$site %in% EXPECTED_SITES) ||
        anyDuplicated(annual_signals[, c("site", "year", "signal")]) ||
        any(tapply(annual_signals$unit, annual_signals$signal, function(u) length(unique(u))) != 1L))
      note("data/annual_signals.rds has an NA, a non-finite value or effort, an unknown signal or site, a duplicate row, or more than one unit per signal")
    if (!is.null(source_status) &&
        !identical(attr(annual_signals, "release", exact = TRUE), source_status$neon_release))
      note("data/annual_signals.rds release differs from the resolved source family")
    if (!length(annual_settings) || !all(EXPECTED_SITES %in% names(annual_settings)))
      note("data/climate.rds gives no setting for every site; the settings decide which survey each yearly series uses")
    if (length(annual_pm) == length(EXPECTED_SITES) && length(annual_settings)) {
      rebuilt <- plant_annual_signals_feed(bundles[EXPECTED_SITES],
                                           release = attr(annual_signals, "release", exact = TRUE),
                                           settings = annual_settings, pm = annual_pm)
      if (!isTRUE(all.equal(annual_signals, rebuilt, tolerance = 1e-6)))
        note("data/annual_signals.rds differs from plant_annual_signals_feed() on the current bundles (run scripts/build_annual_signals.R)")
    }
  }
}

demo <- read_checked("data-sample/demo.rds")
if (!is.null(demo) && !is.null(bundles$SRER) && !identical(demo, bundles$SRER))
  note("demo.rds is not an exact object copy of the SRER site bundle")

# ---- expected flora and authority ------------------------------------------
expected_files <- list.files("data/expected", pattern = "^[A-Z]{4}[.]rds$", full.names = TRUE)
expected_codes <- sort(sub("[.]rds$", "", basename(expected_files)))
if (length(expected_codes) != EXPECTED_REFERENCE_SITE_COUNT ||
    any(!expected_codes %in% EXPECTED_SITES))
  note(sprintf("expected-flora set must contain exactly %d known sites; got %d",
               EXPECTED_REFERENCE_SITE_COUNT, length(expected_codes)))
for (path in expected_files) {
  expected <- read_checked(path)
  if (is.null(expected)) next
  if (!is.list(expected) || !identical(expected$status, "ok") ||
      is.null(expected$reference_species) || !is.data.frame(expected$reference_species) ||
      !nrow(expected$reference_species)) {
    note(sprintf("%s is not a usable expected-flora bundle", path))
  } else {
    required <- c("plantsym", "sciname", "comname", "rangeprod", "is_aggregate", "is_dominant")
    missing <- setdiff(required, names(expected$reference_species))
    if (length(missing)) note(sprintf("%s expected flora lacks: %s", path, paste(missing, collapse = ",")))
    if ("plantsym" %in% names(expected$reference_species) &&
        anyDuplicated(as.character(expected$reference_species$plantsym)))
      note(sprintf("%s has duplicate expected plant symbols", path))
  }
}

completeness <- read_checked("data/expected/completeness_index.rds")
if (!is.null(completeness) &&
    (!is.data.frame(completeness) ||
     !all(c("site", "pct_detected", "n_ref", "n_overlap", "dom_obs", "dom_total", "status") %in% names(completeness)) ||
     !identical(sort(as.character(completeness$site)), expected_codes)))
  note("completeness_index does not match the bundled expected-flora site set")

provenance <- read_checked("data/expected/provenance.rds")
if (!is.null(provenance) &&
    (!is.data.frame(provenance) ||
     !all(c("site", "status", "ecoclassid", "n_expected") %in% names(provenance)) ||
     !identical(sort(as.character(provenance$site)), EXPECTED_SITES)))
  note("expected-flora provenance must describe all 46 sites")

authority <- read_checked("data/authority/plants_lookup.rds")
if (!is.null(authority)) {
  required <- c("authority", "synonyms", "n_symbols", "n_resolved",
                "n_synonyms", "n_failed", "built_for", "fetchedAt")
  if (!is.list(authority) || length(setdiff(required, names(authority)))) {
    note("plant authority container is incomplete")
  } else {
    columns <- c("accepted_symbol", "sci_name", "nativity_usda", "growth_habit",
                 "duration")
    if (!is.data.frame(authority$authority) || !nrow(authority$authority) ||
        length(setdiff(columns, names(authority$authority))))
      note("plant authority table is empty or lacks required columns")
    if (!identical(sort(as.character(authority$built_for)), EXPECTED_SITES))
      note("plant authority built_for receipt does not cover all 46 sites")
    if (length(authority$synonyms) && is.null(names(authority$synonyms)))
      note("plant authority synonym map is unnamed")
  }
}

if (!is.null(completeness) && is.data.frame(completeness) &&
    !is.null(authority) && is.list(authority) &&
    length(bundles) == length(EXPECTED_SITES)) {
  rebuilt_rows <- lapply(expected_codes, function(site) {
    expected <- load_expected(site, "data/expected")
    comparison <- if (is.null(expected)) NULL else
      expected_vs_observed(bundles[[site]]$occ, expected, authority, ground = bundles[[site]]$ground)
    if (is.null(comparison)) return(NULL)
    # Same applicability rule as scripts/build_completeness_index.R: cropland
    # sites carry pct_detected NA and a cropland status.
    # the map colour (2026-12): the share found in 10 of the event's plots
    r10 <- completeness_r10(bundles[[site]]$occ, expected, authority,
                            ground = bundles[[site]]$ground, site = site)
    data.frame(
      site = site, pct_detected = comparison$overlap_pct,
      n_ref = comparison$n_ref, n_overlap = comparison$n_overlap,
      dom_obs = comparison$dom_obs, dom_total = comparison$dom_total,
      status = comparison$applicability$status,
      n_plots = as.integer(r10$n_plots), pct_detected_r10 = r10$pct,
      stringsAsFactors = FALSE)
  })
  rebuilt_rows <- rebuilt_rows[!vapply(rebuilt_rows, is.null, logical(1))]
  rebuilt <- if (length(rebuilt_rows)) do.call(rbind, rebuilt_rows) else data.frame()
  required <- c("site", "pct_detected", "n_ref", "n_overlap", "dom_obs", "dom_total", "status",
                "n_plots", "pct_detected_r10")
  if (!all(required %in% names(completeness)) ||
      !all(required %in% names(rebuilt))) {
    note("completeness_index cannot be reconciled to current bundles")
  } else {
    actual <- completeness[order(completeness$site), required, drop = FALSE]
    expected <- rebuilt[order(rebuilt$site), required, drop = FALSE]
    rownames(actual) <- rownames(expected) <- NULL
    if (!isTRUE(all.equal(actual, expected, tolerance = 1e-10,
                          check.attributes = FALSE)))
      note("completeness_index metrics differ from the current plant/reference bundles")
  }
}

# ---- exact manifest ---------------------------------------------------------
if (!file.exists("manifest.json")) {
  note("manifest.json is missing")
} else {
  manifest <- tryCatch(jsonlite::fromJSON("manifest.json", simplifyVector = FALSE),
                       error = function(error) error)
  if (inherits(manifest, "error")) {
    note(sprintf("manifest JSON parse failed: %s", conditionMessage(manifest)))
  } else {
    runtime_files <- c(
      "global.R", "ui.R", "server.R",
      list.files("R", pattern = "[.]R$", full.names = TRUE),
      list.files("www", recursive = TRUE, full.names = TRUE),
      Sys.glob("data/*.rds"),
      "data/driver_priors.csv",
      list.files("data/sites", pattern = "[.]rds$", full.names = TRUE),
      list.files("data/env", pattern = "[.]rds$", full.names = TRUE),
      list.files("data/expected", pattern = "[.]rds$", full.names = TRUE),
      list.files("data/source", pattern = "[.](txt|json)$", full.names = TRUE),
      "data/authority/plants_lookup.rds",
      list.files("data-sample", pattern = "[.]rds$", full.names = TRUE)
    )
    runtime_files <- sort(unique(runtime_files[file.exists(runtime_files)]))
    declared <- sort(names(manifest$files %||% list()))
    if (!identical(declared, runtime_files))
      note(sprintf("manifest file set differs: missing=[%s] extra=[%s]",
                   paste(setdiff(runtime_files, declared), collapse = ","),
                   paste(setdiff(declared, runtime_files), collapse = ",")))
    present <- intersect(declared, runtime_files)
    bad_checksums <- vapply(present, function(path) {
      expected <- tolower(as.character(manifest$files[[path]]$checksum %||% ""))
      actual <- tolower(unname(tools::md5sum(path)))
      !identical(expected, actual)
    }, logical(1))
    if (any(bad_checksums))
      note(sprintf("manifest checksum mismatch: %s",
                   paste(present[bad_checksums], collapse = ",")))
    if (!identical(as.character(manifest$platform %||% ""), EXPECTED_R_PLATFORM))
      note(sprintf("manifest platform is %s, expected %s",
                   manifest$platform %||% "<missing>", EXPECTED_R_PLATFORM))

    packages <- manifest$packages %||% list()
    keys <- names(packages)
    missing <- setdiff(REQUIRED_RUNTIME_PACKAGES, keys)
    forbidden <- intersect(FORBIDDEN_RUNTIME_PACKAGES, keys)
    if (length(missing)) note(sprintf("manifest lacks runtime packages: %s", paste(missing, collapse = ",")))
    if (length(forbidden)) note(sprintf("manifest contains forbidden packages: %s", paste(forbidden, collapse = ",")))
    for (package in keys) {
      info <- packages[[package]]
      if (!identical(as.character(info$description$Package %||% ""), package) ||
          !nzchar(as.character(info$description$Version %||% "")))
        note(sprintf("manifest package identity is incomplete: %s", package))
      if (!package %in% names(EXPECTED_GEO_PINS) &&
          (!identical(as.character(info$Source %||% ""), "CRAN") ||
           !identical(as.character(info$Repository %||% ""), EXPECTED_REPOSITORY)))
        note(sprintf("ordinary package provenance is not pinned: %s", package))
    }
    for (package in names(EXPECTED_GEO_PINS)) {
      info <- packages[[package]]
      if (is.null(info)) {
        note(sprintf("manifest lacks geospatial package: %s", package))
        next
      }
      expected_ref <- paste0("url::", unname(EXPECTED_GEO_URLS[[package]]))
      if (!identical(as.character(info$description$Version %||% ""),
                     unname(EXPECTED_GEO_PINS[[package]])) ||
          !identical(as.character(info$Source %||% ""), "CRAN") ||
          !identical(as.character(info$Repository %||% ""),
                     if (package == "terra") "https://cran.r-project.org" else
                       "https://packagemanager.posit.co/cran/2026-07-15") ||
          !identical(as.character(info$description$RemoteType %||% ""), "url") ||
          !identical(as.character(info$description$RemotePkgRef %||% ""), expected_ref) ||
          nzchar(as.character(info$description$Built %||% "")))
        note(sprintf("geospatial package provenance is invalid: %s", package))
    }
  }
}

if (length(problems)) {
  for (problem in problems)
    cat(sprintf("::error title=Plant Diversity release verification::%s\n", problem))
  stop(sprintf("Plant Diversity release verification FAILED with %d problem(s).",
               length(problems)), call. = FALSE)
}

cat("Plant Diversity release verification PASSED: 46 plant + 46 environment bundles, references, indexes, demo, and exact manifest.\n")
