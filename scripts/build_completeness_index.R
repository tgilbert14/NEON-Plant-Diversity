# ===========================================================================
# build_completeness_index.R — precompute each site's Expected-vs-Observed
# completeness (% of the NRCS reference flora NEON detected) into a tiny index
# the splash picker can colour by, WITHOUT reading 46 bundles at app boot.
# Writes data/expected/completeness_index.rds = data.frame(site, pct_detected,
# n_ref, n_overlap, dom_obs, dom_total, status, n_plots, pct_detected_r10):
# n_plots is the grain-event plot count behind pct_detected, and
# pct_detected_r10 the mean share found in 10 of those plots over 200 random
# 10-plot subsets (completeness_r10(); NA under 10 plots), which the picker map
# is coloured by because the full share grows with plots. Observed species come from the
# grain event F (plant-snapshot-v2). status is "ok", or "cropland: no native
# reference applies" with pct_detected NA where the modal plot NLCD class is
# cultivatedCrops (reference_applicability()). Re-runnable; run after the
# expected lists / authority are (re)built. Build-only.
# ===========================================================================
suppressWarnings(suppressMessages({ library(dplyr) }))

resolve_repo_root <- function() {
  override <- trimws(Sys.getenv("PDE_REPO_ROOT", ""))
  script_arg <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
  starts <- character()
  if (nzchar(override)) starts <- c(starts, override)
  if (length(script_arg)) {
    script_file <- sub("^--file=", "", script_arg[[1L]])
    starts <- c(starts, dirname(normalizePath(script_file, winslash = "/", mustWork = TRUE)))
  }
  starts <- c(starts, getwd())
  for (start in unique(starts)) {
    current <- normalizePath(start, winslash = "/", mustWork = TRUE)
    repeat {
      if (file.exists(file.path(current, "R", "plant_helpers.R")) &&
          file.exists(file.path(current, "scripts", "build_completeness_index.R"))) {
        return(current)
      }
      parent <- dirname(current)
      if (identical(parent, current)) break
      current <- parent
    }
  }
  stop(
    "Could not locate the NEON-Plant-Diversity repository. Set PDE_REPO_ROOT explicitly.",
    call. = FALSE
  )
}

REPO_ROOT <- resolve_repo_root()
source(file.path(REPO_ROOT, "R", "plant_helpers.R"))
source(file.path(REPO_ROOT, "R", "expected_qc.R"))
env_path <- function(name, fallback) {
  value <- trimws(Sys.getenv(name, ""))
  if (nzchar(value)) normalizePath(value, winslash = "/", mustWork = TRUE) else fallback
}
BUILD_SITE_DIR <- env_path("PDE_SITE_DIR", file.path(REPO_ROOT, "data", "sites"))
BUILD_EXPECTED_DIR <- env_path("PDE_EXPECTED_DIR", file.path(REPO_ROOT, "data", "expected"))
BUILD_AUTHORITY_RDS <- env_path(
  "PDE_AUTHORITY_RDS", file.path(REPO_ROOT, "data", "authority", "plants_lookup.rds"))
BUILD_COMPLETENESS_OUT <- trimws(Sys.getenv("PDE_COMPLETENESS_OUT", ""))
if (!nzchar(BUILD_COMPLETENESS_OUT))
  BUILD_COMPLETENESS_OUT <- file.path(BUILD_EXPECTED_DIR, "completeness_index.rds")
BUILD_COMPLETENESS_OUT <- normalizePath(
  BUILD_COMPLETENESS_OUT, winslash = "/", mustWork = FALSE)
auth <- load_plant_authority(BUILD_AUTHORITY_RDS)

sites <- sort(sub("\\.rds$", "", list.files(BUILD_SITE_DIR, pattern = "\\.rds$")))
rows <- list()
for (s in sites) {
  e <- load_expected(s, BUILD_EXPECTED_DIR); if (is.null(e)) next # no reference list -> NA (omit)
  b <- tryCatch(readRDS(file.path(BUILD_SITE_DIR, paste0(s, ".rds"))), error = function(err) NULL)
  if (is.null(b) || is.null(b$occ)) next
  ev <- tryCatch(expected_vs_observed(b$occ, e, auth, ground = b$ground), error = function(err) NULL)
  if (is.null(ev)) next
  # n_plots: the grain-event plots behind pct_detected; pct_detected_r10: the
  # mean share found in 10 of them (completeness_r10()), the map colour.
  r10 <- completeness_r10(b$occ, e, auth, ground = b$ground, site = s)
  rows[[s]] <- data.frame(site = s, pct_detected = ev$overlap_pct,
    n_ref = ev$n_ref, n_overlap = ev$n_overlap,
    dom_obs = ev$dom_obs, dom_total = ev$dom_total,
    status = ev$applicability$status,
    n_plots = as.integer(r10$n_plots), pct_detected_r10 = r10$pct,
    stringsAsFactors = FALSE)
  cat(sprintf("%-5s %s (%d/%d) %s; 10 plots: %s of %d plots\n", s,
              if (is.finite(ev$overlap_pct)) sprintf("%.0f%%", ev$overlap_pct) else "NA",
              ev$n_overlap, ev$n_ref, ev$applicability$status,
              if (is.finite(r10$pct)) sprintf("%.1f%%", r10$pct) else "NA", r10$n_plots))
}
idx <- if (length(rows)) do.call(rbind, rows) else
  data.frame(site = character(), pct_detected = numeric(), status = character(),
             n_plots = integer(), pct_detected_r10 = numeric())
dir.create(dirname(BUILD_COMPLETENESS_OUT), recursive = TRUE, showWarnings = FALSE)
saveRDS(idx, BUILD_COMPLETENESS_OUT, compress = "xz")
cat("\ncompleteness_index.rds:", nrow(idx), "sites with a reference list\n")
