#!/usr/bin/env Rscript

# Build data/annual_signals.rds, this app's feed for the NEON Cross-Product
# Response Atlas, under the suite contract "neon-annual-signals-v1": a plain
# data frame, one row per site, year and signal,
#
#   site (chr), year (int), signal (chr), value (num), unit (chr),
#   effort (num), effort_unit (chr), thin (lgl), note (chr)
#
# with the attributes contract, product, release, data_through, thin_rule,
# signals (one sentence per signal) and survey_month (by site, the usual
# calendar month of the survey the feed uses; NA until the bundles carry the
# per-visit effort table the producer writes from the 2026-12 refresh on).
#
# Which survey: the site's fixed bout, or at monsoon-desert sites the
# late-summer survey (the 2026-12-15 ruling, annual_survey_rule()).  The site's
# setting is the climate layer's own (data/climate.rds), so the build stops
# without it.
#
# Signals (R/plant_helpers.R, plant_annual_signals_feed()):
#   plant_richness_m2  mean species per 1 m^2 quadrat, per plot, averaged over
#                      every plot surveyed that year in the site's survey;
#   plant_intro_pct    introduced share of relative cover on the same plots and
#                      quadrats (mean plot share).
# effort is the number of 1 m^2 quadrat-visits behind the value.  thin is TRUE
# for a site-year below the app's effort floor, max(5, half the site's median
# plots per year); its value stays filled and the reason is in `note`, which
# also names the survey.  The functions are the app's own (annual_plant_metrics(),
# annual_plot_effort()), so the app and the Atlas cannot disagree.
#
# Run from the repository root.  PDE_OUTPUT_ROOT permits an isolated build (the
# refresh workflow, ci/test.sh); the default is the repo.  Deterministic: the
# same bundles give an identical() object, with no build date or time in it.

suppressWarnings(suppressMessages(library(dplyr)))
source("R/site_metadata.R")
source("R/plant_release.R")
source("R/source_receipt.R")
source("R/plant_helpers.R")
source("R/climate.R")

root <- Sys.getenv("PDE_OUTPUT_ROOT", ".")
site_dir <- file.path(root, "data", "sites")
out_path <- file.path(root, "data", "annual_signals.rds")
expected_sites <- sort(as.character(neon_sites$site))
sites <- sort(sub("[.]rds$", "", list.files(site_dir, pattern = "[.]rds$")))
if (!identical(sites, expected_sites))
  stop("ANNUAL SIGNALS GATE FAILED: data/sites is not the complete 46-site family", call. = FALSE)

bundles <- stats::setNames(
  lapply(sites, function(site) readRDS(file.path(site_dir, paste0(site, ".rds")))), sites)
site_index <- readRDS(file.path(root, "data", "site_index.rds"))
# the bundles must form one receipt-complete source family before they feed anything
status <- resolve_plant_source_set(site_dir, site_index, expected_sites,
                                   lapply(bundles, `[[`, "meta"), require_bundle_metas = TRUE)

climate_path <- file.path(root, "data", "climate.rds")
if (!file.exists(climate_path))
  stop("ANNUAL SIGNALS GATE FAILED: data/climate.rds is missing; the site settings decide which survey each series uses", call. = FALSE)
clim <- climate_load(climate_path, priors = NULL)
if (is.null(clim))
  stop("ANNUAL SIGNALS GATE FAILED: data/climate.rds did not load as the shared climate layer", call. = FALSE)
settings <- annual_site_settings(clim)
if (!all(sites %in% names(settings)))
  stop(sprintf("ANNUAL SIGNALS GATE FAILED: no climate setting for %s",
               paste(setdiff(sites, names(settings)), collapse = ", ")), call. = FALSE)
signals <- plant_annual_signals_feed(bundles, release = status$neon_release, settings = settings)
saveRDS(signals, out_path, compress = "xz")
months <- attr(signals, "survey_month")
cat(sprintf("ANNUAL SIGNALS BUILT: %d rows, %d sites, %d thin site-year rows; %s; data through %s; survey month known at %d of %d sites.\n",
            nrow(signals), length(unique(signals$site)), sum(signals$thin),
            attr(signals, "release"), attr(signals, "data_through"),
            sum(!is.na(months)), length(months)))
