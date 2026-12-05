# ===========================================================================
# sampling_notes.R: how NEON sampled each site, one dated sentence per change.
#
# SAMPLING_NOTES is the one source of truth for the design lines and gap bands
# on every annual chart, the "How this site was sampled" view, the PDF report
# and sampling_notes.csv in every export.  Every row is documented in NEON's
# change log for DP1.10058.001 (committed as data/source/neon-change-log.json)
# or measured from the committed bundles, never written from memory.
# scripts/verify_bundle.R recomputes every measured count from the bundles (the
# 2020 to 2024 thin years in SAMPLING_THIN_YEARS, the BLAN/SERC/ORNL distributed
# plots, the YELL 2022 gap) and fails when a refresh moves one, so a person
# rewrites the row; scripts/test_science_contracts.R checks that every thin
# year has a note that states its count.
#
# Columns: site (a site code, or "all"), start, end (Date; end NA for a change
# that persists), kind (design | gap | site | method), label (at most 40
# characters, drawn on charts), text (one sentence, at most 30 words),
# source_label, source_url.
#
# On a chart: a `design` row with no end is a thin dashed line (the new
# normal); a `gap` row is a light band; `site` and `method` rows appear in the
# view, the hover and the exports only.
# ===========================================================================

NEON_PLANT_PRODUCT_URL <- "https://data.neonscience.org/data-products/DP1.10058.001"

# Site-years 2020 to 2024 below the site's effort floor, measured from the
# committed bundles: fewer plots than max(5, half the site's median) in the
# fixed bout (annual_plot_effort()) and in every bout together, or (n_plots 0)
# no plant record at all in 2020 inside the site's record.  Every row here has
# a note below that states the count.
SAMPLING_THIN_YEARS <- data.frame(
  site = c("BARR", "CLBJ", "JORN", "MOAB", "OAES", "ONAQ", "SOAP", "TEAK",
           "DSNY", "HEAL", "JERC", "LENO", "OSBS", "SERC", "SJER", "TOOL", "TREE", "UNDE", "YELL",
           "ABBY", "ABBY", "CLBJ", "DCFS", "DCFS", "DCFS", "DSNY", "KONZ", "MOAB", "NOGP", "NOGP",
           "OAES", "ONAQ", "SJER", "STEI", "STEI", "STEI", "TOOL", "TREE", "TREE", "TREE",
           "UKFS", "UKFS", "UKFS", "UNDE", "UNDE", "UNDE", "WOOD", "WOOD", "WOOD", "WREF", "WREF"),
  year = c(rep(2020L, 19),
           2022L, 2023L, 2022L, 2022L, 2023L, 2024L, 2022L, 2024L, 2021L, 2023L, 2024L,
           2023L, 2021L, 2021L, 2022L, 2023L, 2024L, 2021L, 2022L, 2023L, 2024L,
           2022L, 2023L, 2024L, 2022L, 2023L, 2024L, 2022L, 2023L, 2024L, 2022L, 2023L),
  n_plots = c(rep(0L, 8), 4L, 11L, 5L, 5L, 7L, 3L, 16L, 15L, 10L, 13L, 10L,
              10L, 11L, 4L, 15L, 10L, 10L, 10L, 11L, 7L, 11L, 10L,
              12L, 9L, 13L, 10L, 10L, 10L, 14L, 10L, 10L, 10L,
              10L, 10L, 10L, 15L, 12L, 10L, 15L, 10L, 10L, 10L, 15L),
  stringsAsFactors = FALSE)

.sampling_note <- function(site, start, end, kind, label, text, source_label,
                           source_url = NEON_PLANT_PRODUCT_URL)
  data.frame(site = site, start = as.Date(start), end = as.Date(end), kind = kind,
             label = label, text = text, source_label = source_label,
             source_url = source_url, stringsAsFactors = FALSE)

# 2020, measured: no 1 m^2 record at all, or fewer plots than the site's effort
# floor in every bout (annual_plot_effort()).  NEON documents reduced or
# cancelled sampling during COVID-19 across the network (change log 17950).
.covid_note <- function(site, n) {
  if (n == 0L)
    .sampling_note(site, "2020-01-01", "2020-12-31", "gap", "2020: COVID, no survey",
      "No plant survey in 2020; NEON cut or cancelled field sampling at many sites during COVID-19.",
      "NEON change log 17950")
  else
    .sampling_note(site, "2020-01-01", "2020-12-31", "gap", sprintf("2020: COVID, %d plots", n),
      sprintf("Only %d plots surveyed in 2020; NEON cut or cancelled field sampling at many sites during COVID-19.", n),
      "NEON change log 17950")
}

# 2021 to 2024, measured: fewer plots than the site's effort floor in every
# bout, with no matching entry in NEON's change log (Flora audit, 2026-12-04;
# TOOL 2021 has one, 68518, and its own row).
.fewer_note <- function(site, first, last, n_min, n_max) {
  span <- if (first == last) as.character(first) else sprintf("%d to %d", first, last)
  n_txt <- if (n_min == n_max) as.character(n_min) else sprintf("%d to %d", n_min, n_max)
  .sampling_note(site, sprintf("%d-01-01", first), sprintf("%d-12-31", last), "site",
    sprintf("Fewer plots, %s", span),
    sprintf("Fewer plots surveyed (n = %s); not explained in NEON's change log.", n_txt),
    "Measured in the bundle; no NEON change-log entry", NA_character_)
}

SAMPLING_NOTES <- rbind(
  .sampling_note("all", "2018-01-01", "2018-12-31", "design", "2018: 10/100 m² at half the plots",
    "In 2018 NEON surveyed the 10 and 100 m² subplots at half the plots and only the 1 m² quadrats at the rest.",
    "NEON change log 16203"),
  .sampling_note("all", "2019-01-01", NA, "design", "6 quadrats per plot from 2019",
    "From 2019 NEON records 6 of the 8 1 m² quadrats per plot and surveys the 10 and 100 m² subplots every other year.",
    "NEON change log 16204 and 16207"),
  .sampling_note("all", "2020-01-01", NA, "method", "Skipped subplots flagged from 2020",
    "From 2020 NEON flags scheduled subplots it could not sample; before 2020 a skipped subplot left no record.",
    "NEON change log 16208"),
  .sampling_note("all", "2026-01-01", "2026-12-31", "gap", "2026: no plant sampling",
    "NEON suspended plant diversity sampling for 2026 because of budget demands and plans to resume in 2027.",
    "NEON change log 110012"),
  .sampling_note("BLAN", "2019-01-01", NA, "site", "20 distributed plots from 2019",
    "NEON set BLAN at 20 distributed plots from 2019; the data show 20 a year in 2016 to 2024, except 16 in 2021.",
    "NEON change log 92504"),
  .sampling_note("SERC", "2019-01-01", NA, "site", "Listed cut to 20 plots not in the data",
    "NEON lists a cut to 20 distributed plots at SERC from 2019; the data still hold 30 a year in 2019 and 2021 to 2024.",
    "NEON change log 92504"),
  .sampling_note("ORNL", "2019-01-01", NA, "site", "25 distributed plots from 2019",
    "NEON cut ORNL to 25 distributed plots from 2019; the data show 23 to 25 a year in 2019 to 2024, against 25 to 30 before.",
    "NEON change log 92504"),
  .sampling_note("YELL", "2022-01-01", "2022-12-31", "gap", "2022: flood, no survey",
    "No plant survey in 2022: the June 2022 flood closed the roads into Yellowstone until the end of October.",
    "NEON change log 68519"),
  .sampling_note("DELA", "2025-12-31", NA, "site", "Field work ended December 2025",
    "NEON ended field work at DELA at the end of December 2025, at the site host's request.",
    "NEON change log 110614"),
  # 2020 (COVID-19, change log 17950): measured plot counts, fixed bout.
  .covid_note("BARR", 0L), .covid_note("CLBJ", 0L), .covid_note("JORN", 0L),
  .covid_note("MOAB", 0L), .covid_note("OAES", 0L), .covid_note("ONAQ", 0L),
  .covid_note("SOAP", 0L), .covid_note("TEAK", 0L),
  .covid_note("DSNY", 4L), .covid_note("HEAL", 11L), .covid_note("JERC", 5L),
  .covid_note("LENO", 5L), .covid_note("OSBS", 7L), .covid_note("SERC", 3L),
  .covid_note("SJER", 16L), .covid_note("TREE", 10L),
  .covid_note("UNDE", 13L), .covid_note("YELL", 10L),
  # TOOL 2020 and 2021: a site entry of its own (Toolik quarantine, 2020 to 2022).
  .sampling_note("TOOL", "2020-01-01", "2021-12-31", "gap", "2020 to 2021: Toolik quarantine",
    "Only 15 plots surveyed in 2020 and 14 in 2021; a COVID-19 quarantine at Toolik Field Station cut NEON's field visits.",
    "NEON change log 68518"),
  # 2021 to 2024: measured plot reductions with no NEON change-log entry.
  .fewer_note("ABBY", 2022, 2023, 10, 11), .fewer_note("CLBJ", 2022, 2022, 4, 4),
  .fewer_note("DCFS", 2022, 2024, 10, 15), .fewer_note("DSNY", 2022, 2022, 10, 10),
  .fewer_note("KONZ", 2024, 2024, 11, 11), .fewer_note("MOAB", 2021, 2021, 7, 7),
  .fewer_note("NOGP", 2023, 2024, 10, 11), .fewer_note("OAES", 2023, 2023, 12, 12),
  .fewer_note("ONAQ", 2021, 2021, 9, 9), .fewer_note("SJER", 2021, 2021, 13, 13),
  .fewer_note("STEI", 2022, 2024, 10, 10),
  .fewer_note("TREE", 2022, 2024, 10, 10), .fewer_note("UKFS", 2022, 2024, 10, 10),
  .fewer_note("UNDE", 2022, 2024, 10, 15), .fewer_note("WOOD", 2022, 2024, 10, 15),
  .fewer_note("WREF", 2022, 2023, 10, 15)
)
rownames(SAMPLING_NOTES) <- NULL

.note_year <- function(d) as.integer(format(d, "%Y"))

# Every note that applies to one site: the network-wide rows plus its own,
# oldest first.
sampling_notes_for <- function(site, notes = SAMPLING_NOTES) {
  site <- if (is.null(site) || !length(site) || is.na(site[1])) "" else as.character(site[1])
  n <- notes[notes$site %in% c("all", site), , drop = FALSE]
  n <- n[order(n$start, n$site != "all", method = "radix"), , drop = FALSE]
  rownames(n) <- NULL
  n
}

# The notes that touch one year at a site: a bounded row whose period covers
# the year, or an open-ended row that starts in it.  For hover text.
sampling_notes_in_year <- function(site, year, notes = SAMPLING_NOTES) {
  n <- sampling_notes_for(site, notes)
  if (!nrow(n)) return(n)
  y0 <- .note_year(n$start); y1 <- .note_year(n$end)
  hit <- ifelse(is.na(y1), y0 == year, y0 <= year & y1 >= year)
  n[hit %in% TRUE, , drop = FALSE]
}

# The notes as an export table (sampling_notes.csv): the table's own columns,
# dates as ISO text, an open end and a missing URL as blanks.
sampling_notes_csv <- function(site, notes = SAMPLING_NOTES) {
  n <- sampling_notes_for(site, notes)
  data.frame(site = n$site, start = format(n$start, "%Y-%m-%d"),
             end = ifelse(is.na(n$end), "", format(n$end, "%Y-%m-%d")),
             kind = n$kind, label = n$label, text = n$text,
             source_label = n$source_label,
             source_url = ifelse(is.na(n$source_url), "", n$source_url),
             stringsAsFactors = FALSE)
}

# How a note's date reads in the app: "2019 on", "2020", "2022 to 2024",
# "December 2025 on" (a note that starts on a month's last day names the month).
sampling_note_when <- function(start, end) {
  fmt <- function(d) {
    d <- as.Date(d)
    if (format(d, "%m-%d") %in% c("01-01")) format(d, "%Y")
    else format(d, "%B %Y")
  }
  vapply(seq_along(start), function(i) {
    s <- start[i]; e <- end[i]
    if (is.na(e)) return(paste(fmt(s), "on"))
    ys <- format(as.Date(s), "%Y"); ye <- format(as.Date(e), "%Y")
    if (identical(ys, ye)) ys else sprintf("%s to %s", ys, ye)
  }, character(1))
}

# Plotly layout pieces for one site's annual chart spanning `years`: a thin
# dashed line at each persisting design change inside the span, a light band
# over each gap that overlaps it, and a short top label for each.  Labels are
# stacked in rows so none overprints another: with `px_per_year` (the plot's
# width in pixels per year) a label's width is estimated from its length, and
# a label that would run past the right end is anchored on its right edge;
# without it a label is taken to span three years.  Hovering a label shows the
# note's sentence.  Returns list(shapes, annotations, n_rows, xrange); the
# caller fixes the x axis to xrange, so a long label never stretches the axis.
sampling_marks <- function(site, years, dark = FALSE, notes = SAMPLING_NOTES, px_per_year = NULL) {
  yrs <- suppressWarnings(as.numeric(years)); yrs <- yrs[is.finite(yrs)]
  empty <- list(shapes = list(), annotations = list(), n_rows = 0L, xrange = NULL)
  if (!length(yrs)) return(empty)
  lo <- min(yrs); hi <- max(yrs)
  empty$xrange <- c(lo - 0.5, hi + 0.5)
  n <- sampling_notes_for(site, notes)
  if (!nrow(n)) return(empty)
  y0 <- .note_year(n$start); y1 <- .note_year(n$end)
  is_line <- n$kind == "design" & is.na(n$end) & y0 > lo & y0 <= hi
  is_band <- n$kind == "gap" & !is.na(y1) & y1 >= lo & y0 <= hi
  m <- data.frame(
    x0 = ifelse(is_line, y0 - 0.5, pmax(y0, lo) - 0.5),
    x1 = ifelse(is_line, y0 - 0.5, pmin(y1, hi) + 0.5),
    line = is_line, label = n$label, text = n$text, stringsAsFactors = FALSE)[is_line | is_band, , drop = FALSE]
  if (!nrow(m)) return(empty)
  m <- m[order(m$x0, method = "radix"), , drop = FALSE]
  line_col <- if (dark) "rgba(214,226,214,0.6)" else "rgba(70,80,70,0.55)"
  band_col <- if (dark) "rgba(214,226,214,0.10)" else "rgba(70,80,70,0.09)"
  txt <- if (dark) "#cfd8cf" else "#4a554a"
  # each label's extent in years: about 5.4 px a character at 9 px type
  ppy <- suppressWarnings(as.numeric(px_per_year))
  width <- if (length(ppy) == 1L && is.finite(ppy) && ppy > 0) (nchar(m$label) * 5.4 + 6) / ppy else rep(3, nrow(m))
  right <- m$x0 + width > hi + 0.5 & m$x0 - width >= lo - 0.5
  a <- ifelse(right, m$x0 - width, m$x0); b <- ifelse(right, m$x0, m$x0 + width)
  # a label takes the lowest row where it overlaps no label already placed
  row <- integer(nrow(m)); placed <- list()
  for (i in seq_len(nrow(m))) {
    r <- 1L
    while (r <= length(placed) && any(a[i] < placed[[r]][, 2] & b[i] > placed[[r]][, 1])) r <- r + 1L
    if (r > length(placed)) placed[[r]] <- matrix(numeric(0), ncol = 2)
    placed[[r]] <- rbind(placed[[r]], c(a[i], b[i]))
    row[i] <- r - 1L
  }
  list(
    shapes = lapply(seq_len(nrow(m)), function(i) if (m$line[i])
      list(type = "line", xref = "x", yref = "paper", x0 = m$x0[i], x1 = m$x1[i], y0 = 0, y1 = 1,
           line = list(color = line_col, width = 1, dash = "dash"), layer = "below")
      else
      list(type = "rect", xref = "x", yref = "paper", x0 = m$x0[i], x1 = m$x1[i], y0 = 0, y1 = 1,
           fillcolor = band_col, line = list(width = 0), layer = "below")),
    annotations = lapply(seq_len(nrow(m)), function(i) list(
      x = m$x0[i], y = 1, xref = "x", yref = "paper", text = m$label[i],
      hovertext = m$text[i], showarrow = FALSE, xanchor = if (right[i]) "right" else "left",
      yanchor = "bottom", textangle = 0, yshift = 13 * row[i], font = list(size = 9, color = txt))),
    n_rows = max(row) + 1L, xrange = c(lo - 0.5, hi + 0.5))
}
