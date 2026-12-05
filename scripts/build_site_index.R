#!/usr/bin/env Rscript

# Rebuild data/site_index.rds from the committed site bundles with the shared
# site_index_row(), keeping the embedded source receipt exactly.  The producer
# (scripts/bundle_plant_data.R) writes the same rows at every refresh; this
# script re-derives them without a NEON download when only a derived column
# changes (2026-12: mean_plot_richness and grain_year for the site cards).
# It refuses to move a registered column (site, richness, n_plots,
# pct_introduced, dominant_family, lat, lng): those change only at a refresh.
# PDE_OUTPUT_ROOT permits an isolated rebuild; the default is the repo.

suppressWarnings(suppressMessages(library(dplyr)))
source("R/site_metadata.R")
source("R/plant_release.R")
source("R/source_receipt.R")
source("R/plant_helpers.R")

root <- Sys.getenv("PDE_OUTPUT_ROOT", ".")
site_dir <- file.path(root, "data", "sites")
index_path <- file.path(root, "data", "site_index.rds")
expected_sites <- sort(as.character(neon_sites$site))
sites <- sort(sub("[.]rds$", "", list.files(site_dir, pattern = "[.]rds$")))
if (!identical(sites, expected_sites))
  stop("SITE INDEX GATE FAILED: data/sites is not the complete 46-site family", call. = FALSE)

old <- readRDS(index_path)
bundles <- stats::setNames(
  lapply(sites, function(site) readRDS(file.path(site_dir, paste0(site, ".rds")))), sites)
# the committed receipt must still bind the bundles before it is carried over
invisible(resolve_plant_source_set(site_dir, old, expected_sites,
                                   lapply(bundles, `[[`, "meta"), require_bundle_metas = TRUE))

index <- dplyr::bind_rows(lapply(sites, function(site) site_index_row(site, bundles[[site]])))
index <- index[match(expected_sites, index$site), , drop = FALSE]
rownames(index) <- NULL

registered <- c("site", "richness", "n_plots", "pct_introduced", "dominant_family", "lat", "lng")
before <- as.data.frame(old)[match(expected_sites, old$site), registered, drop = FALSE]
rownames(before) <- NULL
same <- all.equal(before, index[, registered, drop = FALSE], tolerance = 1e-10,
                  check.attributes = FALSE)
if (!isTRUE(same)) {
  print(same)
  stop("A registered site_index column moved; that change belongs to a refresh, not to this rebuild",
       call. = FALSE)
}

skip <- c("names", "row.names", "class")
for (field in setdiff(names(attributes(old)), skip)) attr(index, field) <- attr(old, field)
saveRDS(index, index_path, compress = "xz")
cat(sprintf("SITE INDEX REBUILT: %d sites, columns %s; receipt %s carried over.\n",
            nrow(index), paste(names(index), collapse = ","),
            attr(index, "source_receipt_id", exact = TRUE) %||% "n/a"))
