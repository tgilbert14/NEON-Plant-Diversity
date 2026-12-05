# ===========================================================================
# plant_effort_table.R: the per-visit effort table the producer writes into
# every site bundle as `effort` (sampling-effort fix D8, 2026-12).
#
# One row per (year, bout, plotID, scale) that NEON's raw tables list, built
# from EVERY raw row that names a plot, a subplot and a date: plant records,
# ground-cover records and the rows NEON writes for a subplot it could not
# sample.  Since 2020 NEON writes one row per scheduled subplot and fills
# samplingImpractical when a subplot was not sampled (change log 16208), so this
# table separates a plot surveyed with no plant from one never scheduled, which
# the occurrence table cannot.  It also keeps the visit's end month, so the bout
# number at a two-bout site (SRER, JORN, OAES) can be tied to a season.
#
# Columns: year, bout, plotID, scale (1, 10, 100), n_subplots (distinct
# subplots with any row), n_subplots_impractical (subplots whose rows carry a
# samplingImpractical value other than "OK"), sampling_impractical (the distinct
# values other than "OK", "|"-joined, "" when none), end_month ("YYYY-MM" of the
# visit's latest endDate).
#
# The app does not read it yet and works without it.  Rows that fail the raw
# boundary checks are left out and counted in attr "excluded_rows"; the
# producer reports them as a warning instead of failing the refresh, because no
# current figure depends on this table.  Base R plus dplyr; sourced by
# scripts/bundle_plant_data.R and scripts/test_science_contracts.R.
# ===========================================================================

plant_effort_scale <- function(subplot, table) {
  s <- as.character(subplot)
  if (identical(table, "1m2")) return(ifelse(is.na(s), NA_integer_, 1L))
  ifelse(grepl("_100$", s), 100L, ifelse(grepl("_10_", s), 10L, NA_integer_))
}

plant_effort_table <- function(d1, d2, site, source_start, source_cutoff, release = NA_character_) {
  empty <- data.frame(year = integer(), bout = character(), plotID = character(),
                      scale = integer(), n_subplots = integer(),
                      n_subplots_impractical = integer(),
                      sampling_impractical = character(), end_month = character(),
                      stringsAsFactors = FALSE)
  pick <- function(d, table) {
    if (!is.data.frame(d) || !nrow(d)) return(NULL)
    col <- function(name) if (name %in% names(d)) as.character(d[[name]]) else rep(NA_character_, nrow(d))
    plot <- trimws(col("plotID")); sub <- trimws(col("subplotID")); end <- trimws(col("endDate"))
    keep <- !is.na(plot) & nzchar(plot) & !is.na(sub) & nzchar(sub) & !is.na(end) & nzchar(end)
    if ("release" %in% names(d) && !is.na(release) && nzchar(release))
      keep <- keep & !is.na(d$release) & as.character(d$release) == release
    # the raw boundary of plant_source_row_problems(), row by row: this site's
    # plots (and siteID when present), an ISO endDate inside the query window
    date_ok <- grepl(paste0("^[0-9]{4}-[0-9]{2}-[0-9]{2}",
                            "([ T]([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]",
                            "([.][0-9]+)?(Z|[+-]([01][0-9]|2[0-3]):?[0-5][0-9])?)?$"), end)
    day <- suppressWarnings(as.Date(substr(end, 1L, 10L), format = "%Y-%m-%d"))
    site_ok <- if ("siteID" %in% names(d)) trimws(col("siteID")) %in% site else TRUE
    good <- startsWith(ifelse(is.na(plot), "", plot), paste0(site, "_")) & site_ok & date_ok &
      !is.na(day) & day >= as.Date(source_start) & day <= as.Date(source_cutoff)
    problems <- sum(keep & !good)
    keep <- keep & good
    out <- data.frame(
      year = as.integer(substr(end[keep], 1L, 4L)),
      bout = trimws(col("boutNumber"))[keep],
      plotID = plot[keep], subplotID = sub[keep],
      scale = plant_effort_scale(sub[keep], table),
      impractical = trimws(col("samplingImpractical"))[keep],
      end_month = substr(end[keep], 1L, 7L), stringsAsFactors = FALSE)
    out <- out[!is.na(out$scale) & !is.na(out$year), , drop = FALSE]
    attr(out, "excluded") <- problems
    out
  }
  a <- pick(d1, "1m2"); b <- pick(d2, "10m2Data100m2")
  excluded <- (attr(a, "excluded") %||% 0L) + (attr(b, "excluded") %||% 0L)
  rows <- rbind(a, b)
  if (is.null(rows) || !nrow(rows)) { attr(empty, "excluded_rows") <- excluded; return(empty) }
  rows$bout[is.na(rows$bout) | !nzchar(rows$bout)] <- NA_character_
  not_ok <- !is.na(rows$impractical) & nzchar(rows$impractical) &
    tolower(rows$impractical) != "ok"
  rows$not_ok <- not_ok
  key <- paste(rows$year, ifelse(is.na(rows$bout), "<NA>", rows$bout), rows$plotID, rows$scale, sep = "\r")
  groups <- split(seq_len(nrow(rows)), key)
  out <- do.call(rbind, lapply(groups, function(ix) {
    r <- rows[ix, , drop = FALSE]
    codes <- sort(unique(r$impractical[r$not_ok]), method = "radix")
    data.frame(year = r$year[1], bout = r$bout[1], plotID = r$plotID[1], scale = r$scale[1],
               n_subplots = length(unique(r$subplotID)),
               n_subplots_impractical = length(unique(r$subplotID[r$not_ok])),
               sampling_impractical = paste(codes, collapse = "|"),
               end_month = max(r$end_month), stringsAsFactors = FALSE)
  }))
  out <- out[order(out$year, out$bout, out$plotID, out$scale, method = "radix"), , drop = FALSE]
  rownames(out) <- NULL
  attr(out, "excluded_rows") <- excluded
  out
}
