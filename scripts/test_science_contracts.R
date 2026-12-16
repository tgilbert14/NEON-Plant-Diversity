#!/usr/bin/env Rscript

# Executable science-contract fixtures. Metric tests use synthetic records;
# release-receipt tests inspect only committed local bytes. Nothing uses network.
suppressPackageStartupMessages(library(dplyr))
source("R/plant_release.R")
source("R/plant_helpers.R")
source("R/site_metadata.R")
source("R/source_receipt.R")
source("R/expected_qc.R")
source("R/env_helpers.R")
source("R/report_pdf.R")
source("R/sampling_notes.R")
source("scripts/plant_effort_table.R")

assert <- function(ok, msg) if (!isTRUE(ok)) stop(msg, call. = FALSE)
near <- function(x, y, tol = 1e-10) isTRUE(all.equal(x, y, tolerance = tol, check.attributes = FALSE))

# 0. Source provenance is a fail-closed family state machine. The frozen legacy
# bytes are exact, but their upstream build/release/cutoff remain unknown.
receipt_sites <- sort(as.character(neon_sites$site))
receipt_index <- readRDS("data/site_index.rds")
receipt_metas <- stats::setNames(lapply(receipt_sites, function(site) {
  readRDS(file.path("data", "sites", paste0(site, ".rds")))$meta
}), receipt_sites)
current_receipt <- resolve_plant_source_set(
  "data/sites", receipt_index, receipt_sites, receipt_metas,
  require_bundle_metas = TRUE
)
assert(current_receipt$provenance_class %in% c("legacy-partial", "query-snapshot"),
       "current plant family did not resolve to a registered receipt class")
if (identical(current_receipt$provenance_class, "legacy-partial")) {
  assert(identical(current_receipt$repository_imported_at, "2026-06-19") &&
         identical(current_receipt$bundle_commit,
                   "4ffcb24c3c1bf0dcab1f6c42fd3b9b5fe4de4e1e") &&
         identical(current_receipt$source_digest,
                   "8f967bf7d0369879d0e9d3ac1ce19717d755ae681bc8eaa6d1341c3ade1f2a8a") &&
         identical(current_receipt$receipt_basis,
                   "legacy repository import commit date; not an upstream fetch cutoff") &&
         is.na(current_receipt$built_at) && is.na(current_receipt$neon_release) &&
         is.na(current_receipt$source_cutoff),
         "legacy source receipt overstates upstream provenance")
  bad_receipt <- PLANT_SOURCE_RECEIPT
  bad_receipt$site_inventory_sha256 <- paste(rep("0", 64L), collapse = "")
  bad_receipt_failed <- tryCatch({
    verify_legacy_plant_source_receipt("data/sites", receipt_sites, bad_receipt)
    FALSE
  }, error = function(error) TRUE)
  assert(bad_receipt_failed,
         "an unregistered 46-site family passed the legacy receipt gate")
} else {
  assert(.receipt_iso_date(current_receipt$built_at) &&
         .receipt_iso_date(current_receipt$source_cutoff) &&
         .receipt_hex(current_receipt$source_digest, 64L) &&
         grepl(current_receipt$source_digest, current_receipt$source_receipt_id,
               fixed = TRUE),
         "current query-snapshot receipt is incomplete")
}

# Receipt-state fixtures start from stripped metadata so they remain valid after
# the repository itself advances from the legacy family to a reviewed refresh.
fixture_index <- receipt_index
for (field in PLANT_REFRESH_RECEIPT_FIELDS) attr(fixture_index, field) <- NULL
fixture_metas <- lapply(receipt_metas, function(meta) {
  meta[PLANT_REFRESH_RECEIPT_FIELDS] <- NULL
  meta
})
partial_metas <- fixture_metas
partial_metas[[1L]]$built_at <- "2026-07-18"
partial_failed <- tryCatch({
  resolve_plant_source_set("data/sites", fixture_index, receipt_sites,
                           partial_metas, require_bundle_metas = TRUE)
  FALSE
}, error = function(error) grepl("partial or mixed", conditionMessage(error)))
assert(partial_failed, "a partial future source receipt fell back to legacy mode")
future_values <- list(
  receipt_version = "plant-source-receipt-v2",
  product = "DP1.10058.001",
  built_at = "2026-07-18",
  source_start = "2013-01",
  source_cutoff = "2026-06-30",
  source_receipt_id = paste0("plant-query-fixture-sha256-",
                             paste(rep("a", 64L), collapse = "")),
  query_package = "basic",
  neon_utilities_version = "2.4.2",
  source_digest = paste(rep("a", 64L), collapse = ""),
  builder_commit = paste(rep("b", 40L), collapse = ""),
  neon_release = NA_character_
)
future_index <- fixture_index
for (field in names(future_values)) attr(future_index, field) <- future_values[[field]]
future_metas <- fixture_metas
for (site in names(future_metas))
  for (field in names(future_values))
    future_metas[[site]][[field]] <- future_values[[field]]
future_receipt <- resolve_plant_source_set(
  "data/sites", future_index, receipt_sites, future_metas,
  require_bundle_metas = TRUE
)
assert(identical(future_receipt$provenance_class, "query-snapshot") &&
       identical(future_receipt$source_cutoff, "2026-06-30") &&
       is.na(future_receipt$neon_release),
       "a complete query-snapshot receipt did not resolve as refreshed data")
future_search <- list(
  built_at = future_receipt$built_at,
  repository_imported_at = future_receipt$repository_imported_at,
  neon_release = future_receipt$neon_release,
  source_start = future_receipt$source_start,
  source_cutoff = future_receipt$source_cutoff,
  source_receipt_id = future_receipt$source_receipt_id,
  source_digest = future_receipt$source_digest,
  source_receipt_basis = future_receipt$receipt_basis,
  source_provenance_class = future_receipt$provenance_class,
  source_bundle_commit = future_receipt$bundle_commit,
  query_package = future_receipt$query_package,
  neon_utilities_version = future_receipt$neon_utilities_version
)
verify_plant_search_receipt(future_search, future_receipt)
future_search$source_cutoff <- "2026-06-29"
stale_search_failed <- tryCatch({
  verify_plant_search_receipt(future_search, future_receipt)
  FALSE
}, error = function(error) grepl("differs", conditionMessage(error)))
assert(stale_search_failed, "a stale search-index source receipt passed")
midmonth_values <- future_values
midmonth_values$source_cutoff <- "2026-06-29"
midmonth_failed <- tryCatch({
  .validate_plant_refresh_receipt(midmonth_values)
  FALSE
}, error = function(error) TRUE)
assert(midmonth_failed, "a mid-month cutoff passed the monthly query receipt")
future_metas[[1L]]$source_digest <- paste(rep("c", 64L), collapse = "")
future_metas[[1L]]$source_receipt_id <- paste0(
  "plant-query-fixture-sha256-", future_metas[[1L]]$source_digest
)
mixed_failed <- tryCatch({
  resolve_plant_source_set("data/sites", future_index, receipt_sites,
                           future_metas, require_bundle_metas = TRUE)
  FALSE
}, error = function(error) grepl("differs", conditionMessage(error)))
assert(mixed_failed, "mixed refreshed source digests passed the family gate")

# Raw fetch/build boundaries reject plausible-looking cross-site and malformed
# records before they can become runtime keys or source-vintage evidence.
raw_rows <- data.frame(
  siteID = c("SRER", "SRER"),
  plotID = c("SRER_001", "SRER_002"),
  endDate = c("2013-01-01", "2026-06-30T23:59:59.125Z"),
  stringsAsFactors = FALSE
)
validate_plant_source_rows(
  raw_rows, "SRER", "fixture", "2013-01-01", "2026-06-30"
)
row_gate_fails <- function(frame, consumed = NULL) {
  tryCatch({
    validate_plant_source_rows(
      frame, "SRER", "fixture", "2013-01-01", "2026-06-30", consumed
    )
    FALSE
  }, error = function(error) TRUE)
}
foreign_site <- raw_rows
foreign_site$siteID[1L] <- "ABBY"
assert(row_gate_fails(foreign_site),
       "a foreign siteID passed the raw-row boundary")
foreign_plot <- raw_rows
foreign_plot$plotID[1L] <- "ABBY_001"
assert(row_gate_fails(foreign_plot),
       "a foreign retained plotID passed behind a matching siteID")
malformed_date <- raw_rows
malformed_date$endDate[1L] <- "2013-01-01garbage"
assert(row_gate_fails(malformed_date),
       "an endDate with trailing junk passed the raw-row boundary")
invalid_clock <- raw_rows
invalid_clock$endDate[1L] <- "2013-01-01T25:00:00Z"
assert(row_gate_fails(invalid_clock),
       "an endDate with an invalid clock passed the raw-row boundary")
out_of_window <- raw_rows
out_of_window$endDate[1L] <- "2012-12-31"
assert(row_gate_fails(out_of_window),
       "an out-of-window endDate passed the raw-row boundary")
masked_rows <- rbind(raw_rows[1L, ], foreign_plot[1L, ])
validate_plant_source_rows(
  masked_rows, "SRER", "fixture", "2013-01-01", "2026-06-30",
  c(TRUE, FALSE)
)
assert(row_gate_fails(masked_rows, c(TRUE, TRUE)),
       "the consumed-row mask failed to gate a foreign retained plotID")

occ_row <- function(plotID, subplotID, year, bout, taxonID, scientificName,
                    nativity = "Native", status = "N", cover = 10,
                    scale = 1, row_id = NA_character_) {
  data.frame(
    plotID = plotID, subplotID = subplotID, scale = scale, year = year, bout = bout,
    taxonID = taxonID, scientificName = scientificName, taxonRank = "species",
    family = "Fixtureaceae", nativity = nativity, nativeStatusCode = status,
    percentCover = cover, is_species = TRUE, plotType = "distributed",
    nlcdClass = "fixture", lat = 0, lng = 0, row_id = row_id,
    stringsAsFactors = FALSE)
}

# 1. One deterministic bout per plot-year, then one latest year per plot.
snap_fx <- rbind(
  occ_row("SRER_001", "31_1", 2020, 1, "OLD", "Old species", row_id = "old"),
  occ_row("SRER_001", "31_1", 2020, 2, "NEW", "New species", row_id = "new"),
  occ_row("SRER_001", "31_1", 2021, 1, "NOW", "Now species", row_id = "now"),
  occ_row("SRER_002", "31_1", 2020, NA, "B", "Beta species", row_id = "beta"))
py <- snapshot_by_plot_year(snap_fx)
assert(setequal(py$row_id, c("new", "now", "beta")), "snapshot_by_plot_year pooled or selected the wrong bout")
sup <- attr(py, "snapshot_support")
assert(nrow(sup) == 3L && sup$n_bouts_observed[sup$plotID == "SRER_001" & sup$year == 2020] == 2L,
       "snapshot support did not retain observed-bout counts")
# (k) The retired per-plot latest-year rule survives only as the legacy
# reconciliation helper and still reproduces its old selection exactly.
latest <- legacy_plot_latest_snapshot(snap_fx)
assert(setequal(latest$row_id, c("now", "beta")), "legacy_plot_latest_snapshot no longer reproduces the v1 rule")
# Under contract v2 latest_snapshot() is grain_snapshot(): snap_fx is 1 m^2-only,
# so there is no full-grain event; F is a zero-row frame, never an error.
latest_v2 <- latest_snapshot(snap_fx)
assert(is.data.frame(latest_v2) && nrow(latest_v2) == 0L && is.null(attr(latest_v2, "event")),
       "latest_snapshot() returned 1 m^2-only rows as a grain snapshot")
latest_sup <- attr(latest_v2, "snapshot_support")
assert(!is.null(latest_sup) && setequal(latest_sup$plotID, c("SRER_001", "SRER_002")) &&
       all(!latest_sup$in_snapshot) && all(latest_sup$status == "no full-grain year at site"),
       "an empty grain snapshot did not report that the site has no full-grain year")
set.seed(42)
py_perm <- snapshot_by_plot_year(snap_fx[sample(seq_len(nrow(snap_fx))), ])
assert(identical(sort(py$row_id), sort(py_perm$row_id)), "bout selection depends on input row order")

# 2. Annual responses (2026-12 effort contract): one fixed bout for the whole
# record (the bout with the most plot-years), years below the effort floor
# max(5, half the median plots per year) left out before the recurrent panel is
# built, and the panel is the plots present in every remaining year.
annual_fx <- do.call(rbind, c(
  lapply(sprintf("SRER_%03d", 1:6), function(p) rbind(
    occ_row(p, "31_1", 2020, 1, "A", "Alpha species", cover = 10),
    occ_row(p, "31_1", 2021, 1, "A", "Alpha species", cover = 20))),
  list(
    # a second visit to one plot in 2020: never used, the fixed bout is 1
    occ_row("SRER_001", "31_1", 2020, 2, "OLD", "Old species", cover = 50),
    occ_row("SRER_001", "31_1", 2020, 2, "A", "Alpha species", cover = 40),
    # a plot surveyed in 2020 only: not recurrent
    occ_row("SRER_007", "31_1", 2020, 1, "C", "Gamma species", cover = 99),
    occ_row("SRER_007", "31_2", 2020, 1, "D", "Delta species", cover = 99),
    # 2022: two plots, below the floor of 5 -> hollow, never shrinks the panel
    occ_row("SRER_001", "31_1", 2022, 1, "A", "Alpha species", cover = 70),
    occ_row("SRER_002", "31_1", 2022, 1, "A", "Alpha species", cover = 70))))
assert(identical(annual_fixed_bout(annual_fx), "1"), "the fixed bout is not the bout with the most plot-years")
rich_ts <- balanced_plant_metric_series(annual_fx, "richness")
assert(identical(attr(rich_ts, "panel_plotIDs"), sprintf("SRER_%03d", 1:6)),
       "changing plot effort or a thin year leaked into the recurrent panel")
assert(identical(rich_ts$in_panel, c(TRUE, TRUE, FALSE)) && identical(rich_ts$n_plots, c(6L, 6L, 2L)) &&
       near(rich_ts$value, c(1, 1, 1)) && is.null(attr(rich_ts, "unavailable")),
       "annual richness is not the fixed-bout, floored, balanced estimand")
assert(identical(rich_ts$note[3], "2022: 2 plots surveyed, below this site's effort floor; not in the trend panel.") &&
       all(is.na(rich_ts$note[1:2])) && near(attr(rich_ts, "floor"), 5),
       "a year below the effort floor does not carry the floor note")
cov_ts <- balanced_plant_metric_series(annual_fx, "total_cover")
assert(near(cov_ts$value[cov_ts$in_panel], c(10, 20)) && near(cov_ts$value[!cov_ts$in_panel], 70),
       "annual cover pooled the other bout or a non-recurrent plot")
eff_fx <- annual_plot_effort(annual_plant_metrics(annual_fx))
assert(identical(eff_fx$n_plots, c(7L, 6L, 2L)) && identical(eff_fx$thin, c(FALSE, FALSE, TRUE)) &&
       near(attr(eff_fx, "median_plots"), 6),
       "the effort table does not count plots in the fixed bout")
# fewer than 5 plots in every year: no trend at all, and the message says why
tiny_fx <- annual_fx[annual_fx$plotID %in% c("SRER_001", "SRER_002") & annual_fx$bout == 1, ]
tiny_ts <- balanced_plant_metric_series(tiny_fx, "richness")
assert(identical(attr(tiny_ts, "unavailable"), ANNUAL_UNAVAILABLE_TXT) && !any(tiny_ts$in_panel) &&
       identical(ANNUAL_UNAVAILABLE_TXT, "Annual trend unavailable: too few plots were surveyed in every year."),
       "a panel under 5 plots was drawn as a trend")
assert(identical(trend_segments(c(2015, 2016, 2017, 2019, 2020, 2022)), c(1L, 1L, 1L, 2L, 2L, 3L)) &&
       identical(trend_segments(c(2018, 2019)), c(1L, 2L)),
       "a trend line crosses a gap year or the 2019 redesign")
trend_fx <- rbind(
  annual_fx,
  # A plot with 1 m^2 presence but no recorded cover enters the richness panel
  # (annual richness is the 1 m^2 grain) but not the introduced-cover panel.
  occ_row("SRER_008", "31_1_1", 2020, 1, "E", "Epsilon species", "Introduced", "I", scale = 1, cover = NA),
  occ_row("SRER_008", "31_1_1", 2021, 1, "E", "Epsilon species", "Introduced", "I", scale = 1, cover = NA))
trend <- native_trend(trend_fx)
pct_support <- balanced_plant_metric_series(trend_fx, "pct_introduced")
rich_support <- balanced_plant_metric_series(trend_fx, "n_introduced")
in_tr <- trend$in_panel
assert(identical(trend$n_plots, pct_support$n_plots) &&
       identical(trend$n_sampling_units, pct_support$n_sampling_units) &&
       all(rich_support$n_plots[rich_support$in_panel] > trend$n_plots[in_tr]) &&
       all(trend$n_introduced == 0) && identical(trend$in_panel, c(TRUE, TRUE, FALSE)),
       "introduced-cover trend labels support from the richness panel")
set.seed(99)
rich_perm <- balanced_plant_metric_series(annual_fx[sample(seq_len(nrow(annual_fx))), ], "richness")
assert(near(rich_ts$value, rich_perm$value) && identical(rich_ts$n_plots, rich_perm$n_plots),
       "annual estimand depends on record order")
watch_fx <- rbind(
  occ_row("SRER_001", "31_1", 2020, 1, "INV", "Introduced species", "Introduced", "I", 20),
  occ_row("SRER_002", "31_1", 2020, 1, "NAT", "Native species", "Native", "N", 40))
watch <- invasive_watchlist(watch_fx)
assert(nrow(watch) == 1L && watch$n_supported_plots == 2L && near(watch$mean_cover, 10),
       "watchlist mean cover is still conditioned on presence-only plots")
watch_sp <- species_summary(watch_fx)
assert(near(watch_sp$mean_cover[watch_sp$scientificName == "Introduced species"], 10),
       "species summary does not share the supported-plot cover contract")
cross <- species_cross_scale_occurrence(watch_fx)
assert(grepl("no spread", attr(cross, "interpretation"), fixed = TRUE),
       "cross-scale occurrence retained a spread/management interpretation")

# 3. Exact bias-corrected Chao2, including Q2 == 0 lower-bound semantics.
chao_fx <- rbind(
  occ_row("P", "u1", 2020, 1, "A", "Alpha species"),
  occ_row("P", "u2", 2020, 1, "B", "Beta species"),
  occ_row("P", "u1", 2020, 1, "C", "Gamma species"),
  occ_row("P", "u2", 2020, 1, "C", "Gamma species"),
  occ_row("P", "u1", 2020, 1, "D", "Delta species"),
  occ_row("P", "u2", 2020, 1, "D", "Delta species"),
  occ_row("P", "u3", 2020, 1, "D", "Delta species"),
  occ_row("P", "u4", 2020, 1, "D", "Delta species"))
ch <- chao2(chao_fx)
assert(ch$S_obs == 4L && ch$m == 4L && ch$Q1 == 2L && ch$Q2 == 1L,
       "Chao2 incidence sufficient statistics are wrong")
assert(near(ch$chao2, 4.4) && isTRUE(ch$lower_bound) && is.na(ch$hi) && ch$lo == 4,
       "bias-corrected Chao2/lower-bound contract is wrong for Q2 > 0")
chao_zero <- chao_fx[!(chao_fx$taxonID == "C"), ]
ch0 <- chao2(chao_zero)
assert(ch0$Q2 == 0L && near(ch0$chao2, 3.8), "bias-corrected Chao2 is wrong for Q2 == 0")

# 4. Species-area support counts only finite plot estimates.
sa_fx <- rbind(
  occ_row("P1", "31_1", 2020, 1, "A", "Alpha species", scale = 1),
  occ_row("P1", "31_10", 2020, 1, "B", "Beta species", scale = 10),
  occ_row("P1", "31_100", 2020, 1, "C", "Gamma species", scale = 100),
  occ_row("P2", "31_10", 2020, 1, "B", "Beta species", scale = 10),
  occ_row("P2", "31_100", 2020, 1, "C", "Gamma species", scale = 100))
sa <- species_area_site(sa_fx)
a1 <- sa[sa$area_m2 == 1, ]
assert(a1$n == 1L && is.na(a1$sd) && is.finite(a1$richness),
       "species-area n/SD includes a plot with a missing scale")

# 5. Contradictory NEON nativity routes to Unknown/review; L48 authority is gated.
nat_fx <- rbind(
  occ_row("SRER_001", "31_1_1", 2020, 1, "X", "Conflict species", "Native", "N"),
  occ_row("SRER_001", "32_1_2", 2020, 1, "X", "Conflict species", "Introduced", "I"),
  occ_row("SRER_001", "31_10_1", 2020, 1, "X", "Conflict species", "Native", "N", cover = NA, scale = 10),
  occ_row("SRER_001", "31_100", 2020, 1, "X", "Conflict species", "Native", "N", cover = NA, scale = 100))
auth <- list(authority = data.frame(accepted_symbol = "X", nativity_usda = "Introduced",
                                    stringsAsFactors = FALSE), synonyms = character())
obs <- observed_species(nat_fx, auth)
assert(nrow(obs) == 1L && isTRUE(obs$nativity_conflict) && obs$nativity == "Unknown",
       "within-NEON nativity conflict was silently resolved by mode")
nat_plot <- plot_summary(nat_fx)
assert(nat_plot$n_native == 0L && nat_plot$n_introduced == 0L && nat_plot$n_unknown == 1L,
       "a contradictory taxon contributed to both native and introduced plot metrics")
mm <- flag_nativity_mismatch(nat_fx, auth)
assert(mm$n == 0L, "an unresolved within-NEON conflict became a USDA mismatch")
ak_fx <- rbind(
  occ_row("BARR_001", "31_1_1", 2020, 1, "X", "Arctic species", "Native", "N"),
  occ_row("BARR_001", "31_10_1", 2020, 1, "X", "Arctic species", "Native", "N", cover = NA, scale = 10),
  occ_row("BARR_001", "31_100", 2020, 1, "X", "Arctic species", "Native", "N", cover = NA, scale = 100))
ak <- flag_nativity_mismatch(ak_fx, auth)
assert(identical(ak$eligible, FALSE) && ak$n == 0L && ak$state == "AK",
       "L48 nativity authority was applied outside the lower 48")
assert(grepl("Single NRCS ecological-site flora", expected_reference_scope(list(status = "ok")), fixed = TRUE),
       "expected-reference scope does not disclose the single-coordinate soil unit")
expected_fx <- list(status = "ok", reference_species = data.frame(
  plantsym = "REF", sciname = "Reference species", comname = "reference",
  rangeprod = 1, is_aggregate = FALSE, is_dominant = TRUE, stringsAsFactors = FALSE),
  ecoclassid = "R000TEST", ecosite_name = "Fixture site", mlra = "000X", source = "esd")
ev <- expected_vs_observed(nat_fx, expected_fx, auth)
assert(nrow(ev$C) == 1L && identical(ev$C$c_class, "review") &&
       !any(c("C_regional", "state_covered", "state_review_reason", "n_regional") %in% names(ev)),
       "observed-not-reference records did not remain in the provenance-safe review lane")
expected_all <- expected_fx
expected_all$reference_species$plantsym <- "X"
ev_all <- expected_vs_observed(nat_fx, expected_all, auth)
assert(nrow(ev_all$C) == 0L && identical(ev_all$C$c_class, character()),
       "a complete observed/reference overlap crashed or fabricated a review row")

# 6. Annual environment values require all 12 months; seasonal drivers are absent.
env_year <- function(y, n, signal) data.frame(
  year = y, ym = sprintf("%04d-%02d", y, seq_len(n)),
  precip_mm = rep(signal, n), stringsAsFactors = FALSE)
env_partial <- rbind(env_year(2020, 12, 1), env_year(2021, 11, 100))
ea <- env_annual(env_partial, "precip")
assert(nrow(ea) == 1L && ea$year == 2020 && ea$value == 12,
       "an incomplete annual climate window entered inference")
ms <- data.frame(year = 2012:2019, value = c(1, 2, 4, 3, 6, 5, 8, 7))
env_full <- do.call(rbind, Map(env_year, ms$year, MoreArgs = list(n = 12), signal = ms$value))
assert(is.null(plant_env_scan(ms, env_full, "precip_winter", lags = 0)),
       "removed seasonal driver entered inferential ranking")
pm1 <- plant_env_perm(ms, env_full, lags = 0, B = 99, seed = 5, only = "precip")
set.seed(8)
pm2 <- plant_env_perm(ms[sample(seq_len(nrow(ms))), ], env_full, lags = 0, B = 99, seed = 5, only = "precip")
assert(near(pm1$p, pm2$p) && near(pm1$top$r, pm2$top$r),
       "serially aware environment null depends on input row order")
verdict <- env_verdict(0.9, 0.01, 10)
assert(isTRUE(verdict$flag) && verdict$word == "exploratory association",
       "environment verdict overstates observational evidence")

# ---- Snapshot contract v2: labelled grain (F) and cover (Q) site events ------
full_plot <- function(plotID, year, bout, sp = "A", extra = NULL, cover = 10) {
  rows <- rbind(
    occ_row(plotID, "31_1_1", year, bout, sp, paste(sp, "species"), cover = cover),
    occ_row(plotID, "31_10_1", year, bout, sp, paste(sp, "species"), cover = NA, scale = 10),
    occ_row(plotID, "31_100", year, bout, sp, paste(sp, "species"), cover = NA, scale = 100))
  if (!is.null(extra)) rows <- rbind(rows, extra)
  rows
}
one_m_plot <- function(plotID, year, bout, sp = "A", cover = 10)
  occ_row(plotID, "31_1_1", year, bout, sp, paste(sp, "species"), cover = cover)

# (a) A 1 m^2-only latest year selects the earlier full-grain year for F and the
# latest year for Q; both carry labels.
ev_fx <- rbind(
  full_plot("SRER_001", 2023, 1), full_plot("SRER_002", 2023, 1), full_plot("SRER_003", 2023, 1),
  one_m_plot("SRER_001", 2024, 1, "B"), one_m_plot("SRER_002", 2024, 1, "B"),
  one_m_plot("SRER_003", 2024, 1, "B"))
ss_a <- site_snapshot(ev_fx)
F_a <- ss_a$grain; Q_a <- ss_a$cover
assert(all(F_a$year == 2023) && setequal(unique(F_a$scale), c(1, 10, 100)) &&
       all(Q_a$year == 2024) && all(Q_a$scale == 1),
       "a 1 m^2-only latest year leaked into the grain event or the cover event lagged")
assert(identical(ss_a$events$label[ss_a$events$kind == "grain"], "2023 · bout 1 · 3 plots · 1/10/100 m²") &&
       identical(ss_a$events$label[ss_a$events$kind == "cover"], "2024 · bout 1 · 3 plots · 1 m² cover") &&
       identical(attr(plot_summary(F_a, Q_a), "grain_event"), "2023 · bout 1 · 3 plots · 1/10/100 m²") &&
       identical(attr(plot_summary(F_a, Q_a), "cover_event"), "2024 · bout 1 · 3 plots · 1 m² cover"),
       "grain/cover events are not labelled on the snapshot and the mixed tables")

# (b) Every F plot carries 1, 10 and 100 m^2; a plot lacking 100 m^2 in the F
# bout is excluded and counted in support.
partial <- rbind(
  occ_row("SRER_004", "31_1_1", 2023, 1, "A", "A species"),
  occ_row("SRER_004", "31_10_1", 2023, 1, "A", "A species", cover = NA, scale = 10))
F_b <- grain_snapshot(rbind(ev_fx, partial))
scales_by_plot <- tapply(F_b$scale, F_b$plotID, function(x) all(c(1, 10, 100) %in% x))
sup_b <- attr(F_b, "snapshot_support")
assert(all(scales_by_plot) && !("SRER_004" %in% F_b$plotID) &&
       identical(sup_b$status[sup_b$plotID == "SRER_004"], "surveyed in event without all of 1/10/100 m²") &&
       sum(!sup_b$in_snapshot) == 1L && attr(F_b, "event")$n_plots == 3L,
       "a plot without all three grains entered F or vanished from support")

# (c) F bout = the bout with most full-grain plots; a tie goes to the later bout;
# input row order never changes the selection.
bout_fx <- rbind(
  full_plot("SRER_001", 2023, 1), full_plot("SRER_002", 2023, 1), full_plot("SRER_003", 2023, 1),
  full_plot("SRER_001", 2023, 2), full_plot("SRER_002", 2023, 2))
assert(identical(attr(grain_snapshot(bout_fx), "event")$bout, "1"),
       "grain event did not take the bout with the most full-grain plots")
tie_fx <- rbind(bout_fx, full_plot("SRER_003", 2023, 2))
assert(identical(attr(grain_snapshot(tie_fx), "event")$bout, "2"),
       "a full-grain bout tie did not go to the later bout")
set.seed(7)
tie_perm <- grain_snapshot(tie_fx[sample(seq_len(nrow(tie_fx))), ])
assert(identical(attr(tie_perm, "event")$bout, "2") && nrow(tie_perm) == 9L,
       "grain-event selection depends on input row order")

# (d) Q steps back a year when the newest year's best bout has fewer than
# max(3, ceiling(0.5 * n_plots(F))) plots.
step_fx <- rbind(
  full_plot("SRER_001", 2023, 1), full_plot("SRER_002", 2023, 1),
  full_plot("SRER_003", 2023, 1), full_plot("SRER_004", 2023, 1),
  one_m_plot("SRER_001", 2024, 1, "B"), one_m_plot("SRER_002", 2024, 1, "B"))
Q_d <- cover_snapshot(step_fx)
assert(identical(attr(Q_d, "event")$year, 2023) && all(Q_d$year == 2023) && all(Q_d$scale == 1),
       "cover event accepted a newest year below the plot floor")
step_fx2 <- rbind(step_fx, one_m_plot("SRER_003", 2024, 1, "B"))
assert(identical(attr(cover_snapshot(step_fx2), "event")$year, 2024),
       "cover event stepped back although the newest year met the plot floor")

# (e) The 10 m^2 point is the per-subplot union with its nested 1 m^2 quadrat,
# averaged over subplots; never the corner union of both 10 m^2 subplots.
sa_e <- rbind(
  occ_row("P1", "31_1_1", 2023, 1, "A", "Alpha species"),
  occ_row("P1", "31_10_1", 2023, 1, "B", "Beta species", cover = NA, scale = 10),
  occ_row("P1", "31_1_4", 2023, 1, "C", "Gamma species"),
  occ_row("P1", "31_10_4", 2023, 1, "C", "Gamma species", cover = NA, scale = 10),
  occ_row("P1", "31_10_4", 2023, 1, "D", "Delta species", cover = NA, scale = 10),
  occ_row("P1", "31_100", 2023, 1, "E", "Epsilon species", cover = NA, scale = 100))
sa_curve <- species_area_plot(sa_e, "P1")
assert(near(sa_curve$richness, c(1, 2, 5, 5)),
       "species-area 10 m^2 point merged the two 10 m^2 subplots of a corner")
assert(identical(subplot_cell(c("31_10_1", "31_1_1", "31_100")), c("31_1", "31_1", NA_character_)),
       "subplot_cell() does not nest a 1 m^2 quadrat in its own 10 m^2 subplot")

# (f) species_summary(F, Q)$mean_cover = sum(plot mean) / n_supported, and the
# search index emits exactly that number.
cov_fx <- rbind(
  full_plot("SRER_001", 2023, 1, "X"), full_plot("SRER_002", 2023, 1, "X"),
  full_plot("SRER_003", 2023, 1, "Y"),
  occ_row("SRER_001", "31_1_1", 2024, 1, "X", "X species", cover = 20),
  occ_row("SRER_001", "32_1_2", 2024, 1, "Y", "Y species", cover = 5),
  occ_row("SRER_002", "31_1_1", 2024, 1, "X", "X species", cover = 10),
  occ_row("SRER_002", "32_1_2", 2024, 1, "Y", "Y species", cover = 5),
  occ_row("SRER_003", "31_1_1", 2024, 1, "Y", "Y species", cover = 30))
ss_f <- site_snapshot(cov_fx)
sp_f <- species_summary(ss_f$grain, ss_f$cover)
x_cover <- sp_f$mean_cover[sp_f$scientificName == "X species"]
assert(near(x_cover, (20 / 2 + 10 / 2) / 3) &&
       sp_f$plots_with_cover[sp_f$scientificName == "X species"] == 2L,
       "species mean cover is not the structural-zero mean over supported cover plots")
taxa_f <- search_taxa_for_site("SRER", list(occ = cov_fx))
assert(near(taxa_f$mean_cover[taxa_f$scientificName == "X species"], x_cover) &&
       near(taxa_f$mean_cover, sp_f$mean_cover[match(taxa_f$scientificName, sp_f$scientificName)]) &&
       "plots_with_cover" %in% names(taxa_f),
       "the search index cover differs from species_summary(F, Q)")

# (g) Expected-vs-Observed cover: a species present in one of two supported
# plots has mean cover = its plot mean / 2 (never the presence-only mean).
g_fx <- rbind(
  full_plot("SRER_001", 2023, 1, "X", cover = 40),
  occ_row("SRER_001", "32_1_2", 2023, 1, "Y", "Y species", cover = 10),
  full_plot("SRER_002", 2023, 1, "Y", cover = 30))
g_ss <- site_snapshot(g_fx, min_plots = 2L)
g_obs <- observed_species(g_fx, NULL, snapshot = g_ss)
assert(nrow(g_ss$cover) == 3L &&
       near(g_obs$mean_cover[g_obs$sym == "X"], round((40 / 2) / 2, 2)),
       "observed_species() cover is conditioned on presence")

# (h) Annual richness has no odd/even split when 10/100 m^2 rows exist only in
# odd years: the series is the 1 m^2 grain, so it stays flat.
annual_h <- do.call(rbind, lapply(2019:2022, function(y) {
  base <- rbind(
    occ_row("SRER_001", "31_1_1", y, 1, "A", "A species"), occ_row("SRER_001", "31_1_1", y, 1, "B", "B species"),
    occ_row("SRER_001", "32_1_2", y, 1, "A", "A species"), occ_row("SRER_001", "32_1_2", y, 1, "C", "C species"),
    do.call(rbind, lapply(sprintf("SRER_%03d", 2:5), function(p) rbind(
      occ_row(p, "31_1_1", y, 1, "A", "A species"), occ_row(p, "31_1_1", y, 1, "D", "D species")))))
  if (y %% 2 == 1) base <- rbind(base,
    occ_row("SRER_001", "31_10_1", y, 1, "E", "E species", cover = NA, scale = 10),
    occ_row("SRER_001", "31_100", y, 1, "F", "F species", cover = NA, scale = 100),
    occ_row("SRER_002", "31_100", y, 1, "G", "G species", cover = NA, scale = 100))
  base
}))
rich_h <- balanced_plant_metric_series(annual_h, "richness")
assert(nrow(rich_h) == 4L && all(rich_h$in_panel) && near(rich_h$value, rep(2, 4)),
       "annual richness follows the biennial 10/100 m^2 schedule")

# (i) Environment verdicts need p < 0.10 and at least six matched years.
assert(identical(env_verdict(0.9, 0.2, 5)$word, "no clear pattern") &&
       identical(env_verdict(0.9, 0.05, 5)$word, "no clear pattern") &&
       identical(env_verdict(0.7, 0.05, 6)$word, "exploratory association") &&
       identical(env_verdict(0.5, 0.2, 8)$word, "no clear pattern") &&
       MIN_ENV_YEARS == 6L,
       "environment verdict fires on a short or unsupported series")

# (j) A cultivated-crop site has no applicable native reference: the buckets are
# still computed, the completeness percentage is NA.
crop_fx <- nat_fx
crop_fx$nlcdClass <- "cultivatedCrops"
crop_app <- reference_applicability(crop_fx)
crop_ev <- expected_vs_observed(crop_fx, expected_fx, auth)
assert(identical(crop_app$applies, FALSE) &&
       identical(crop_app$status, "cropland: no native reference applies") &&
       is.na(crop_ev$overlap_pct) && identical(crop_ev$applicability$applies, FALSE) &&
       is.data.frame(crop_ev$events) &&
       isTRUE(reference_applicability(nat_fx)$applies) && is.finite(ev$overlap_pct),
       "a native reference flora was scored against cropland")

# 7. The PDF must use the app's labelled events: Chao2 on the cover table (Q),
# species-area on the grain table (F), both from site_snapshot().
pdf_body <- paste(deparse(body(build_diversity_report)), collapse = "\n")
assert(grepl("site_snapshot(occ", pdf_body, fixed = TRUE) &&
       grepl("chao2(cover_tbl)", pdf_body, fixed = TRUE) &&
       grepl("species_area_site(grain_tbl)", pdf_body, fixed = TRUE) &&
       !grepl("latest_snapshot(", pdf_body, fixed = TRUE),
       "PDF estimators do not share the app snapshot contract")

# 8. Every emitted column has a strict unit/NA/estimand contract; no fallback.
cb <- plant_codebook(list("fixture.csv" = data.frame(
  plotID = "P1", percentCover = 10, snapshotContract = "latest plot year/bout",
  stringsAsFactors = FALSE)))
assert(all(c("meaning", "units", "na_semantics", "estimand") %in% names(cb)) &&
       all(nzchar(cb$meaning)) && all(nzchar(cb$na_semantics)) && all(nzchar(cb$estimand)),
       "codebook omitted field-level science metadata")
ground_cb <- plant_codebook(list("ground_cover_all.csv" = data.frame(
  plotID = "P1", subplotID = "31_1", year = 2020L, bout = 1L,
  otherVariables = "litter", groundCoverPct = 25, stringsAsFactors = FALSE)))
ground_row <- ground_cb[ground_cb$column == "groundCoverPct", , drop = FALSE]
assert(nrow(ground_row) == 1L && grepl("abiotic", ground_row$meaning) &&
       grepl("abiotic", ground_row$estimand),
       "ground-cover percent inherited the plant-occurrence dictionary contract")
empty_frame <- function(cols) as.data.frame(stats::setNames(replicate(length(cols), logical(0), simplify = FALSE), cols))
env_cols <- c("siteID", "ym", "date", "precip_mm", "temp_c", "temp_min", "temp_max",
              "flowering_pct", "flowering_pct_n", "greenup_pct", "greenup_pct_n",
              "fruiting_pct", "fruiting_pct_n", "source", "year")
prov_cols <- c(
  "artifact", "site", "builtAt", "neonRelease", "repositoryImportedAt",
  "sourceStart", "sourceCutoff", "sourceReceiptId", "sourceDigest",
  "sourceReceiptBasis", "sourceProvenanceClass", "sourceBundleCommit",
  "queryPackage", "neonUtilitiesVersion", "dpid", "exportedAt",
  "bundleFile", "bundleMd5", "snapshotContract", "estimatorContract",
  "sourceLicense"
)
ref_cols <- c("site", "referenceScope", "referenceLatitude", "referenceLongitude", "source",
              "ecoclassid", "ecositeName", "mlra", "queryDate", "sourceLicense")
rank_cols <- c("plant_metric", "driver", "driver_label", "spearman_r", "best_lag_years",
               "matched_years", "lag_search_p", "permutation_scope")
schema_cb <- plant_codebook(list(
  "environment_context.csv" = empty_frame(env_cols),
  "provenance.csv" = empty_frame(prov_cols),
  "reference_provenance.csv" = empty_frame(ref_cols),
  "context_association_scan.csv" = empty_frame(rank_cols)))
assert(nrow(schema_cb) == length(env_cols) + length(prov_cols) + length(ref_cols) + length(rank_cols),
       "strict codebook does not cover an emitted export schema")
unknown_failed <- tryCatch({
  plant_codebook(list("bad.csv" = data.frame(undocumented_field = 1)))
  FALSE
}, error = function(e) grepl("undocumented exported columns", conditionMessage(e), fixed = TRUE))
assert(unknown_failed, "codebook accepted an undocumented exported column")
assert(is.null(plant_codebook(list("empty.csv" = data.frame()))),
       "zero-column empty export crashed the codebook")

# ---- PD-39: observed_species() reads the RAW nativity for neon_status --------
assert(identical(obs$neon_status, "I|N"),
       "observed_species() neon_status read the already-resolved nativity (summarise gotcha)")

# ---- PD-14: the cover denominator is the event's sampled 1 m^2 units --------
den_occ <- rbind(
  full_plot("SRER_001", 2023, 1, "X", cover = 30))
den_ground <- data.frame(
  plotID = "SRER_001", subplotID = c("31_1_1", "32_1_2", "40_1_1", "41_1_4"),
  year = c(2023L, 2023L, 2023L, 2022L), bout = 1L,
  otherVariables = c("litter", "soil", "overstory", "litter"),
  percentCover = c(30, 60, 15, 99), stringsAsFactors = FALSE)
q_plain <- site_snapshot(den_occ, min_plots = 1L)$cover
q_ground <- site_snapshot(den_occ, ground = den_ground, min_plots = 1L)$cover
assert(nrow(attr(q_plain, "sampled_units")) == 1L && nrow(attr(q_ground, "sampled_units")) == 3L,
       "sampled_units() did not add the event's ground-cover quadrats (or took another year's)")
psc_plain <- plot_species_cover(q_plain); psc_ground <- plot_species_cover(q_ground)
assert(near(psc_plain$mean_cover, 30) && near(psc_ground$mean_cover, 10) &&
       near(psc_plain$mean_cover / psc_ground$mean_cover, 3),
       "ground-cover quadrats did not lower mean cover by the expected factor (3)")
sp_ground <- species_summary(site_snapshot(den_occ, ground = den_ground, min_plots = 1L)$grain, q_ground)
assert(near(sp_ground$mean_cover, 10), "species_summary() ignored the sampled-unit denominator")
# a quadrat holding only a coarse (genus) ID is a sampled unit
coarse_occ <- rbind(den_occ, transform(occ_row("SRER_001", "32_1_2", 2023, 1, "GEN", "Genus sp.", cover = 5),
                                       taxonRank = "genus", is_species = FALSE))
q_coarse <- site_snapshot(coarse_occ, min_plots = 1L)$cover
assert(near(plot_species_cover(q_coarse)$mean_cover, 15),
       "a coarse-only quadrat did not count as a sampled 1 m^2 unit")
# no per-plot rounding: 10 over 3 units stays 3.333..., not 3.33
round_occ <- full_plot("SRER_001", 2023, 1, "X", cover = 10)
q_round <- site_snapshot(round_occ, ground = den_ground, min_plots = 1L)$cover
assert(near(plot_species_cover(q_round)$mean_cover, 10 / 3),
       "plot_species_cover() still rounds per-plot means")
# units travel through the watchlist and a present invader is never exported as 0
wl_occ <- rbind(full_plot("SRER_001", 2023, 1, "N", cover = 50),
                occ_row("SRER_001", "32_1_2", 2023, 1, "INV", "Tiny invader", "Introduced", "I", cover = 0.01))
wl_ground <- data.frame(plotID = "SRER_001", subplotID = sprintf("%d_1_%d", rep(c(31, 32, 40, 41), each = 2), rep(1:2, 4)),
                        year = 2023L, bout = 1L, otherVariables = "soil", percentCover = 50, stringsAsFactors = FALSE)
wl_q <- site_snapshot(wl_occ, ground = wl_ground, min_plots = 1L)$cover
wl <- invasive_watchlist(wl_q)
assert(nrow(wl) == 1L && wl$mean_cover > 0 && near(wl$mean_cover, 0.01 / 8) && wl$n_supported_plots == 1L,
       "the watchlist exported 0 (or the wrong denominator) for a present invader")
# annual series: the selected bout's ground quadrats join the denominator
ann_occ <- rbind(one_m_plot("SRER_001", 2022, 1, "X", cover = 30), one_m_plot("SRER_001", 2023, 1, "X", cover = 30))
ann_g <- den_ground[den_ground$year == 2023, ]
ann <- annual_plant_metrics(ann_occ, ground = ann_g)
assert(near(ann$total_cover[ann$year == 2023], 10) && near(ann$total_cover[ann$year == 2022], 30) &&
       ann$n_sampling_units[ann$year == 2023] == 3L,
       "annual cover did not use the plot-year's sampled units")

# ---- PD-15: ground cover on the cover event, structural zero, canopy layer --
gs <- ground_summary(den_ground, q_ground)
assert(identical(gs$otherVariables, c("soil", "litter", "overstory")) &&
       near(gs$mean_cover, c(20, 10, 5)) && all(gs$n_units == 3L) &&
       near(gs$pct_quadrats_recorded, rep(100 / 3, 3)) &&
       identical(gs$layer, c("ground", "ground", "canopy")),
       "ground_summary() is not the event's structural-zero mean with overstory as a canopy layer")
assert(!is.null(ground_summary(den_ground)) && "pct_quadrats_recorded" %in% names(ground_summary(den_ground)),
       "the legacy ground_summary(ground) call broke")

# ---- PD-18 / PD-23: duplicate flag and the typed QC flag table --------------
dup_occ <- rbind(full_plot("SRER_001", 2023, 1, "X", cover = 18),
                 occ_row("SRER_001", "31_1_1", 2023, 1, "X", "X species", cover = 12))
dr <- flag_duplicate_records(dup_occ)
assert(dr$n == 1L && dr$rows$n_records == 2L && identical(dr$rows$covers, "18; 12"),
       "flag_duplicate_records() missed a same-key record pair")
qc_cols <- c("site", "flag", "level", "plotID", "subplotID", "year", "bout", "symbol",
             "scientificName", "family", "nativity", "usda_nativity", "n_plots",
             "observed_cover", "quadrat_cover_sum_pct", "n_records")
qc_clean <- qc_flags_table(den_occ, NULL, "SRER")
assert(identical(names(qc_clean), qc_cols) && nrow(qc_clean) == 0L &&
       is.integer(qc_clean$year) && is.numeric(qc_clean$observed_cover) && is.integer(qc_clean$n_records),
       "qc_flags_table() is not a typed zero-row frame on a clean site")
mm_occ <- rbind(full_plot("SRER_001", 2023, 1, "X", cover = 18),
                full_plot("SRER_002", 2023, 1, "X", cover = 18), full_plot("SRER_003", 2023, 1, "X", cover = 18),
                occ_row("SRER_001", "31_1_1", 2023, 1, "X", "X species", cover = 12),
                occ_row("SRER_002", "31_1_2", 2023, 1, "X", "X species", cover = 200),
                occ_row("SRER_002", "31_1_2", 2023, 1, "Y", "Y species", cover = 100))
mm_auth <- list(authority = data.frame(accepted_symbol = "X", nativity_usda = "Introduced",
                                       stringsAsFactors = FALSE), synonyms = character())
qc <- plant_qc(mm_occ, mm_auth, "SRER")
assert(identical(names(qc), qc_cols) &&
       setequal(qc$flag, c("nativity_mismatch", "cover_sum_gt_250", "duplicate_record")) &&
       identical(qc$level[qc$flag == "duplicate_record"], "info") &&
       qc$quadrat_cover_sum_pct[qc$flag == "cover_sum_gt_250"] == 300 &&
       identical(qc$usda_nativity[qc$flag == "nativity_mismatch"], "Introduced"),
       "qc_flags_table() did not stack the three typed flags")
qc_cb <- plant_codebook(list("qc_flags.csv" = qc, "qc_flags_empty.csv" = qc_clean,
                             "ground.csv" = gs, "watchlist.csv" = as.data.frame(wl)))
assert(nrow(qc_cb) == 2L * length(qc_cols) + ncol(gs) + ncol(wl),
       "plant_codebook() does not document the QC / ground / watchlist exports")
flag_cs <- flag_cover_sum(transform(mm_occ, bout = NA))
assert(all(flag_cs$rows$bout == "n/a"), "the missing-bout placeholder is not n/a")

# ---- release pin, DOI, citation, raw-row release gate ------------------------
assert(identical(PLANT_NEON_RELEASE, "RELEASE-2026") &&
       identical(plant_release_doi(), "https://doi.org/10.48443/9g4s-hq52") &&
       identical(plant_release_doi("RELEASE-2021"), "https://doi.org/10.48443/abge-r811") &&
       is.na(plant_release_doi("RELEASE-1999")) && is.na(plant_release_doi(NA)),
       "release DOI table is wrong")
assert(identical(plant_release_citation(), paste0(
  "NEON (National Ecological Observatory Network). Plant presence and percent cover ",
  "(DP1.10058.001), RELEASE-2026. https://doi.org/10.48443/9g4s-hq52. Dataset accessed ",
  "from https://data.neonscience.org. CC BY 4.0.")) &&
  !grepl("RELEASE|doi", plant_release_citation(NA)),
  "release citation is wrong (or invents a release for NA)")
rel_fx <- data.frame(release = c("RELEASE-2026", "PROVISIONAL", "RELEASE-2026"))
assert(length(plant_release_row_problems(rel_fx[c(1, 3), , drop = FALSE], "RELEASE-2026", "t")) == 0L &&
       length(plant_release_row_problems(rel_fx, "RELEASE-2026", "t")) == 1L &&
       length(plant_release_row_problems(rel_fx, "RELEASE-2026", "t", consumed = c(TRUE, FALSE, TRUE))) == 0L &&
       length(plant_release_row_problems(data.frame(x = 1), "RELEASE-2026", "t")) == 1L,
       "plant_release_row_problems() does not fail closed")
assert(identical(plant_data_through(list(list(years = 2016:2024), list(years = 2013:2020))), 2024L),
       "plant_data_through() is not the latest observation year")
# NEON's BibTeX carries the DOI in upper case; the key need not repeat it.
neon_bib <- "@misc{neon2026,\n  doi = {10.48443/9G4S-HQ52},\n  url = {https://data.neonscience.org/data-products/DP1.10058.001/RELEASE-2026}\n}"
assert(plant_citation_names_release(neon_bib, "RELEASE-2026") &&
       !plant_citation_names_release(neon_bib, "RELEASE-2025") &&
       !plant_citation_names_release("Plant presence and percent cover", "RELEASE-2026") &&
       !plant_citation_names_release(neon_bib, NA_character_),
       "plant_citation_names_release() does not match the release DOI case-insensitively")

# ---- NEON change log loader and per-site notices -----------------------------
cl_path <- tempfile(fileext = ".json")
writeLines('{"changeLogs":[
 {"dateRangeEnd":null,"dateRangeStart":"2025-12-31T00:00:00Z","id":110614,"issue":"DELA operations ended. Data collection stops.","issueDate":"2025-11-01T00:00:00Z","locationAffected":"DELA","resolution":null,"resolvedDate":null},
 {"dateRangeEnd":"2026-12-31T00:00:00Z","dateRangeStart":"2026-01-01T00:00:00Z","id":110012,"issue":"Data collection for plant diversity is temporarily suspended for calendar year 2026. Sampling resumes later.","issueDate":"2025-10-01T00:00:00Z","locationAffected":"All terrestrial sites","resolution":null,"resolvedDate":null},
 {"dateRangeEnd":"2019-12-31T00:00:00Z","dateRangeStart":"2019-01-01T00:00:00Z","id":16207,"issue":"Subplot design change.","issueDate":"2019-01-01T00:00:00Z","locationAffected":"All","resolution":"done","resolvedDate":"2019-02-01T00:00:00Z"}],
 "product":"DP1.10058.001","source":"https://data.neonscience.org/api/v0/products/DP1.10058.001"}', cl_path)
cl <- load_neon_change_log(cl_path)
assert(is.data.frame(cl) && identical(cl$id, c(16207L, 110012L, 110614L)) &&
       identical(attr(cl, "product"), "DP1.10058.001"),
       "load_neon_change_log() did not read and sort the changeLogs")
bad_json <- tempfile(fileext = ".json"); writeLines("{not json", bad_json)
assert(is.null(load_neon_change_log(bad_json)) && is.null(load_neon_change_log(tempfile())),
       "load_neon_change_log() errored on an absent or unparsable file")
n_dela <- plant_site_notices(cl, "DELA", as.Date("2024-12-31"))
n_srer <- plant_site_notices(cl, "SRER", as.Date("2024-12-31"))
assert(identical(n_dela$id, c(110012L, 110614L)) && identical(n_srer$id, 110012L) &&
       identical(n_srer$text, "Data collection for plant diversity is temporarily suspended for calendar year 2026.") &&
       identical(n_srer$date, "2025-10-01") &&
       nrow(plant_site_notices(cl, "SRER", as.Date("2026-06-01"))) == 0L &&
       nrow(plant_site_notices(NULL, "SRER", as.Date("2024-12-31"))) == 0L,
       "plant_site_notices() did not select site/All notices that start after the records")

# The raw-source inventory may sit beside the change log, and beside nothing else.
inv_dir <- file.path(tempfile(), "source"); dir.create(inv_dir, recursive = TRUE)
inv_path <- file.path(inv_dir, "plant-raw-SHA256SUMS.txt")
writeLines(sprintf("%s  ./%s_raw.rds", strrep("a", 64), c("JORN", "SRER")), inv_path)
inv_status <- list(provenance_class = "query-snapshot",
                   source_digest = digest::digest(file = inv_path, algo = "sha256", serialize = FALSE))
invisible(file.copy(cl_path, file.path(inv_dir, "neon-change-log.json")))
assert(isTRUE(verify_plant_durable_source_inventory(inv_status, c("SRER", "JORN"), inv_path)),
       "the raw-source inventory check rejected the NEON change log beside it")
writeLines("x", file.path(inv_dir, "stray.txt"))
assert(inherits(tryCatch(verify_plant_durable_source_inventory(inv_status, c("SRER", "JORN"), inv_path),
                         error = function(e) e), "error"),
       "the raw-source inventory check accepted a stray file in data/source")

# ---- PD-34: site allowlists before any readRDS path --------------------------
assert(is.null(load_env("../x")) && is.null(load_expected("../x")) &&
       is.null(load_env("srer")) && is.null(load_expected(c("SRER", "JORN"))),
       "load_env()/load_expected() accepted a non-site path component")

# ---- the independent oracle equals the app helpers on the SRER bundle --------
source("scripts/plant_oracle.R")
srer <- readRDS("data/sites/SRER.rds")
o <- oracle_site_metrics(srer$occ, srer$ground)
h <- snapshot_headlines(site_snapshot(srer$occ, ground = srer$ground))
assert(o$richness == h$species && o$n_plots == h$n_plots &&
       near(o$pct_introduced, h$pct_introduced) && o$n_introduced_species == h$n_introduced_species &&
       near(unname(o$species_area), unname(h$species_area)) && near(o$chao2, h$chao2) &&
       o$S_obs == h$S_obs,
       "the independent oracle disagrees with the app helpers on SRER")

# ---- 2026-12 sampling-effort contract: real sites -----------------------------
# Every estimator the effort audit changed, on a bundled site where the old and
# new values differ (the comment gives the value the app showed before).  These
# checks run the fixed-bout rule, which every site but the monsoon-desert ones
# uses, on SRER's two-bout record; SRER's own series take the late-summer survey
# from 2026-12-15 (annual_survey_rule(), checked below).
srer_pm <- annual_plant_metrics(srer$occ, ground = srer$ground)
srer_eff <- annual_plot_effort(srer_pm)
# D2: SRER is surveyed twice in some years; bout 2 has the most 1 m^2 plot-years,
# so every year uses bout 2 (before: the latest bout per plot, mixing seasons).
assert(identical(attr(srer_pm, "fixed_bout"), "2") && identical(attr(srer_pm, "n_bouts"), 2L) &&
       all(srer_pm$selected_bout == "2") && nrow(attr(srer_pm, "bout_dropped")) > 0L,
       "SRER does not use one fixed bout (2) for the whole record")
assert(identical(annual_bout_line("2", 2L),
                 "Bout 2 only: NEON surveys this site twice in some years, and every year here uses its bout 2 visit.") &&
       is.null(annual_bout_line("1", 1L)),
       "the fixed-bout line is wrong, or shown at a one-bout site")
# D1: the floor is max(5, half of 33) = 16.5 plots; 2024 has 16 bout-2 plots.
assert(identical(as.integer(srer_eff$year), 2016:2024) &&
       identical(srer_eff$n_plots, c(33L, 33L, 33L, 33L, 24L, 33L, 33L, 33L, 16L)) &&
       identical(srer_eff$thin, c(rep(FALSE, 8), TRUE)) &&
       near(attr(srer_eff, "floor"), 16.5) && near(attr(srer_eff, "median_plots"), 33),
       "SRER effort table or floor moved")
srer_rich <- balanced_plant_metric_series(srer$occ, "richness", srer$ground, srer_pm)
# SRER 2024 mean 1 m^2 richness: before 6.41 (17 bout-1 plots at 8.47 with 16
# bout-2 plots at 4.36), now 4.36 from the 16 bout-2 plots, hollow, not in the trend.
assert(length(attr(srer_rich, "panel_plotIDs")) == 24L &&
       identical(srer_rich$in_panel, c(rep(TRUE, 8), FALSE)) &&
       near(srer_rich$value[srer_rich$year == 2024], 4.364583333333333, tol = 1e-9) &&
       near(srer_rich$value[srer_rich$year == 2023], 5.183333333333334, tol = 1e-9) &&
       all(srer_rich$selected_bouts == "2"),
       "SRER annual richness is not the bout-2, floored, 24-plot panel series")
srer_it <- native_trend(srer$occ, srer$ground, srer_pm)
# SRER 2020 introduced cover: before it mixed 6 bout-1 plots (2.4%) with 24
# bout-2 plots (20.1%); now the 24 bout-2 plots only.
assert(near(srer_it$pct_introduced[srer_it$year == 2020], 20.1) &&
       identical(srer_it$n_plots[srer_it$year == 2020], 24L),
       "SRER 2020 introduced cover still mixes bouts")
srer_set <- site_effort_table(srer$occ, srer$ground, srer_pm)
assert(identical(srer_set$n_plots_all_grains, c(33L, 33L, 17L, 33L, 0L, 33L, 0L, 33L, 0L)) &&
       identical(srer_set$in_trend, c(rep(TRUE, 8), FALSE)) &&
       identical(attr(srer_set, "fixed_bout"), "2"),
       "SRER sampling-effort table is wrong")
# The Atlas feed (data/annual_signals.rds) for SRER: the app's own functions,
# value filled on a thin year, effort in 1 m^2 quadrat-visits, the bout named.
srer_sig <- plant_annual_signals("SRER", srer$occ, srer$ground)
assert(identical(names(srer_sig), c("site", "year", "signal", "value", "unit", "effort",
                                    "effort_unit", "thin", "note")) &&
       nrow(srer_sig) == 18L && all(is.finite(srer_sig$value)) &&
       identical(sort(unique(srer_sig$signal)), c("plant_intro_pct", "plant_richness_m2")) &&
       all(srer_sig$effort_unit == "1 m² quadrat-visits") &&
       identical(srer_sig$year[srer_sig$thin], c(2024L, 2024L)) &&
       all(grepl("bout 2 only", srer_sig$note, fixed = TRUE)),
       "the SRER annual signals break the Atlas feed contract")
s24 <- srer_sig[srer_sig$year == 2024 & srer_sig$signal == "plant_richness_m2", ]
assert(near(s24$value, 4.364583, tol = 1e-12) && identical(s24$effort, 92) &&
       identical(s24$note, "16 plots surveyed, below this site's floor of 16.5 plots; bout 2 only (NEON surveys this site twice in some years)."),
       "the SRER 2024 Atlas row is not thin with its reason")
s23 <- srer_sig[srer_sig$year == 2023 & srer_sig$signal == "plant_richness_m2", ]
assert(near(s23$value, round(mean(srer_pm$richness[srer_pm$year == 2023]), 6), tol = 1e-12) &&
       identical(s23$effort, as.numeric(sum(srer_pm$n_sampling_units[srer_pm$year == 2023]))) &&
       identical(s23$note, "33 plots; bout 2 only (NEON surveys this site twice in some years)."),
       "an Atlas value is not the mean over every plot surveyed in the fixed bout")
committed_sig <- readRDS("data/annual_signals.rds")
# The feed meets the suite contract "neon-annual-signals-v1" (ci/test.sh also
# rebuilds it and requires an identical() object).
sig_types <- c(site = "character", year = "integer", signal = "character", value = "numeric",
               unit = "character", effort = "numeric", effort_unit = "character",
               thin = "logical", note = "character")
assert(identical(class(committed_sig), "data.frame") &&
       identical(names(committed_sig), names(sig_types)) &&
       identical(unname(vapply(committed_sig, function(x) class(x)[1], "")), unname(sig_types)),
       "annual signals: not a plain data frame with the contract's columns, order and types")
assert(!anyNA(committed_sig[, c("site", "year", "signal", "unit", "effort_unit", "thin", "note")]) &&
       !anyDuplicated(committed_sig[, c("site", "year", "signal")]) &&
       all(is.finite(committed_sig$value)) && all(is.finite(committed_sig$effort)) &&
       all(committed_sig$effort >= 0) &&
       all(tapply(committed_sig$unit, committed_sig$signal, function(u) length(unique(u))) == 1L) &&
       identical(sort(unique(committed_sig$signal)), c("plant_intro_pct", "plant_richness_m2")) &&
       all(is.finite(committed_sig$value[committed_sig$thin])),
       "annual signals: an NA, a duplicate site-year-signal, a bad value or effort, or two units for one signal")
assert(setequal(names(attributes(committed_sig)),
                c("names", "row.names", "class", "contract", "product", "release", "data_through",
                  "thin_rule", "signals", "survey_month")) &&
       identical(attr(committed_sig, "contract"), "neon-annual-signals-v1") &&
       identical(attr(committed_sig, "product"), "DP1.10058.001") &&
       identical(attr(committed_sig, "release"), "RELEASE-2026") &&
       identical(attr(committed_sig, "data_through"), "2024") &&
       length(attr(committed_sig, "thin_rule")) == 1L && nzchar(attr(committed_sig, "thin_rule")) &&
       identical(names(attr(committed_sig, "signals")), c("plant_richness_m2", "plant_intro_pct")) &&
       is.integer(attr(committed_sig, "survey_month")) &&
       identical(names(attr(committed_sig, "survey_month")), sort(as.character(neon_sites$site))),
       "annual signals: the attributes are not the contract's set (and nothing else)")
assert(!any(vapply(c(list(committed_sig), attributes(committed_sig)),
                   function(x) inherits(x, c("Date", "POSIXt")), logical(1))) &&
       !any(grepl("built|_at$|time", names(attributes(committed_sig)))),
       "annual signals: a build date or time is in the file")
# the usual survey month comes from the producer's per-visit effort table; a
# bundle built before that table has no date at all, so the month is NA.  Both
# cases are built here, so the check holds whichever bundles are committed.
sm_bundle <- list(occ = srer$occ, effort = data.frame(
  year = c(2021L, 2022L, 2023L, 2023L, 2023L), bout = c("2", "2", "2", "1", "2"),
  plotID = c("SRER_001", "SRER_001", "SRER_001", "SRER_001", "SRER_002"), scale = 1L,
  n_subplots = 6L, n_subplots_impractical = c(0L, 0L, 0L, 0L, 6L),
  sampling_impractical = "", end_month = c("2021-09", "2022-09", "2023-08", "2023-04", "2023-08"),
  stringsAsFactors = FALSE))
assert(identical(plant_survey_month(sm_bundle), 9L) &&
       identical(plant_survey_month(list(occ = srer$occ)), NA_integer_),
       "plant_survey_month() is not the usual end month of the fixed bout's sampled visits")

# ---- 2026-12-15: the late-summer survey at monsoon-desert sites ---------------
# annual_survey_rule() is the one selection step every yearly surface reads.  A
# twice-visited plot-year keeps one visit (the season's usual bout), never both
# merged; a bout-1 visit made in August is late summer, because bout number is
# not season; a plot-year with no late-summer visit is left out.  Every check in
# this block fails on master fd8d747.
ls_occ <- do.call(rbind, c(
  lapply(sprintf("JORN_%03d", 1:6), function(p) rbind(
    occ_row(p, "31_1", 2020, 2, "A", "Alpha species"),
    occ_row(p, "31_1", 2021, 2, "A", "Alpha species"))),
  list(
    # JORN_001 2021: a second late-summer visit, bout 1 in August, richer
    occ_row("JORN_001", "31_1", 2021, 1, "B", "Beta species"),
    occ_row("JORN_001", "31_1", 2021, 1, "C", "Gamma species"),
    occ_row("JORN_001", "31_1", 2021, 1, "D", "Delta species"),
    occ_row("JORN_001", "40_1", 2021, 1, "B", "Beta species"),
    # JORN_007 2020: bout 1 only, made in August: late summer by its month
    occ_row("JORN_007", "31_1", 2020, 1, "E", "Epsilon species"),
    # JORN_008 2021: bout 1 only, made in April: spring, left out
    occ_row("JORN_008", "31_1", 2021, 1, "F", "Phi species"))))
ls_eff <- unique(data.frame(year = as.integer(ls_occ$year), bout = as.character(ls_occ$bout),
                            plotID = ls_occ$plotID, scale = 1L, stringsAsFactors = FALSE))
ls_eff$end_month <- ifelse(ls_eff$bout == "2", sprintf("%d-09", ls_eff$year),
                           ifelse(ls_eff$plotID == "JORN_008", "2021-04", sprintf("%d-08", ls_eff$year)))
ls_eff$n_subplots <- 6L; ls_eff$n_subplots_impractical <- 0L; ls_eff$sampling_impractical <- ""
ls_rule <- annual_survey_rule(ls_occ, ls_eff, "monsoon_desert")
ls_pm <- annual_plant_metrics(ls_occ, rule = ls_rule)
p1 <- ls_pm[ls_pm$plotID == "JORN_001" & ls_pm$year == 2021, ]
# merged, JORN_001 2021 would read 2.5 species over 2 quadrats; its bout 1 visit alone, 2
assert(identical(ls_rule$kind, "late_summer") && identical(ls_rule$bout, "2") && nrow(p1) == 1L &&
       near(p1$richness, 1) && identical(p1$n_sampling_units, 1L) && identical(p1$selected_bout, "2"),
       "a twice-visited plot-year merged its two late-summer visits or kept the wrong one")
assert(identical(sort(unique(ls_pm$plotID[ls_pm$year == 2020])), sprintf("JORN_%03d", 1:7)) &&
       !("JORN_008" %in% ls_pm$plotID) && identical(attr(ls_pm, "bout_dropped")$plotID, "JORN_008") &&
       identical(plant_survey_month(list(occ = ls_occ, effort = ls_eff), rule = ls_rule), 9L),
       "the season comes from the survey month: an August bout-1 visit is late summer, an April visit is left out")
dup_visits <- rbind(ls_rule$visits, transform(ls_rule$visits[ls_rule$visits$plotID == "JORN_001" &
                                                               ls_rule$visits$year == 2021, ], bout = "1"))
dup_err <- tryCatch({ snapshot_by_plot_year(ls_occ, visits = dup_visits); "" }, error = function(e) conditionMessage(e))
assert(grepl("names two visits for one plot-year", dup_err, fixed = TRUE),
       "snapshot_by_plot_year() accepted two visits for one plot-year")
fb_rule <- annual_survey_rule(ls_occ, NULL, "monsoon_desert")
fb_pm <- annual_plant_metrics(ls_occ, rule = fb_rule)
other_rule <- annual_survey_rule(ls_occ, ls_eff, "grassland_savanna")
assert(identical(fb_rule$kind, "fixed_bout") && isTRUE(fb_rule$fallback) && identical(fb_rule$bout, "2") &&
       identical(annual_rule_note(fb_pm),
                 "This bundle has no survey months, so this series uses bout 2 in every year, not the late-summer survey.") &&
       all(grepl("bout 2 only (this bundle has no survey months)",
                 plant_annual_signals("JORN", ls_occ, pm = fb_pm)$note, fixed = TRUE)) &&
       identical(other_rule$kind, "fixed_bout") && !isTRUE(other_rule$fallback) &&
       identical(annual_rule_note(annual_plant_metrics(ls_occ, rule = other_rule)), ""),
       "without survey months a monsoon-desert series keeps the fixed bout and says so; elsewhere the fixed bout stays")

# The real sites, with the climate layer's own settings (never a list of codes).
source("R/climate.R")
clim_settings <- annual_site_settings(climate_load("data/climate.rds", priors = NULL))
assert(identical(sort(names(clim_settings)[clim_settings %in% ANNUAL_LATE_SUMMER_SETTINGS]), c("JORN", "SRER")) &&
       !any(clim_settings[c("OAES", "GRSM", "CPER", "STER", "WOOD")] %in% ANNUAL_LATE_SUMMER_SETTINGS),
       "the layer's monsoon-desert sites are no longer JORN and SRER alone: review which series take the late-summer survey")
# SRER: 2024 gains SRER_013 and SRER_014 (bout 1, October) and is 18 plots, no
# longer thin; SRER_005 (July) and SRER_043 (August), visited twice, keep bout 2.
srer_late <- annual_metrics_for(srer, clim_settings[["SRER"]])
srer_late_eff <- annual_plot_effort(srer_late)
s24p <- srer_late[srer_late$year == 2024, ]
assert(identical(annual_rule(srer_late)$kind, "late_summer") &&
       identical(srer_late_eff$n_plots, c(33L, 33L, 33L, 33L, 24L, 33L, 33L, 33L, 18L)) && !any(srer_late_eff$thin) &&
       near(mean(s24p$richness), 5.194444444444445, tol = 1e-9) &&
       identical(sort(s24p$plotID[s24p$selected_bout == "1"]), c("SRER_013", "SRER_014")) &&
       identical(s24p$selected_bout[s24p$plotID %in% c("SRER_005", "SRER_043")], c("2", "2")) &&
       identical(site_effort_table(srer$occ, srer$ground, srer_late)$in_trend, rep(TRUE, 9L)),
       "SRER under the late-summer rule: 2024 is 18 plots, one visit each, in the trend")
assert(identical(annual_rule_note(srer_late), paste(
         "At monsoon-desert sites this series uses the late-summer survey, after the main rain season.",
         "The rule was set on 2026-12-15, after both seasons had been viewed.")) &&
       identical(annual_rule_clause(srer_late), "late-summer survey only") && is.na(attr(srer_late, "fixed_bout")),
       "the late-summer series does not say which survey it uses")
# JORN: the August 2014 and 2015 visits are bout 1 and stay; 8 usable years,
# 2014 (1 plot) and 2024 (10 plots) below the floor of 16.5; survey month 9.
jorn <- readRDS("data/sites/JORN.rds")
jorn_late <- annual_metrics_for(jorn, clim_settings[["JORN"]])
jorn_late_eff <- annual_plot_effort(jorn_late)
assert(identical(as.integer(jorn_late_eff$year), c(2014:2019, 2021:2024)) &&
       identical(as.integer(jorn_late_eff$year[jorn_late_eff$thin]), c(2014L, 2024L)) &&
       identical(jorn_late_eff$n_plots[jorn_late_eff$thin], c(1L, 10L)) && sum(!jorn_late_eff$thin) == 8L &&
       near(attr(jorn_late_eff, "floor"), 16.5) &&
       identical(unique(jorn_late$selected_bout[jorn_late$year %in% 2014:2015]), "1") &&
       identical(plant_survey_month(jorn, rule = annual_rule(jorn_late)), 9L),
       "JORN under the late-summer rule: 8 usable years, 2014 and 2024 thin, the August bout-1 visits kept, survey month 9")
# The committed feed is the late-summer series at JORN and SRER and the fixed
# bout everywhere else.
srer_sig_late <- plant_annual_signals("SRER", srer$occ, srer$ground, pm = srer_late)
jorn_sig_late <- plant_annual_signals("JORN", jorn$occ, jorn$ground, pm = jorn_late)
s24l <- srer_sig_late[srer_sig_late$year == 2024 & srer_sig_late$signal == "plant_richness_m2", ]
assert(isTRUE(all.equal(committed_sig[committed_sig$site == "SRER", ], srer_sig_late,
                        check.attributes = FALSE, tolerance = 1e-9)) &&
       isTRUE(all.equal(committed_sig[committed_sig$site == "JORN", ], jorn_sig_late,
                        check.attributes = FALSE, tolerance = 1e-9)) &&
       near(s24l$value, 5.194444, tol = 1e-12) && identical(s24l$effort, 104) && !s24l$thin &&
       identical(s24l$note, "18 plots; late-summer survey only (July to December).") &&
       all(grepl("; late-summer survey only (July to December).", c(srer_sig_late$note, jorn_sig_late$note), fixed = TRUE)) &&
       !any(grepl("late-summer", committed_sig$note[!committed_sig$site %in% c("JORN", "SRER")], fixed = TRUE)) &&
       identical(unname(attr(committed_sig, "survey_month")[c("JORN", "SRER", "OAES")]), c(9L, 8L, 7L)),
       "data/annual_signals.rds is not the late-summer feed at JORN and SRER and the fixed bout elsewhere")

# SJER introduced cover: one start-up year (2015, 3 plots) used to shrink the
# panel to 1 plot (2023 87.9%, 2024 88.6%); now 2015, 2020 and 2021 sit below the
# floor and the panel is 23 plots (2023 72.5%, 2024 84.2%).
sjer <- readRDS("data/sites/SJER.rds")
sjer_it <- native_trend(sjer$occ, sjer$ground)
assert(length(attr(sjer_it, "panel_plotIDs")) == 23L &&
       identical(as.integer(sjer_it$year[!sjer_it$in_panel]), c(2015L, 2020L, 2021L)) &&
       near(sjer_it$pct_introduced[sjer_it$year == 2023], 72.5) &&
       near(sjer_it$pct_introduced[sjer_it$year == 2024], 84.2),
       "SJER introduced-cover trend is not the floored 23-plot panel")
# GRSM: bout 1 has the most plot-years, so 2016-2019 rest on 6 bout-1 plots and
# are hollow (their 33-plot bout-2 surveys are not mixed in).
grsm <- readRDS("data/sites/GRSM.rds")
grsm_eff <- annual_plot_effort(annual_plant_metrics(grsm$occ, ground = grsm$ground))
assert(identical(attr(grsm_eff, "fixed_bout"), "1") &&
       identical(as.integer(grsm_eff$year[grsm_eff$thin]), 2016:2019) && all(grsm_eff$n_plots[grsm_eff$thin] == 6L),
       "GRSM fixed bout or thin years moved")
# OAES: bout 2 is fixed; 2015 had only a bout-1 survey and drops out with a note.
oaes <- readRDS("data/sites/OAES.rds")
oaes_set <- site_effort_table(oaes$occ, oaes$ground)
assert(identical(attr(oaes_set, "fixed_bout"), "2") &&
       identical(oaes_set$note[oaes_set$year == 2015], "2015: no bout 2 survey; not in the trend panel.") &&
       identical(oaes_set$n_plots[oaes_set$year == 2015], 0L) &&
       identical(as.integer(oaes_set$year[!oaes_set$in_trend]), c(2015L, 2023L)),
       "OAES years without the fixed bout or below the floor are not marked")

# D3: the site-card headline is mean species per 400 m^2 plot of the grain
# event.  STEI: before "230 species" (10 plots, 2023), now 72.1 per plot.
stei <- readRDS("data/sites/STEI.rds")
stei_row <- site_index_row("STEI", stei)
stei_card <- site_card_row("STEI", stei)
committed_index <- readRDS("data/site_index.rds")
committed_card <- readRDS("data/site_card_index.rds")
assert(identical(stei_row$richness, 230L) && identical(stei_row$n_plots, 10L) &&
       near(stei_card$mean_plot_richness, 72.1) && identical(stei_card$grain_year, 2023L) &&
       isTRUE(all.equal(committed_index[committed_index$site == "STEI", names(stei_row)], stei_row,
                        check.attributes = FALSE)) &&
       isTRUE(all.equal(committed_card[committed_card$site == "STEI", names(stei_card)], stei_card,
                        check.attributes = FALSE)) &&
       !any(c("mean_plot_richness", "grain_year") %in% names(committed_index)),
       "STEI site-index or site-card row (mean species per plot, grain year) moved")

# D4: completeness at a common effort of 10 plots.  STEI has exactly 10 plots, so
# the one 10-plot subset equals the full share; SRER (33 plots) drops from 52%
# to 42.9% because 10 plots find fewer reference species than 33.
plant_authority <- readRDS("data/authority/plants_lookup.rds")
stei_exp <- load_expected("STEI", "data/expected")
srer_exp <- load_expected("SRER", "data/expected")
stei_full <- expected_vs_observed(stei$occ, stei_exp, plant_authority, ground = stei$ground)
stei_r10 <- completeness_r10(stei$occ, stei_exp, plant_authority, ground = stei$ground, site = "STEI")
assert(identical(stei_r10$n_subsets, 1L) && near(stei_r10$pct, round(stei_full$overlap_pct, 1)) &&
       near(stei_r10$pct, 63.8) && identical(stei_r10$n_plots, 10L),
       "completeness_r10() does not equal the full share when the event has exactly 10 plots")
set.seed(20261204); seed_before <- .Random.seed
srer_r10 <- completeness_r10(srer$occ, srer_exp, plant_authority, ground = srer$ground, site = "SRER")
assert(identical(seed_before, .Random.seed), "completeness_r10() changed the caller's random stream")
srer_r10b <- completeness_r10(srer$occ, srer_exp, plant_authority, ground = srer$ground, site = "SRER")
assert(near(srer_r10$pct, 42.9) && identical(srer_r10$n_subsets, 200L) && identical(srer_r10$n_plots, 33L) &&
       identical(srer_r10, srer_r10b),
       "completeness_r10() is not the deterministic 200-subset mean at SRER")
assert(is.na(completeness_r10(srer$occ[srer$occ$plotID %in% sprintf("SRER_%03d", 1:9), ], srer_exp,
                              plant_authority, site = "SRER")$pct),
       "completeness_r10() reported a share with fewer than 10 plots")

# D7: the dated sampling notes (R/sampling_notes.R).  The measured counts are
# recomputed from every bundle by scripts/verify_bundle.R.
assert(identical(names(SAMPLING_NOTES), c("site", "start", "end", "kind", "label", "text",
                                          "source_label", "source_url")) &&
       all(SAMPLING_NOTES$kind %in% c("design", "gap", "site", "method")) &&
       all(SAMPLING_NOTES$site %in% c("all", as.character(neon_sites$site))) &&
       all(nchar(SAMPLING_NOTES$label) <= 40L) &&
       all(lengths(strsplit(SAMPLING_NOTES$text, "[[:space:]]+")) <= 30L) &&
       all(is.na(SAMPLING_NOTES$end) | SAMPLING_NOTES$end >= SAMPLING_NOTES$start) &&
       !any(grepl("—|–", c(SAMPLING_NOTES$label, SAMPLING_NOTES$text, SAMPLING_NOTES$source_label))) &&
       all(nzchar(SAMPLING_NOTES$source_label)) &&
       !anyDuplicated(SAMPLING_NOTES[, c("site", "start", "kind")]),
       "a SAMPLING_NOTES row breaks the table contract (label <= 40 characters, text <= 30 words, no dashes)")
assert(all(is.na(SAMPLING_NOTES$source_url) ==
             (SAMPLING_NOTES$source_label == "Measured in the bundle; no NEON change-log entry")),
       "a sampling note without a NEON source is not marked as measured")
# Every measured thin year (SAMPLING_THIN_YEARS, recomputed from the bundles by
# scripts/verify_bundle.R) has a note of its site that states its count, and
# every measured note covers only listed years.
for (j in seq_len(nrow(SAMPLING_THIN_YEARS))) {
  r <- SAMPLING_THIN_YEARS[j, ]
  hits <- sampling_notes_in_year(r$site, r$year)
  hits <- hits[hits$site == r$site, , drop = FALSE]
  txt <- gsub("COVID-19", "COVID", paste(hits$text, collapse = " "), fixed = TRUE)
  nums <- as.integer(regmatches(txt, gregexpr("\\b[0-9]+\\b", txt))[[1]])
  nums <- nums[nums < 1900L]
  ok <- nrow(hits) > 0L && (if (r$n_plots == 0L) grepl("^No plant survey", txt) else
    r$n_plots %in% nums || (length(nums) >= 2L && r$n_plots >= min(nums) && r$n_plots <= max(nums)))
  assert(ok, sprintf("thin year %s %d (%d plots) has no dated note stating its count", r$site, r$year, r$n_plots))
}
measured_rows <- SAMPLING_NOTES[SAMPLING_NOTES$source_label %in% c(
  "NEON change log 17950", "NEON change log 68518",
  "Measured in the bundle; no NEON change-log entry"), , drop = FALSE]
for (j in seq_len(nrow(measured_rows))) {
  r <- measured_rows[j, ]
  yrs <- seq(as.integer(format(r$start, "%Y")), as.integer(format(r$end, "%Y")))
  assert(all(paste(r$site, yrs) %in% paste(SAMPLING_THIN_YEARS$site, SAMPLING_THIN_YEARS$year)),
         sprintf("the %s note '%s' covers a year that is not a measured thin year", r$site, r$label))
}
srer_notes <- sampling_notes_for("SRER")
assert(all(srer_notes$site == "all") && !is.unsorted(srer_notes$start) &&
       identical(sampling_notes_for("YELL")$label[sampling_notes_for("YELL")$site == "YELL"],
                 c("2020: COVID, 10 plots", "2022: flood, no survey")),
       "sampling_notes_for() did not pick the network-wide plus the site's own rows")
assert(identical(sampling_note_when(as.Date(c("2019-01-01", "2020-01-01", "2022-01-01", "2025-12-31")),
                                    as.Date(c(NA, "2020-12-31", "2024-12-31", NA))),
                 c("2019 on", "2020", "2022 to 2024", "December 2025 on")),
       "sampling_note_when() reads a date wrongly")
assert(identical(names(sampling_notes_csv("SERC")), names(SAMPLING_NOTES)) &&
       !anyNA(sampling_notes_csv("SERC")) && "SERC" %in% sampling_notes_csv("SERC")$site,
       "sampling_notes.csv is not the table with blanks for an open end or a missing link")
# On a chart: the open 2019 design row is the only dashed line inside 2016-2024
# at SRER; at YELL the 2020 and 2022 gaps are bands, and labels three years
# apart share a row while neighbours stack.
mk_srer <- sampling_marks("SRER", 2016:2024)
assert(length(mk_srer$shapes) == 1L && identical(mk_srer$shapes[[1]]$type, "line") &&
       near(mk_srer$shapes[[1]]$x0, 2018.5) && identical(mk_srer$annotations[[1]]$text, "6 quadrats per plot from 2019"),
       "SRER design line is not the 2019 change alone")
mk_yell <- sampling_marks("YELL", 2016:2024)
assert(identical(vapply(mk_yell$shapes, `[[`, "", "type"), c("line", "rect", "rect")) &&
       near(vapply(mk_yell$shapes, `[[`, 0, "x0"), c(2018.5, 2019.5, 2021.5)) &&
       near(vapply(mk_yell$shapes, `[[`, 0, "x1"), c(2018.5, 2020.5, 2022.5)) &&
       identical(vapply(mk_yell$annotations, function(a) a$yshift, numeric(1)), c(0, 13, 0)) &&
       all(nzchar(vapply(mk_yell$annotations, `[[`, "", "hovertext"))),
       "YELL gap bands or label rows are wrong")
# On a phone (25 px a year) the labels are wider than three years: each takes a
# row of its own, the last one turns to end at its line, and the axis keeps the
# plotted years (the caller fixes it to xrange).
mk_phone <- sampling_marks("YELL", 2016:2024, px_per_year = 25)
assert(identical(vapply(mk_phone$annotations, function(a) a$yshift, numeric(1)), c(0, 13, 26)) &&
       identical(vapply(mk_phone$annotations, `[[`, "", "xanchor"), c("left", "left", "right")) &&
       identical(mk_phone$n_rows, 3L) && near(mk_phone$xrange, c(2015.5, 2024.5)),
       "narrow-chart labels overprint, or the x range follows the labels")
assert(length(sampling_marks("SRER", 2020:2024)$shapes) == 0L &&
       length(sampling_marks("SRER", 2019:2024)$shapes) == 0L &&
       length(sampling_marks("SRER", integer())$shapes) == 0L,
       "a design line was drawn outside the plotted years")

# D8: the producer's per-visit effort table keeps samplingImpractical by exact
# token ("OK" = sampled) and the visit's end month; a skipped subplot counts.
eff_d1 <- data.frame(
  siteID = "SRER", plotID = c("SRER_001", "SRER_001", "SRER_001", "SRER_002", "SRER_003", "JORN_001"),
  subplotID = c("31_1_1", "31_1_2", "32_1_1", "31_1_1", "31_1_1", "31_1_1"),
  boutNumber = c("2", "2", "2", "2", "1", "2"),
  endDate = c("2023-08-29", "2023-09-02", "2023-09-02", "2023-08-30", "2026-11-01", "2023-08-30"),
  # "location flooded" is the example NEON gives in change log 16208
  samplingImpractical = c(NA, "OK", "location flooded", NA, NA, NA),
  release = "RELEASE-2026", stringsAsFactors = FALSE)
eff_d2 <- data.frame(
  siteID = "SRER", plotID = "SRER_001", subplotID = c("31_10_1", "31_100"), boutNumber = "2",
  endDate = "2023-09-02", samplingImpractical = NA, release = "RELEASE-2026", stringsAsFactors = FALSE)
eff_tab <- plant_effort_table(eff_d1, eff_d2, "SRER", "2013-01-01", "2026-09-30", "RELEASE-2026")
assert(identical(names(eff_tab), c("year", "bout", "plotID", "scale", "n_subplots",
                                   "n_subplots_impractical", "sampling_impractical", "end_month")) &&
       identical(eff_tab$plotID, c("SRER_001", "SRER_001", "SRER_001", "SRER_002")) &&
       identical(eff_tab$scale, c(1L, 10L, 100L, 1L)) &&
       identical(eff_tab$n_subplots[1], 3L) && identical(eff_tab$n_subplots_impractical[1], 1L) &&
       identical(eff_tab$sampling_impractical[1], "location flooded") &&
       identical(eff_tab$end_month[1], "2023-09") &&
       identical(attr(eff_tab, "excluded_rows"), 2L),
       "plant_effort_table() is not the per-visit effort table (or kept a row outside the site or window)")

cat("science-contract fixtures: PASS\n")
