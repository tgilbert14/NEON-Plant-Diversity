# ===========================================================================
# ui_helpers.R: small pure markup helpers for the Plant Diversity Explorer.
# No Shiny state, no reactive reads, no file or network access: every function
# takes plain values and returns a string or an htmltools tag, so
# scripts/test_ui_contracts.R can assert their output without a session.
# ===========================================================================

.ui_scalar <- function(x) {
  if (is.null(x) || !length(x)) return(NA)
  x[[1]]
}
.ui_blank <- function(x) {
  x <- .ui_scalar(x)
  is.na(x) || !nzchar(trimws(as.character(x)))
}

# Number formatted the way the hero count-up paints it (www/app.js animateCount):
# integers with a thousands separator, non-integers to one decimal.
ui_hero_value <- function(value) {
  v <- suppressWarnings(as.numeric(.ui_scalar(value)))
  if (!length(v) || is.na(v) || !is.finite(v)) return("n/a")
  if (abs(v - round(v)) < 1e-9) format(round(v), big.mark = ",", trim = TRUE, scientific = FALSE)
  else sprintf("%.1f", v)
}

# Accessible name for a clickable hero KPI tile. The tile is a role=button, so its
# aria-label replaces the visible text: carry the value, unit, label and sub-line.
# hero_aria_label(203, "", "species", "full-grain survey 2023")
#   -> "203 species, full-grain survey 2023. Open details"
hero_aria_label <- function(value, suffix = "", label = "", sub = NULL) {
  val <- ui_hero_value(value)
  suf <- if (identical(val, "n/a") || .ui_blank(suffix)) "" else as.character(.ui_scalar(suffix))
  lab <- if (.ui_blank(label)) "" else {
    l <- as.character(.ui_scalar(label))
    if (startsWith(l, "%")) {
      if (identical(val, "n/a")) paste0(" ", trimws(sub("^%", "", l))) else l   # "9.6% introduced cover" / "n/a introduced cover"
    } else paste0(" ", l)
  }
  s <- if (.ui_blank(sub)) "" else paste0(", ", as.character(.ui_scalar(sub)))
  paste0(val, suf, lab, s, ". Open details")
}

# First letter up, the rest untouched: tools::toTitleCase() turned
# "no 1 m² record" into "No 1 M² Record" and "no clear pattern" into a title.
# sentence_case("no clear pattern") -> "No clear pattern"
sentence_case <- function(x) {
  x <- as.character(.ui_scalar(x))
  if (is.na(x) || !nzchar(x)) return(x)
  paste0(toupper(substr(x, 1L, 1L)), substring(x, 2L))
}

# Axis label for a NEON scientificName: genus, epithet and any infraspecific
# rank, without the authorities, so a bar chart's names fit a phone. Hover text
# and tables keep the full name. Labels that collide fall back to the full name.
# short_taxon_label("Celtis ehrenbergiana (Klotzsch) Liebm.") -> "Celtis ehrenbergiana"
short_taxon_label <- function(x) {
  x <- as.character(x)
  out <- vapply(strsplit(trimws(ifelse(is.na(x), "", x)), "\\s+"), function(w) {
    w <- w[nzchar(w)]
    if (!length(w)) return(NA_character_)
    base <- paste(utils::head(w, 2L), collapse = " ")
    k <- match(TRUE, w %in% c("var.", "ssp.", "subsp.", "f."))
    if (!is.na(k) && k > 2L && k < length(w)) base <- paste(base, w[k], w[k + 1L])
    base
  }, character(1))
  dup <- !is.na(out) & (duplicated(out) | duplicated(out, fromLast = TRUE))
  out[dup] <- x[dup]
  out[is.na(x)] <- NA_character_
  out
}

# NEON ground-cover and NLCD codes are camelCase field values; spell them as
# words for chart labels. humanize_code("biocrustLightCyanobacteria") ->
# "biocrust light cyanobacteria"; the CSVs keep NEON's codes.
humanize_code <- function(x) {
  x <- as.character(x)
  out <- tolower(gsub("([a-z])([A-Z])", "\\1 \\2", x))
  out[is.na(x)] <- NA_character_
  out
}

# Tile labels are upper-cased by CSS, which turns "m²" into "M²" (square
# megametres). Escape the label and wrap each unit so .unit-lc keeps it lower
# case: keep_unit_case("total 1 m² cover") -> total 1 <span class="unit-lc">m²</span> cover
keep_unit_case <- function(x) {
  x <- htmltools::htmlEscape(as.character(x))
  htmltools::HTML(gsub("m²", "<span class=\"unit-lc\">m²</span>", x, fixed = TRUE))
}

# Short source receipt for the hero band. The visible text carries the record
# span, release, query cutoff and the last six characters of the receipt ID; the
# full ID rides in the title attribute (and in the PDF and provenance export).
# short_receipt_html(2016, 2024, "RELEASE-2026", "2026-09-30", "PDE-...811cc7")
#   -> <span class="hero-receipt-text" title="PDE-...811cc7">records 2016 to 2024 ·
#      RELEASE-2026 · query through 2026-09-30 · receipt …811cc7</span>
short_receipt_html <- function(start_year, end_year, release, cutoff, receipt_id) {
  sy <- suppressWarnings(as.integer(.ui_scalar(start_year)))
  ey <- suppressWarnings(as.integer(.ui_scalar(end_year)))
  parts <- character(0)
  if (!is.na(sy) && !is.na(ey))
    parts <- c(parts, if (sy == ey) sprintf("records %d", sy) else sprintf("records %d to %d", sy, ey))
  if (!.ui_blank(release)) parts <- c(parts, as.character(.ui_scalar(release)))
  parts <- c(parts, sprintf("query through %s",
                            if (.ui_blank(cutoff)) "n/a" else as.character(.ui_scalar(cutoff))))
  id <- if (.ui_blank(receipt_id)) NA_character_ else as.character(.ui_scalar(receipt_id))
  parts <- c(parts, if (is.na(id)) "receipt n/a"
                    else sprintf("receipt …%s", substr(id, max(1L, nchar(id) - 5L), nchar(id))))
  htmltools::tags$span(class = "hero-receipt-text",
                       title = if (is.na(id)) NULL else id,
                       paste(parts, collapse = " · "))
}

# Landing-view data line: "NEON data through 2024 · RELEASE-2026 · DOI 10.48443/..."
# with the DOI as a link. A missing release drops the release and DOI parts.
data_through_line <- function(year, release = NA_character_, doi = NA_character_) {
  y <- suppressWarnings(as.integer(.ui_scalar(year)))
  first <- if (is.na(y)) "NEON data through n/a" else sprintf("NEON data through %d", y)
  rel_ok <- !.ui_blank(release)
  doi_ok <- rel_ok && !.ui_blank(doi)
  doi_s <- if (doi_ok) as.character(.ui_scalar(doi)) else NA_character_
  htmltools::tags$p(class = "data-through",
    first,
    if (rel_ok) paste0(" · ", as.character(.ui_scalar(release))),
    if (doi_ok) htmltools::tagList(" · ",
      htmltools::tags$a(href = doi_s, target = "_blank", rel = "noopener",
                        paste("DOI", sub("^https?://(dx\\.)?doi\\.org/", "", doi_s)))))
}

# Escaped pin-card HTML for one introduced species on the cross-scale chart. The
# species name rides in a single-quoted data-tag, so it must be attribute-escaped
# (Erodium cicutarium (L.) L'Hér. ex Aiton carries an apostrophe); pincards.js
# reads it back with getAttribute, which decodes the entity.
foothold_tip_html <- function(scientificName, family, plots_1m, plots_400,
                              mean_cover_1m = NA_real_) {
  nm  <- as.character(scientificName); nm[is.na(nm)] <- ""
  fam <- as.character(family); fam[is.na(fam)] <- "n/a"
  p1 <- suppressWarnings(as.integer(plots_1m)); p4 <- suppressWarnings(as.integer(plots_400))
  mc <- suppressWarnings(as.numeric(mean_cover_1m))
  if (length(mc) != length(nm)) mc <- rep_len(mc, length(nm))
  paste0(
    "<span class='smt-pin-emoji'>\U0001F33F</span> <b><i>", htmltools::htmlEscape(nm), "</i></b><br/>",
    "<span class='smt-pin-stats'>", htmltools::htmlEscape(fam), " · introduced",
      "<br/>", p1, " plot", ifelse(p1 == 1, "", "s"), " at 1 m² · ",
      p4, " plot", ifelse(p4 == 1, "", "s"), " in the 400 m² plot",
      ifelse(is.finite(mc), paste0("<br/>mean ", signif(mc, 3), "% cover at 1 m²"), ""),
      "</span>",
    "<br/><span class='smt-open-foothold' role='button' tabindex='0' data-tag='",
      htmltools::htmlEscape(nm, attribute = TRUE),
      "'>\U0001F50E Where is it? &rarr;</span>",
    "<br/><em class='smt-pin-hint'>Tap the dot to pin this card</em>")
}

# Scope chip: a persistent label naming what a view covers ("All 46 sites", "SRER").
scope_chip <- function(label) {
  if (.ui_blank(label)) return(NULL)
  htmltools::tags$span(class = "scope-chip",
    bsicons::bs_icon("geo-alt"),
    htmltools::tags$span(class = "scope-chip-label", as.character(.ui_scalar(label))))
}

# Watchlist display value: "<0.1" for present-but-tiny cover, else one decimal.
watchlist_cover_label <- function(x) {
  x <- suppressWarnings(as.numeric(x))
  ifelse(!is.finite(x), "n/a",
         ifelse(x > 0 & x < 0.1, "<0.1", sprintf("%.1f", x)))
}

# QC-flag level -> the suite's .qc-flag-<level> class.
qc_flag_class <- function(level) {
  lv <- tolower(as.character(.ui_scalar(level)))
  if (is.na(lv) || !lv %in% c("high", "warn", "info", "clean")) lv <- "info"
  paste0("qc-flag-", lv)
}

# A QC flag header rendered as a real button. A delegated handler in www/app.js
# sends Shiny.setInputValue('qcFlagOpen', <flag id>, {priority: 'event'}).
qc_flag_button <- function(flag_id, ...) {
  htmltools::tags$button(type = "button", class = "evo-flag-h qc-flag-btn",
                         `data-qc-flag` = as.character(.ui_scalar(flag_id)), ...)
}

# NEON change-log notices as a short list. `notices` is plant_site_notices()
# output: data.frame(id, date, text, location). NULL or zero rows -> NULL.
neon_notices_html <- function(notices, class = "neon-notices", heading = "NEON notices") {
  if (is.null(notices) || !is.data.frame(notices) || !nrow(notices)) return(NULL)
  items <- lapply(seq_len(nrow(notices)), function(i) {
    id <- as.character(notices$id[i]); dt <- as.character(notices$date[i])
    txt <- as.character(notices$text[i])
    # the colon rides inside the span: as its own child it rendered "2026-01-28 : text"
    htmltools::tags$li(
      htmltools::tags$span(class = "neon-notice-id",
        sprintf("NEON %s%s:", if (is.na(id)) "notice" else paste("change log", id),
                if (is.na(dt) || !nzchar(dt)) "" else paste0(", ", dt))),
      if (is.na(txt)) "n/a" else txt)
  })
  htmltools::tags$div(class = class,
    htmltools::tags$span(class = "neon-notices-h", heading),
    htmltools::tags$ul(items))
}

# ---- sampling effort (2026-12) -----------------------------------------------
# Site cards, map popup and About: the headline is mean species per 400 m² plot,
# because a site total grows with the number of plots NEON surveyed (STEI: 230
# species from 10 plots in 2023 against 311 from 30 in 2021).  NULL when the
# index predates the column, so the caller falls back to the total.
site_plot_richness_label <- function(mean_richness) {
  v <- suppressWarnings(as.numeric(.ui_scalar(mean_richness)))
  if (is.na(v) || !is.finite(v)) return(NULL)
  sprintf("%.1f species per 400 m² plot", v)
}

# The total that follows it: "203 species in 33 plots (2023)".
site_total_label <- function(richness, n_plots, year) {
  s <- suppressWarnings(as.numeric(.ui_scalar(richness)))
  n <- suppressWarnings(as.numeric(.ui_scalar(n_plots)))
  y <- suppressWarnings(as.numeric(.ui_scalar(year)))
  if (is.na(s)) return("species count n/a")
  out <- sprintf("%s species", format(s, big.mark = ",", trim = TRUE, scientific = FALSE))
  if (!is.na(n)) out <- sprintf("%s in %s %s", out, format(n, trim = TRUE, scientific = FALSE),
                                if (n == 1) "plot" else "plots")
  if (!is.na(y)) out <- sprintf("%s (%s)", out, format(y, trim = TRUE, scientific = FALSE))
  out
}

# Plots where something was found out of the plots surveyed: "4/33".  Vectorised;
# the bare count when the denominator is unknown.
plots_of_label <- function(n, total) {
  n <- suppressWarnings(as.numeric(n)); total <- suppressWarnings(as.numeric(total))
  ifelse(is.na(n), "n/a", ifelse(is.na(total), format(n, trim = TRUE),
                                 sprintf("%s/%s", format(n, trim = TRUE), format(total, trim = TRUE))))
}

# The completeness line of the map tooltip.  `pct` is the share of the NRCS
# reference list found in the grain event's `n_plots` plots, `r10` the mean
# share found in 10 of them (the map colour), `status` the applicability text.
completeness_tooltip <- function(pct, n_plots, year, r10 = NA_real_, status = NA_character_,
                                 colour = FALSE) {
  pct <- suppressWarnings(as.numeric(.ui_scalar(pct)))
  r10 <- suppressWarnings(as.numeric(.ui_scalar(r10)))
  status <- as.character(.ui_scalar(status))
  if (is.na(pct)) return(if (!is.na(status) && grepl("^cropland", status))
    "no native reference (cropland)" else "no reference list")
  n <- suppressWarnings(as.numeric(.ui_scalar(n_plots)))
  y <- suppressWarnings(as.numeric(.ui_scalar(year)))
  out <- sprintf("<b>%.0f%%</b> of the NRCS reference list found in %s plots%s;<br>fewer plots find fewer species.",
                 pct, if (is.na(n)) "the" else format(n, trim = TRUE),
                 if (is.na(y)) "" else sprintf(" (%s)", format(y, trim = TRUE, scientific = FALSE)))
  if (isTRUE(colour)) out <- paste0(out, if (is.na(r10))
    "<br>Map colour: n/a, under 10 plots surveyed."
    else sprintf("<br>Map colour: <b>%.0f%%</b> found in 10 plots.", r10))
  out
}

# "How this site was sampled": the link that ends the one muted caption line
# under every effort-sensitive chart, and that line.  The link fires one
# priority input (howSampled) that opens the view; an <a href> is keyboard
# operable without a handler of its own.
how_sampled_link <- function() {
  htmltools::tags$a(href = "#", class = "how-sampled-link",
    onclick = "Shiny.setInputValue('howSampled', Date.now(), {priority: 'event'}); return false;",
    "How this site was sampled")
}
effort_caption <- function(text) {
  if (.ui_blank(text)) return(NULL)
  htmltools::tags$p(class = "effort-cap", as.character(.ui_scalar(text)), " ", how_sampled_link())
}

# Where to put each point's text label so labels of close points do not sit on
# top of each other. x and y are the plotted values; a label is about `w` of the
# x range wide and `h` of the y range tall. Each point takes the first of top,
# bottom, right, left whose label box clears every label already placed and
# every other point; with no clear side it keeps the one with the least overlap.
label_positions <- function(x, y, w = 0.13, h = 0.09) {
  n <- length(x); if (!n) return(character(0))
  nx <- (x - min(x)) / max(diff(range(x)), 1e-9); ny <- (y - min(y)) / max(diff(range(y)), 1e-9)
  side <- c("top center", "bottom center", "middle right", "middle left")
  off <- list(c(0, h), c(0, -h), c(w / 2 + 0.03, 0), c(-w / 2 - 0.03, 0))
  # a label's text is a little shorter than the step that lifts it off its point
  th <- 0.8 * h
  hit <- function(cx, cy, bx, by, bw = w, bh = th) abs(cx - bx) < (w + bw) / 2 & abs(cy - by) < (th + bh) / 2
  out <- character(n); lx <- ly <- rep(NA_real_, n)
  for (i in order(-ny, nx)) {
    cost <- vapply(seq_along(side), function(k) {
      cx <- nx[i] + off[[k]][1]; cy <- ny[i] + off[[k]][2]
      placed <- which(!is.na(lx))
      sum(hit(cx, cy, lx[placed], ly[placed])) + sum(hit(cx, cy, nx[-i], ny[-i], 0.03, 0.05)) +
        (cx < -0.02 || cx > 1.02) + 0.01 * (k - 1)
    }, numeric(1))
    k <- which.min(cost); out[i] <- side[k]; lx[i] <- nx[i] + off[[k]][1]; ly[i] <- ny[i] + off[[k]][2]
  }
  out
}

# Which stated rain season applies to this site's survey?  In the monsoon desert
# the driver table states two for plant richness, one per survey: winter rain
# for the spring survey and monsoon rain for the late-summer one.  The usual
# survey month (July to October is late summer) picks the row; the other season
# is not tested, and the winter-annual row for introduced cover is set aside at
# a late-summer survey.  Returns the climate bundle with that site's rows chosen;
# unchanged outside the monsoon desert or while the month is unknown.
clim_for_survey <- function(b, site, response, survey_month) {
  st <- climate_setting(b, site)
  if (is.null(st) || !identical(st$setting, "monsoon_desert") ||
      length(survey_month) != 1L || is.na(survey_month)) return(b)
  late <- survey_month %in% 7:10
  p <- b$priors
  here <- p$setting == "monsoon_desert" & p$response == response & p$site %in% c("", site)
  if (identical(response, "plant_richness_m2")) {
    want <- if (late) "precip_monsoon" else "precip_winter"
    if (!any(here & p$driver == want)) return(b)
    p$tier[here & p$driver == want] <- "lead"
    p <- p[!(here & p$tier != "none" & p$driver != want), , drop = FALSE]
  } else if (identical(response, "plant_intro_pct") && late) {
    i <- which(here & p$tier == "lead" & p$driver == "precip_winter")
    if (!length(i)) return(b)
    p$tier[i] <- "none"; p$driver[i] <- ""; p$sign[i] <- ""; p$lag_years[i] <- NA
    p$reason[i] <- paste0("The stated link is winter rain and winter annuals, seen in a spring survey. ",
                          "NEON's yearly survey here is in late summer")
    p$waiting_for[i] <- ""
  }
  b$priors <- p
  b
}

# One plain line for the card when the survey month chose the rain season.
clim_survey_note <- function(setting, response, survey_month) {
  if (!identical(setting, "monsoon_desert") || !identical(response, "plant_richness_m2") ||
      length(survey_month) != 1L || is.na(survey_month)) return(NULL)
  if (survey_month %in% 7:10)
    sprintf("NEON's yearly survey here is usually in %s, so this card uses the summer monsoon rain of the same year. Rain after the survey is in that total.",
            month.name[survey_month])
  else sprintf("NEON's yearly survey here is usually in %s, so this card uses the winter rain before it.", month.name[survey_month])
}

# The fixed bout a site's yearly feed uses, from the feed's own note ("bout 2
# only ..."); NA at a site NEON surveys once a year.
clim_feed_bout <- function(notes) {
  m <- regmatches(notes, regexpr("bout [0-9]+ only", notes))
  if (!length(m)) return(NA_integer_)
  as.integer(sub("bout ([0-9]+) only", "\\1", names(sort(table(m), decreasing = TRUE))[1]))
}

# Should the stated-driver result be held back at this site?  In the monsoon
# desert NEON surveys plants in spring and again after the summer rains, and the
# two surveys follow different rain seasons.  The driver table's row is written
# for the spring survey, so until the feed says which month its bout falls in
# (survey_month, written from the 2026-12 refresh on) no result is shown.
# Returns NULL (show the card) or the sentence to show instead.
clim_hold_reason <- function(setting, bout, survey_month) {
  if (!identical(setting, "monsoon_desert") || is.na(bout)) return(NULL)
  if (length(survey_month) == 1L && !is.na(survey_month)) return(NULL)
  sprintf(paste0("No result is shown here yet. NEON surveys plants at this site twice in some years, and the two ",
                 "surveys follow different rain seasons. This series is survey bout %d, and the month it falls in ",
                 "is not in the data until the next refresh."), bout)
}
