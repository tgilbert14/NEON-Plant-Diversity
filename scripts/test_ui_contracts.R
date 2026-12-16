# ===========================================================================
# test_ui_contracts.R: fixtures for the pure UI helpers (R/ui_helpers.R), the
# bundle-path allowlist and the page shell. Run from the repo root:
#   Rscript --vanilla scripts/test_ui_contracts.R
# Sources global.R (bundle-only, PDE_LIVE=0) and ui.R; never sources server.R.
# ===========================================================================
Sys.setenv(PDE_LIVE = "0")
suppressPackageStartupMessages(source("global.R", local = FALSE))
source("ui.R", local = FALSE)

fail <- function(...) stop(sprintf(...), call. = FALSE)
check <- function(ok, ...) if (!isTRUE(ok)) fail(...)

# 1. foothold tip: an apostrophe name round-trips through the single-quoted data-tag
erodium <- "Erodium cicutarium (L.) L'Hér. ex Aiton"
tip <- foothold_tip_html(erodium, "Geraniaceae", 0L, 4L, NA_real_)
m <- regmatches(tip, regexec("data-tag='([^']*)'", tip))[[1]]
check(length(m) == 2L, "foothold tip: no single-quoted data-tag found")
decode <- function(x) {
  x <- gsub("&#39;", "'", x, fixed = TRUE); x <- gsub("&quot;", "\"", x, fixed = TRUE)
  x <- gsub("&lt;", "<", x, fixed = TRUE);  x <- gsub("&gt;", ">", x, fixed = TRUE)
  gsub("&amp;", "&", x, fixed = TRUE)
}
check(identical(decode(m[2]), erodium), "foothold tip: data-tag decodes to '%s', not the full name", decode(m[2]))
check(!grepl("<script", foothold_tip_html("<script>x</script>", "F", 1L, 1L), fixed = TRUE),
      "foothold tip: visible name is not HTML-escaped")

# 2. hero aria-label carries the value, unit and sub-line
lab <- hero_aria_label(203, "", "species", "full-grain survey 2023")
check(identical(lab, "203 species, full-grain survey 2023. Open details"), "hero_aria_label: got '%s'", lab)
lab2 <- hero_aria_label(9.6, "", "% introduced cover", NULL)
check(grepl("9.6", lab2, fixed = TRUE), "hero_aria_label: value missing from '%s'", lab2)
# the hero tile passes the percent sign as the value's suffix (the tile shows "9.6%")
lab3 <- hero_aria_label(9.6, "%", "introduced cover", NULL)
check(identical(lab3, "9.6% introduced cover. Open details"), "hero_aria_label: got '%s'", lab3)
check(grepl("^n/a", hero_aria_label(NA, "", "plots")), "hero_aria_label: NA value is not n/a")

# 3. short receipt keeps the full ID in title and shows only the tail
rid <- "PDE-DP1.10058.001-query-through-2026-09-30-sha256-d7e9e0de7d8e624cb4e4f9d6d64b4a41ae58f09ead497ce1307983b797811cc7"
rh <- as.character(short_receipt_html(2016, 2024, "RELEASE-2026", "2026-09-30", rid))
check(grepl(sprintf("title=\"%s\"", rid), rh, fixed = TRUE), "short_receipt_html: full ID not in title")
check(grepl("records 2016 to 2024 · RELEASE-2026 · query through 2026-09-30 · receipt …811cc7", rh, fixed = TRUE),
      "short_receipt_html: visible text is '%s'", rh)
rh_na <- as.character(short_receipt_html(2016, 2024, NA, "2026-09-30", rid))
check(!grepl("RELEASE", rh_na, fixed = TRUE), "short_receipt_html: NA release still printed")

# 4. data-through line links the DOI and drops release parts when NA
dl <- as.character(data_through_line(2024, "RELEASE-2026", "https://doi.org/10.48443/9g4s-hq52"))
check(grepl("NEON data through 2024", dl, fixed = TRUE) && grepl("href=\"https://doi.org/10.48443/9g4s-hq52\"", dl, fixed = TRUE),
      "data_through_line: got '%s'", dl)
check(!grepl("href", as.character(data_through_line(2024, NA, NA)), fixed = TRUE), "data_through_line: NA release kept a link")

# 5. bundle path allowlist
check(is.null(load_site_bundle("../../data-sample/demo")), "load_site_bundle accepted a path outside data/sites")
check(is.null(load_site_bundle(c("SRER", "JORN"))), "load_site_bundle accepted a vector")
check(is.null(load_site_bundle(NA_character_)), "load_site_bundle accepted NA")
check(!is.null(load_site_bundle("SRER")), "load_site_bundle rejected SRER")

# 6. page shell: <title>, lang, and no stray window_title/fillable attributes
page <- as.character(htmltools::renderTags(ui)$html)
# the document Shiny actually serves (renderPage applies the page's lang attribute)
full <- paste(as.character(shiny:::renderPage(ui)), collapse = "\n")
check(grepl("<title>NEON Plant Diversity Explorer</title>", full, fixed = TRUE), "page: no <title>NEON Plant Diversity Explorer</title>")
check(grepl("lang=\"en\"", full, fixed = TRUE), "page: no lang=\"en\"")
check(!grepl("window_title", full, fixed = TRUE), "page: stray window_title attribute")
check(!grepl("fillable=\"FALSE\"", full, fixed = TRUE), "page: stray fillable attribute")

# 7. info popover triggers carry an accessible name
check(grepl("aria-label=\"About: ", page, fixed = TRUE), "info_pop: trigger has no aria-label")

# 8. sentence case keeps units and the rest of the phrase as written
check(identical(sentence_case("no 1 m² record in the 2024 bout"), "No 1 m² record in the 2024 bout"),
      "sentence_case: got '%s'", sentence_case("no 1 m² record in the 2024 bout"))
check(identical(sentence_case("no clear pattern"), "No clear pattern"), "sentence_case: verdict not sentence case")

# 9. a NEON notice reads "<id>, <date>: <text>" with no space before the colon
nt <- as.character(neon_notices_html(data.frame(id = "110012", date = "2026-01-28", text = "Suspended sampling.")))
check(grepl("2026-01-28:</span>", nt, fixed = TRUE), "neon_notices_html: colon is not attached to the date")

# 10. short taxon labels drop authorities, keep infraspecific ranks, never collide
st <- short_taxon_label(c("Celtis ehrenbergiana (Klotzsch) Liebm.",
                          "Bouteloua curtipendula (Michx.) Torr. var. caespitosa Gould & Kapadia",
                          "Poaceae", NA,
                          "Aristida purpurea Nutt.", "Aristida purpurea Nutt. var. longiseta (Steud.) Vasey",
                          "Aristida purpurea Torr."))
check(identical(st[1:4], c("Celtis ehrenbergiana", "Bouteloua curtipendula var. caespitosa", "Poaceae", NA)),
      "short_taxon_label: got '%s'", paste(st[1:4], collapse = "' / '"))
check(identical(st[6], "Aristida purpurea var. longiseta") && identical(st[c(5, 7)], c("Aristida purpurea Nutt.", "Aristida purpurea Torr.")),
      "short_taxon_label: colliding labels did not fall back to full names")

# 11. ground-cover codes read as words
check(identical(humanize_code(c("biocrustLightCyanobacteria", "litter", NA)),
                c("biocrust light cyanobacteria", "litter", NA)),
      "humanize_code: got '%s'", paste(humanize_code(c("biocrustLightCyanobacteria", "litter", NA)), collapse = "' / '"))
check(identical(humanize_code(c("shrubScrub", "emergentHerbaceousWetlands")),
                c("shrub scrub", "emergent herbaceous wetlands")),
      "humanize_code: NLCD classes did not read as words")

# 12. an upper-cased tile label keeps its unit lower case, and stays escaped
ku <- as.character(keep_unit_case("total 1 m² cover (2024)"))
check(identical(ku, "total 1 <span class=\"unit-lc\">m²</span> cover (2024)"), "keep_unit_case: got '%s'", ku)
check(identical(as.character(keep_unit_case("native")), "native"), "keep_unit_case: a label without a unit changed")
check(identical(as.character(keep_unit_case("a<b")), "a&lt;b"), "keep_unit_case: label not HTML-escaped")

# 13. the satellite and terrain credits keep their words, joined without an em dash
for (bm in c("Esri.WorldImagery", "Esri.WorldTopoMap")) {
  a <- provider_attribution_middot(bm)
  check(is.character(a) && grepl("^Tiles &copy; Esri &middot; ", a) && !grepl("&mdash;", a, fixed = TRUE) &&
          !grepl("{attribution.", a, fixed = TRUE) && grepl("GIS User Community", a, fixed = TRUE),
        "provider_attribution_middot(%s): got '%s'", bm, paste(a, collapse = ""))
}
check(is.null(provider_attribution_middot("CartoDB.Positron")), "provider_attribution_middot: a credit without an em dash was rewritten")
check(is.null(provider_attribution_middot("No.Such.Provider")), "provider_attribution_middot: an unknown provider did not fall back to NULL")

# 14. sampling effort (2026-12): the site-card headline is species per plot and
# the total names its plots and year; counts read n/N; the completeness tooltip
# names the plots; every effort caption ends with the "How this site was
# sampled" link that fires one priority input.
check(identical(site_plot_richness_label(72.1), "72.1 species per 400 m² plot"),
      "site_plot_richness_label: got '%s'", site_plot_richness_label(72.1))
check(is.null(site_plot_richness_label(NA)), "site_plot_richness_label: NA did not fall back")
check(identical(site_total_label(203, 33, 2023), "203 species in 33 plots (2023)"),
      "site_total_label: got '%s'", site_total_label(203, 33, 2023))
check(identical(site_total_label(5, 1, 2016L), "5 species in 1 plot (2016)"),
      "site_total_label: one plot reads '%s'", site_total_label(5, 1, 2016L))
check(identical(site_total_label(NA, 3, 2020), "species count n/a"), "site_total_label: NA richness")
check(identical(plots_of_label(c(4, NA, 7), c(33, 33, NA)), c("4/33", "n/a", "7")),
      "plots_of_label: got '%s'", paste(plots_of_label(c(4, NA, 7), c(33, 33, NA)), collapse = ","))
tt <- completeness_tooltip(52, 33, 2023, 42.9, "ok", colour = TRUE)
check(identical(tt, paste0("<b>52%</b> of the NRCS reference list found in 33 plots (2023);",
                           "<br>fewer plots find fewer species.<br>Map colour: <b>43%</b> found in 10 plots.")),
      "completeness_tooltip: got '%s'", tt)
check(grepl("Map colour: n/a, under 10 plots surveyed.", completeness_tooltip(60, 8, 2022, NA, "ok", colour = TRUE), fixed = TRUE),
      "completeness_tooltip: a site under 10 plots shows a colour share")
check(!grepl("Map colour", completeness_tooltip(52, 33, 2023, 42.9, "ok"), fixed = TRUE),
      "completeness_tooltip: the colour line shows when the map is not coloured by completeness")
check(identical(completeness_tooltip(NA, 30, 2023, NA, "cropland: no native reference applies"),
                "no native reference (cropland)"), "completeness_tooltip: cropland")
cap <- as.character(effort_caption("Each point is the mean over the same 24 plots."))
check(grepl("class=\"effort-cap\"", cap, fixed = TRUE) && grepl("How this site was sampled", cap, fixed = TRUE) &&
        grepl("Shiny.setInputValue(&#39;howSampled&#39;", cap, fixed = TRUE) &&
        grepl("priority: &#39;event&#39;", cap, fixed = TRUE),
      "effort_caption: got '%s'", cap)
check(is.null(effort_caption("")) && is.null(effort_caption(NULL)), "effort_caption: an empty caption drew a line")
# the boot-time site table carries the new headline for every bundled site
check(all(c("mean_plot_richness", "grain_year", "pct_detected_r10", "completeness_n_plots") %in% names(site_table)) &&
        all(is.finite(site_table$mean_plot_richness)) && all(site_table$grain_year >= 2013),
      "site_table lacks the per-plot headline, its year or the 10-plot completeness")
check(isTRUE(all.equal(site_table$mean_plot_richness[site_table$site == "STEI"], 72.1)),
      "site_table: STEI mean species per plot is not 72.1")

# ---- the site's stated climate driver (R/climate.R) --------------------------
# As server.R runs it: the site's usual survey month goes to the shared layer.
clim_month <- function(s) { m <- unname(CLIM_SURVEY_MONTH[s]); if (length(m) == 1L) m else NA }
clim_feed <- function(s, r = "plant_richness_m2")
  CLIM_FEED[CLIM_FEED$site == s & CLIM_FEED$signal == r & !CLIM_FEED$thin, c("year", "value")]
clim_rich <- function(s) {
  t <- climate_driver_test(CLIM, s, "plant_richness_m2", clim_feed(s), explore = CLIM_EXPLORE, nperm = 300L,
                           survey_month = clim_month(s))
  list(test = t, lines = climate_card_lines(t, "Species per quadrat", "plant species", up = "was higher", down = "was lower"),
       notes = CLIM_FEED$note[CLIM_FEED$site == s])
}
check(identical(CLIMATE_PRIORS_VERSION, "2026-12-4") && !is.null(CLIM) &&
        identical(CLIM$meta$priors_version, "2026-12-4"),
      "the climate card does not load the 2026-12-4 table from data/driver_priors.csv")
konz <- clim_rich("KONZ"); harv <- clim_rich("HARV"); srer <- clim_rich("SRER")
check(grepl("^Grassland and savanna", konz$lines$setting) && grepl("April to September rain", konz$lines$driver),
      "KONZ card does not lead with growing-season rain: '%s'", konz$lines$driver)
check(identical(harv$lines$tier, "none") && grepl("No weather driver is stated", harv$lines$driver),
      "HARV card should state that no weather driver is named: '%s'", harv$lines$driver)
all_text <- unlist(lapply(c("KONZ", "HARV", "SRER", "JORN", "MOAB", "WOOD"), function(s) unlist(clim_rich(s)$lines)))
check(!any(grepl("\\b(drives|causes|explains)\\b", all_text)), "a driver card uses drives, causes or explains")
# the monsoon desert is held until the feed names the survey month. From
# 2026-12-15 the feed's notes there name the late-summer survey, not a bout; a
# bundle without survey months keeps the fixed bout, says so, and is held.
fallback_note <- "33 plots; bout 2 only (this bundle has no survey months)."
check(is.na(clim_feed_bout(srer$notes)) && identical(clim_feed_bout(fallback_note), 2L) &&
        is.na(clim_feed_bout("12 plots.")),
      "clim_feed_bout does not read the fixed bout from the feed notes")
held <- clim_hold_reason(climate_setting(CLIM, "SRER")$setting, clim_feed_bout(fallback_note), NA)
check(is.character(held) && grepl("survey bout 2", held, fixed = TRUE) && !grepl("r = ", held, fixed = TRUE),
      "a monsoon-desert plant card without a survey month is not held")
# The cards under the late-summer rule (2026-12-15), with the app's own 2000
# permutations: JORN's suggestive winter-rain result belonged to the spring
# survey with an August 2015 year in it; at its late-summer survey monsoon rain
# leads and no clear link shows. These checks fail on master fd8d747.
card_links <- function(s, r = "plant_richness_m2")
  climate_driver_test(CLIM, s, r, clim_feed(s, r), explore = CLIM_EXPLORE, survey_month = clim_month(s))
link_txt <- function(t) with(t$links, sprintf("%s %s n %d r %.2f p %.3f p_adj %.3f %s", role, driver, n, r, p, p_adj, tier))
jorn_t <- card_links("JORN"); srer_t <- card_links("SRER")
check(identical(clim_month("JORN"), 9L) && identical(clim_month("SRER"), 8L) &&
        identical(link_txt(jorn_t), c("lead precip_monsoon n 8 r 0.37 p 0.355 p_adj 0.621 no_clear_link",
                                      "second precip_winter n 8 r -0.32 p 0.470 p_adj 0.708 no_clear_link")) &&
        identical(link_txt(srer_t)[1], "lead precip_monsoon n 9 r 0.78 p 0.013 p_adj 0.023 suggestive"),
      "the JORN or SRER species card is not the late-summer series: %s / %s",
      paste(link_txt(jorn_t), collapse = "; "), paste(link_txt(srer_t), collapse = "; "))
jorn_intro <- climate_card_lines(card_links("JORN", "plant_intro_pct"), "Introduced share", "plant species")
check(identical(jorn_intro$tier, "none") &&
        grepl("A link with winter rain is expected only in a spring survey", jorn_intro$driver, fixed = TRUE),
      "JORN's introduced-cover card at a late-summer survey should state no driver, in the layer's words")
check(is.null(clim_hold_reason("monsoon_desert", 2L, 8L)) && is.null(clim_hold_reason("grassland_savanna", 2L, NA)) &&
        is.null(clim_hold_reason("monsoon_desert", NA_integer_, NA)),
      "clim_hold_reason holds a card it should show")
# once the month is known the shared layer picks the rain season (2026-12-3): the
# season under way at the survey month, otherwise the one that ended most
# recently. At a late-summer survey monsoon rain leads and the winter row stays
# as a second driver, counted in the card's second p value; at a spring survey
# winter rain leads alone.
pri_at <- function(r, m, site = "SRER") climate_priors_for(CLIM, site, r, survey_month = m)
late <- pri_at("plant_richness_m2", 8L); spring <- pri_at("plant_richness_m2", 4L)
check(identical(late$driver[late$tier == "lead"], "precip_monsoon") &&
        identical(late$tier[late$driver == "precip_winter"], "second") &&
        identical(spring$driver, "precip_winter") && identical(spring$tier, "lead"),
      "the survey month does not pick the rain season: monsoon rain leading in August with winter rain kept second, winter rain alone in April")
intro_late <- pri_at("plant_intro_pct", 8L); intro_spring <- pri_at("plant_intro_pct", 4L)
check(identical(intro_late$tier, "none") &&
        startsWith(intro_late$reason, paste0("A link with winter rain is expected only in a spring survey; ",
                                             "NEON's yearly survey here is usually in August, during the summer monsoon")) &&
        identical(intro_spring$driver, "precip_winter") && identical(intro_spring$tier, "lead"),
      "the winter-annual row for introduced cover is not set aside at a late-summer survey")
check(identical(pri_at("plant_richness_m2", NA)$driver, c("precip_winter", "precip_monsoon")) &&
        identical(pri_at("plant_richness_m2", NA)$tier, c("lead", "second")) &&
        is.null(attr(pri_at("plant_richness_m2", NA), "survey")) &&
        identical(pri_at("plant_richness_m2", 8L, "KONZ"), climate_priors_for(CLIM, "KONZ", "plant_richness_m2")),
      "the survey month changed rows it should leave alone")
note_at <- function(r, m, site = "SRER") attr(pri_at(r, m, site), "survey")$note
check(identical(note_at("plant_richness_m2", 8L), paste(
        "NEON's yearly survey here is usually in August, so this card uses the summer monsoon rain of the same year.",
        "Rain after the survey is in that total.")) &&
        identical(note_at("plant_richness_m2", 4L),
                  "NEON's yearly survey here is usually in April, so this card uses the winter rain before it.") &&
        is.null(note_at("plant_intro_pct", 8L)) && is.null(note_at("plant_richness_m2", 8L, "KONZ")) &&
        is.null(note_at("plant_richness_m2", NA)),
      "the survey note is wrong about when it speaks or what it says")
# the kept winter row: counted in the second p value, never listed as a result of
# its own and its tier never printed (lead, 2026-12-05)
late_test <- climate_driver_test(CLIM, "SRER", "plant_richness_m2", clim_feed("SRER"), explore = CLIM_EXPLORE,
                                 nperm = 300L, survey_month = 8L)
kept <- late_test$links$role == "second" & late_test$links$driver == "precip_winter"
listed <- clim_listed_links(late_test)
check(identical(late_test$links$driver[late_test$links$role == "lead"], "precip_monsoon") && sum(kept) == 1L &&
        isTRUE(late_test$survey$kept) && late_test$tried == 2L &&
        identical(listed, late_test$links[!kept, , drop = FALSE]) && !"precip_winter" %in% listed$driver,
      "SRER late-summer card: monsoon rain leads, winter rain is counted, and the details table leaves the winter row out")
kn <- clim_kept_note(late_test)
check(identical(kn, paste("October to March rain is counted too but not listed: it is stated for a spring survey,",
                          "and NEON's yearly survey here is usually in August.")),
      "the kept-row sentence: got '%s'", kn %||% "NULL")
late_lines <- climate_card_lines(late_test, "Species per quadrat", "plant species", up = "was higher", down = "was lower")
check(identical(late_lines$tier, late_test$links$tier[late_test$links$role == "lead"]) &&
        (!late_lines$tier %in% c("suggestive", "opposite", "supported") ||
           grepl("when both seasonal drivers on this card are counted.", late_lines$caveat, fixed = TRUE)),
      "SRER late-summer card: the caveat does not count both seasonal drivers: '%s'", late_lines$caveat %||% "")
spring_test <- climate_driver_test(CLIM, "SRER", "plant_richness_m2", clim_feed("SRER"), explore = CLIM_EXPLORE,
                                   nperm = 300L, survey_month = 4L)
check(!any(clim_kept_row(spring_test)) && identical(clim_listed_links(spring_test), spring_test$links) &&
        is.null(clim_kept_note(spring_test)) && is.null(clim_kept_note(konz$test)) &&
        identical(clim_listed_links(konz$test), konz$test$links),
      "a card with no kept row lists every driver it tried")
srv <- readLines("server.R", warn = FALSE)
# One selection step (2026-12-15): the server builds the yearly table once with
# annual_metrics_for() and never calls annual_plant_metrics() itself, and the
# PDF is handed that table, so no yearly surface picks visits on its own.
calls_to <- function(fn, files) {
  out <- list()
  walk <- function(e) {
    if (!is.call(e)) return(invisible())
    if (identical(e[[1]], as.name(fn))) out[[length(out) + 1L]] <<- e
    for (i in seq_along(e)[-1L]) if (!identical(e[[i]], quote(expr = ))) walk(e[[i]])
  }
  for (f in files) for (ex in parse(f, keep.source = FALSE)) walk(ex)
  out
}
report_call <- calls_to("build_diversity_report", "server.R")
check(length(calls_to("annual_metrics_for", "server.R")) == 1L &&
        !length(calls_to("annual_plant_metrics", c("server.R", "R/report_pdf.R"))) &&
        length(report_call) == 1L && identical(report_call[[1]]$pm, quote(annual_pm())) &&
        any(vapply(calls_to("site_effort_table", "R/report_pdf.R"), function(e) identical(e$pm, quote(pm)), logical(1))),
      "server.R must build the yearly table once (annual_metrics_for()) and hand it to the PDF")
check(any(grepl("links <- clim_listed_links(t)", srv, fixed = TRUE)) && !any(grepl("links <- t$links", srv, fixed = TRUE)) &&
        !any(grepl("clim_for_survey|clim_survey_note", srv)),
      "server.R's details table must list clim_listed_links(t), not every link row")
# the details table prints a corrected p in the card's digits (2026-12-05; it had
# two decimals, so SRER's card said 0.036 and its table 0.04): three decimals
# under 0.1, two from 0.1, "under 0.001" below that, blank where there is no p
fp <- clim_fmt_p(c(0.0004, 0.0362, 0.1, 0.817, NA, Inf))
check(identical(fp, c("under 0.001", "0.036", "0.10", "0.82", "", "")),
      "clim_fmt_p: got '%s'", paste(fp, collapse = "', '"))
# the layer's own rule, read from climate_card_lines() (R/climate.R), for every finite p
layer_fmt_p <- local({
  ex <- Filter(function(e) is.call(e) && identical(e[[1]], as.name("<-")) && identical(e[[2]], as.name("fmt_p")),
               as.list(body(climate_card_lines))[-1])
  if (length(ex) == 1L) eval(ex[[1]][[3]]) else NULL
})
check(is.function(layer_fmt_p),
      "climate_card_lines() in R/climate.R no longer defines fmt_p: check the card's p digits and update clim_fmt_p() to match")
p_grid <- c(0, 0.0004, 0.000999, 0.001, 0.0362, 0.0995, 0.0999, 0.1, 0.1004, 0.817, 1, seq(0.0005, 1, by = 0.0005))
check(identical(clim_fmt_p(p_grid), vapply(p_grid, layer_fmt_p, "")),
      "clim_fmt_p() prints p differently from the climate card (fmt_p in climate_card_lines(), R/climate.R)")
check(any(grepl("clim_fmt_p(links$p_adj[i])", srv, fixed = TRUE)) && !any(grepl("fmt_p <- function", srv, fixed = TRUE)),
      "server.R's details table must print the corrected p with clim_fmt_p(), the card's digits")
lp <- label_positions(c(248, 258, 24, 455), c(-3.9, -4.2, -4.2, 23.8))
check(lp[1] != lp[2] && identical(label_positions(10, 3), "top center"),
      "label_positions puts the years of close points on different sides")

# ---- a tab chosen after a load stays chosen (2026-12-05) ---------------------
# A load ends with nav_select("tabs", "overview"), which reaches the browser with
# the rest of that flush. The site's loadDone and the count-up go out from
# session$onFlushed(), after that flush, so the browser hears "ready" only once
# the switch to Overview is applied and a tab picked then is not switched back.
# The hero's count-up no longer marks the site ready on its own. The browser
# check is scripts/check_tab_after_load.mjs.
on_session <- function(f, fn) is.call(f) && identical(f[[1]], as.name("$")) && identical(f[[2]], as.name("session")) &&
  identical(f[[3]], as.name(fn))
sends <- list()
walk_srv <- function(e, flushed) {
  if (!is.call(e)) return(invisible())
  if (on_session(e[[1]], "sendCustomMessage") && length(e) >= 3L && is.character(e[[2]]) &&
      e[[2]] %in% c("loadDone", "countUp"))
    sends[[length(sends) + 1L]] <<- data.frame(msg = e[[2]], site = is.call(e[[3]]) && "site" %in% names(e[[3]]),
                                               flushed = flushed)
  inner <- flushed || on_session(e[[1]], "onFlushed")
  for (i in seq_along(e)[-1L]) if (!identical(e[[i]], quote(expr = ))) walk_srv(e[[i]], inner)
}
for (ex in parse("server.R", keep.source = FALSE)) walk_srv(ex, FALSE)
sends <- do.call(rbind, sends)
after_flush <- sends$flushed[sends$site | sends$msg == "countUp"]
check(length(after_flush) >= 2L && all(after_flush) && any(sends$site) && any(sends$msg == "countUp"),
      "server.R must send the site's loadDone and the count-up from session$onFlushed(), after the flush that switches to Overview")
js <- readLines("www/app.js", warn = FALSE)
done_calls <- grep("smtLoadDone(", js, fixed = TRUE, value = TRUE)
check(length(done_calls) == 2L && sum(grepl("^function smtLoadDone\\(", done_calls)) == 1L &&
        sum(grepl("addCustomMessageHandler(\"loadDone\"", done_calls, fixed = TRUE)) == 1L,
      "www/app.js: only the server's loadDone may call smtLoadDone(); the hero count-up must not mark a site ready")

# ---- the per-year charts keep a steadied width (2026-12-05) ------------------
# sampling_layout() lays out invTrend and envTrend by chart_width(), which moves
# only on a change of 24 px or more, so a scrollbar's 17 px does not redraw them.
# Only the steadying observer reads a width from session$clientData.
width_reads <- grep("clientData", srv, fixed = TRUE, value = TRUE)
width_reads <- width_reads[!grepl("^\\s*#", width_reads)]
check(length(width_reads) == 1L && grepl("session$clientData[[input_name]]", width_reads, fixed = TRUE) &&
        any(grepl("w <- if (!is.null(output_id)) chart_width(output_id) else NULL", srv, fixed = TRUE)),
      "sampling_layout() must read chart_width(); a raw session$clientData width read redraws a chart on every pixel")

# ---- a statistic stays on one line of the page (2026-12-06) -----------------
# Climate layer 2026-12-4's climate_nbsp() puts a no-break space on each side of
# the "=" in "r = " and "p = " and between a number and "°C", so a phone does not
# break a statistic from its value. It goes where a card line becomes HTML: the
# card's setting, driver, caveat and survey-note lines (the held card's setting
# too), the "in context" line and the modal's setting and survey-note lines, and
# the association scan's "permutation p". Not the "Why this driver" line (table
# text, no statistic), not the held card's reason (the app's own wait), and
# nothing written to a file. This check fails on master b505b80.
nbsp_call <- function(e) is.call(e) && identical(e[[1]], as.name("climate_nbsp"))
class_of <- function(e) {
  k <- if (is.null(names(e))) integer() else which(names(e) == "class")
  if (length(k) == 1L && is.character(e[[k]])) e[[k]] else NA_character_
}
uses <- list(); blocks <- list()
walk_nbsp <- function(e, parent = NULL) {
  if (!is.call(e)) return(invisible())
  guard <- is.call(parent) && identical(parent[[1]], as.name("is.null"))
  key <- if (identical(e[[1]], as.name("$")) && identical(e[[2]], as.name("ln")) &&
             as.character(e[[3]]) %in% c("setting", "driver", "caveat")) as.character(e[[3]])
         else if (identical(e[[1]], as.name("survey_note")) && length(e) == 1L) "survey_note"
         else if (identical(e[[1]], as.name("sprintf")) && is.character(e[[2]]) &&
                  grepl("permutation <b>p = ", e[[2]], fixed = TRUE)) "permutation_p"
         else NULL
  if (!is.null(key) && !guard) uses[[length(uses) + 1L]] <<- data.frame(key = key, wrapped = nbsp_call(parent))
  cls <- class_of(e)
  if (!is.na(cls) && (startsWith(cls, "ec-clim-line") || identical(cls, "clim-context"))) {
    nm <- names(e); if (is.null(nm)) nm <- rep("", length(e))
    body <- as.list(e)[-1L][!nzchar(nm[-1L])]
    blocks[[length(blocks) + 1L]] <<- data.frame(
      class = cls, hold = length(body) == 1L && identical(body[[1]], as.name("h")),
      wrapped = length(body) > 0L && all(vapply(body, nbsp_call, logical(1))))
  }
  for (i in seq_along(e)[-1L]) if (!identical(e[[i]], quote(expr = ))) walk_nbsp(e[[i]], e)
}
for (ex in parse("server.R", keep.source = FALSE)) walk_nbsp(ex)
uses <- do.call(rbind, uses); blocks <- do.call(rbind, blocks)
want <- c(setting = 3L, driver = 1L, caveat = 1L, survey_note = 2L, permutation_p = 1L)
got <- if (is.null(uses)) integer(5) else as.integer(table(factor(uses$key, names(want))))
check(!is.null(uses) && all(uses$wrapped) && identical(got, unname(want)),
      "server.R: every card line, the modal's setting and survey-note lines and the permutation p must pass through climate_nbsp() (found %s)",
      paste(sprintf("%s %d", names(want), got), collapse = ", "))
check(!is.null(blocks) && sum(blocks$class == "clim-context") == 1L && sum(blocks$hold) == 1L &&
        all(blocks$wrapped[!blocks$hold]) && !any(blocks$wrapped[blocks$hold]) &&
        sum(startsWith(blocks$class, "ec-clim-line")) == 6L,
      "server.R: each ec-clim-line div but the held card's reason, and the \"in context\" paragraph, carry their text through climate_nbsp()")
# The scan caveat's "the circular-shift p (0.38)": climate_nbsp() binds a sign
# beside r and p (2026-12-15 adds <, >, <= and >=), not a bracket, so at 375 px a
# phone put "p" and "(0.38)" on two lines (SRER, JORN and DSNY on master fd8d747).
# The format string carries a no-break space; no page format may print an r or p
# then a plain space and a bracketed value. This check fails on master fd8d747.
fmts <- character()
walk_fmt <- function(e) {
  if (!is.call(e)) return(invisible())
  if (identical(e[[1]], as.name("sprintf")) && length(e) >= 2L && is.character(e[[2]])) fmts <<- c(fmts, e[[2]])
  for (i in seq_along(e)[-1L]) if (!identical(e[[i]], quote(expr = ))) walk_fmt(e[[i]])
}
for (ex in parse("server.R", keep.source = FALSE)) walk_fmt(ex)
check(!any(grepl("(^|[^[:alnum:]_.])[rp] \\(%", fmts)) &&
        any(grepl("the circular-shift p&nbsp;(%.2f)", fmts, fixed = TRUE)),
      "server.R: the scan caveat must print \"p&nbsp;(%%.2f)\", so its p stays on one line with the value")

# ---- keyboard focus returns to the control that opened a dialog (2026-12-09) ----
# Shiny opens every dialog from the server, so Bootstrap never learns which
# control opened it, and focus fell to <body> on close. www/dialog-focus.js is
# the suite's shared block (the same bytes in every app; change it in all of
# them at once). It does nothing without jQuery, so the page must load it after
# jQuery and Bootstrap. This check fails on master 3f1ba0c. The browser check is
# ci/phone.mjs, with the openers in ci/app.conf (DIALOG_OPENERS).
srcs <- regmatches(full, gregexpr('<script[^>]*src="[^"]+"', full))[[1]]
srcs <- sub('.*src="([^"?]+).*', "\\1", srcs)
first_at <- function(pattern) { i <- grep(pattern, srcs); if (length(i)) i[1] else NA_integer_ }
at_dialog <- first_at("^dialog-focus\\.js$")
at_jquery <- first_at("^jquery[^/]*/jquery")
at_bootstrap <- first_at("^bootstrap[^/]*/bootstrap")
check(file.exists("www/dialog-focus.js") && !is.na(at_dialog) && !is.na(at_jquery) && !is.na(at_bootstrap) &&
        at_dialog > at_jquery && at_dialog > at_bootstrap,
      "ui.R must load www/dialog-focus.js (the shared dialog focus block) after jQuery and Bootstrap")

# ---- the compare dialog's site picker keeps its name after a pick (2026-12-09) ----
# The picker had no label, so its only name was the prompt "Pick a site to
# compare…", which goes once a site is picked. Its label names it for assistive
# technology and is not drawn (visually-hidden); selectize points the label at
# the combobox. The picker is built inside an observer, so the call is read from
# server.R and rendered here. This check fails on master 3f1ba0c. The browser
# check, which reads the name Chrome computes, is scripts/check_compare_picker_name.mjs.
picker_call <- NULL
find_picker <- function(e, parent = NULL) {
  if (!is.call(e) || !is.null(picker_call)) return(invisible())
  if (identical(e[[1]], as.name("selectInput")) && length(e) >= 2L && identical(e[[2]], "compareSite2")) {
    wrapped <- is.call(parent) && any(grepl("tagAppendAttributes", deparse(parent[[1]]), fixed = TRUE))
    picker_call <<- if (wrapped) parent else e
    return(invisible())
  }
  for (i in seq_along(e)[-1L]) if (!identical(e[[i]], quote(expr = ))) find_picker(e[[i]], e)
}
for (ex in parse("server.R", keep.source = FALSE)) find_picker(ex)
check(!is.null(picker_call), "server.R: no selectInput(\"compareSite2\", ...) found")
picker_html <- as.character(eval(picker_call, list(ch = c("JORN, Jornada Experimental Range" = "JORN")), globalenv()))
picker_label <- regmatches(picker_html, regexpr('<label[^>]*for="compareSite2"[^>]*>[^<]*</label>', picker_html))
check(length(picker_label) == 1L && grepl(">Site to compare with</label>", picker_label, fixed = TRUE) &&
        grepl('class="[^"]*\\bvisually-hidden\\b', picker_label, perl = TRUE) &&
        !grepl("shiny-label-null", picker_label, fixed = TRUE),
      "server.R: the compare picker (compareSite2) needs the label \"Site to compare with\", visually hidden, so it keeps a name after a site is picked (got %s)",
      if (length(picker_label)) picker_label else "no label")

cat("ui-contract fixtures: PASS\n")
