#!/usr/bin/env Rscript

# Build data/site_card_index.rds from the site bundles with site_card_row():
# one row per site with mean species per 400 m^2 plot of the grain event and
# that event's year, the site-card headline.  It reads bundles only and never
# writes data/site_index.rds, which changes only at a refresh.
# PDE_OUTPUT_ROOT permits an isolated build (the refresh stage); the default is
# the repo.  The same bundles always give the same object.

suppressWarnings(suppressMessages(library(dplyr)))
source("R/site_metadata.R")
source("R/plant_release.R")
source("R/source_receipt.R")
source("R/plant_helpers.R")

root <- Sys.getenv("PDE_OUTPUT_ROOT", ".")
site_dir <- file.path(root, "data", "sites")
out_path <- file.path(root, "data", "site_card_index.rds")
expected_sites <- sort(as.character(neon_sites$site))
sites <- sort(sub("[.]rds$", "", list.files(site_dir, pattern = "[.]rds$")))
if (!identical(sites, expected_sites))
  stop("SITE CARD INDEX GATE FAILED: data/sites is not the complete 46-site family", call. = FALSE)

index <- dplyr::bind_rows(lapply(sites, function(site)
  site_card_row(site, readRDS(file.path(site_dir, paste0(site, ".rds"))))))
index <- as.data.frame(index[match(expected_sites, index$site), , drop = FALSE], stringsAsFactors = FALSE)
rownames(index) <- NULL
attr(index, "contract") <- "plant-site-card-v1"
saveRDS(index, out_path, compress = "xz", version = 3)
cat(sprintf("SITE CARD INDEX BUILT: %d sites, %d with a per-plot mean, grain years %d to %d.\n",
            nrow(index), sum(is.finite(index$mean_plot_richness)),
            min(index$grain_year, na.rm = TRUE), max(index$grain_year, na.rm = TRUE)))
