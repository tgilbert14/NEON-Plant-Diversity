# Build–Test Handoff

This is the release boundary for Plant Diversity. A local success, a green deployment log, and a healthy public app are three different receipts; release requires all three.

## 2026-12-16 00:53 UTC - [Claude] the late-summer survey at monsoon-desert sites (branch `feat/season-by-month`)

- Rule (plant specialist's ruling, accepted by the lead, 2026-12-15): at monsoon-desert sites (the climate layer's own
  setting; JORN and SRER today) every yearly series uses the late-summer survey. A visit belongs to a season by its
  survey month in the bundle's effort table (January to June spring, July to December late summer); a plot-year with
  two late-summer visits keeps the season's usual bout (2 at both sites), never both; a plot-year without one is left
  out; a bundle without the effort table keeps the fixed bout and says so. Everywhere else nothing changes (OAES keeps
  bout 2). `annual_survey_rule()` in `R/plant_helpers.R` is the one selection step and `annual_metrics_for()` the one
  call: the feed, the climate card, the trends, the effort table, the PDF (now handed the app's table), the exports and
  the notes read it. `snapshot_by_plot_year()` stops if a rule ever lists two visits for one plot-year.
- Feed: `Rscript --vanilla scripts/build_annual_signals.R` (now loads `data/climate.rds` for the settings and stops
  without it) on the committed bundles. `data/annual_signals.rds` md5 `5b34f20e…` to `aab2af97…`; nothing else under
  `data/` changed. 876 rows before and after; 38 rows change, all at JORN (20) and SRER (18); 44 sites unchanged.
  JORN 2016 to 2024 values move, 2024 turns thin (10 plots); SRER 2024 goes 16 to 18 plots, 4.3646 to 5.1944 species
  per quadrat, effort 92 to 104, no longer thin; their notes name the late-summer survey. `survey_month` JORN 4 to 9,
  SRER stays 8. The `thin_rule` and `signals` attributes name the late-summer survey.
- Cards (2000 permutations, the app's own): JORN monsoon rain n 8, r +0.37, p 0.355 (printed 0.35), winter rain n 8,
  r −0.32, p 0.470; JORN introduced cover states no driver. SRER n 9, r +0.78, p 0.013, 0.023 across both drivers,
  suggestive. Merging SRER's two twice-visited plots would give 5.6204, r 0.770, p 0.016 (measured). SRER's trend
  panel goes from 24 to 18 plots now that 2024 is in the trend.
- Tests: `scripts/test_science_contracts.R` (a twice-visited plot-year, the August bout-1 and April visits, the
  two-visit guard, the fallback, the layer's monsoon-desert sites, SRER, JORN, the committed feed) and
  `scripts/test_ui_contracts.R` (the JORN and SRER cards, JORN's introduced-cover card, the server's one call and the
  PDF's table). Each new check was run on its own against master `fd8d747` and fails there.
- Browser (Playwright Chromium, local app, `PDE_LIVE=0`): JORN, SRER and OAES at 390 and 1440 px read the new captions,
  cards and "How this site was sampled"; OAES still reads "bout 2 only"; no horizontal overflow; no console error. The
  JORN PDF reads "Plots surveyed a year, 1 m², late-summer survey only: 2014 1* · 2015 19 · … · 2024 10*".

## 2026-12-16 00:29 UTC - [Claude] shared climate layer 2026-12-15 (no-break signs), the scan caveat's p on one line (branch `feat/season-by-month`)

- Scope: from master `fd8d747`. `R/climate.R` (md5 `846fe21e1f6d1747f0d8a24e6c3075b3`, 81990 bytes) and
  `scripts/test_climate.R` (md5 `7d518b0a49ecb30d2ce8183a36164d7d`) copied byte for byte from the 2026-12-15 layer
  release. `climate_nbsp()` now also binds <, >, ≤, ≥ and their HTML names beside r and p. The layer's version line
  stays 2026-12-4 and no number changes. `node ci/manifest.mjs fix` rewrote `manifest.json` and
  `www/runtime-receipt.txt`. `Rscript --vanilla scripts/test_climate.R`: all 91 checks pass, 6 skipped in an app copy.
- Phone line breaks, measured in Playwright Chromium against a local app (`PDE_LIVE=0`) at SRER, JORN and DSNY at 320,
  375 and 390 px, opening both climate cards, both detail dialogs and the environment tab's notes: on master 3 of 60
  statistics split across two lines, all of them the association scan's "the circular-shift p (0.38)" at 375 px
  (`output$envCaveat`); with the new layer alone, the same 3; after the fix, 0. A sweep from 320 to 440 px in 2 px
  steps found the same caveat split at every width from 358 to 376 px on master and nothing on this branch. No card,
  dialog or "16 °C" value split on master either.
- Fix: `climate_nbsp()` binds a sign beside r and p, not a bracket, so the caveat's format string carries the no-break
  space itself (`p&nbsp;(%.2f)`). Page only: the caveat is not copied, exported or set in the PDF. The new check in
  `scripts/test_ui_contracts.R` fails on master `fd8d747` (server.R from master in a scratch copy:
  "the scan caveat must print \"p&nbsp;(%.2f)\"") and passes here.
- `BOOT_PORT=8612 bash ci/local.sh`: all local checks passed (phone session, 163 manifest files).

## 2026-12-09 19:45 UTC - [Claude] keyboard focus returns to a dialog's opener; the compare picker keeps its name (branch `a11y/dialog-focus`)

- Dialog focus: `www/dialog-focus.js` is the suite's shared block, version 4, copied byte for byte (md5
  `8f62d373fa194fc91c31a124a2ef33ed`, 3865 bytes), loaded in `ui.R` right after `pincards.js` with the same
  `asset_url()` cache-buster, after jQuery and Bootstrap. A click or tap on a chart bar does not count the control
  that still holds focus as the opener, so closing the Hill profile's dialog no longer scrolls the page away. It also
  puts the page's scroll back after a dialog replaced by a dialog; PD has no dialog that opens from a dialog. The
  phone session checks it: `ci/phone.mjs` (template version 2, md5 `e36cabf38645d40ddc859727a9320336`) and
  `ci/README.md` (md5 `c436f91815cd881c7283105026b12142`) are the suite template, and `DIALOG_OPENERS` in
  `ci/app.conf` names `#help`, `#compareBtn` and `#climDetailRich`.
- Compare picker: `selectInput("compareSite2")` in `server.R` takes the label "Site to compare with", with
  Bootstrap's `visually-hidden` class on the `<label>` itself, so Chrome names the combobox on open, after a pick and
  after Backspace (empty in all three on master in Playwright Chromium 151); the dialog's pixels are unchanged at
  1440 and 390 px. The browser check is `scripts/check_compare_picker_name.mjs`, run against a running app.

## 2026-12-06 18:43 UTC - [Claude] shared climate layer 2026-12-4, card statistics on one line, the CI template (branch `layer/2026-12-4`)

- Scope: from master `b505b80`. `R/climate.R`, `data/driver_priors.csv` and `scripts/test_climate.R` copied from the
  2026-12-4 release (md5 `e30e92d5…`, `97cccfda…`, `14b198e3…`, each equal to the release table); `data/climate.rds`
  unchanged (`7996ccc3…`). Wording only: no plant card line changes. The version pin in `scripts/test_ui_contracts.R`
  (the check at 163 to 165) moves to 2026-12-4; with the new layer and the old pin that check fails, as the release
  notes say. The climate test passes 90 checks with 6 skipped, and `climate_ci_check()` passes.
- One line per statistic: `server.R` passes both cards' setting, driver and caveat lines, the held card's setting line,
  the survey note on the card and in the modal, the "in context" line and the modal's setting line through
  `climate_nbsp()`, and the association scan's "permutation p" (`output$envCorrNote`, page only). Not the "Why this
  driver" line (table text) and not the held card's reason (the app's own wait). `scripts/test_ui_contracts.R` gains
  two checks; both fail with master's `server.R` beside this branch's layer and test, and one-line mutations of this
  branch fail them one at a time (the "in context" line unwrapped; the permutation p unwrapped; the held card's
  reason wrapped).
- Before and after: Playwright 1.62.1 Chromium, a `git archive` of master against this branch, `PDE_LIVE=0`, no NEON
  token, outside HTTP refused. Each statistic's text, from its letter to the end of its value, as a DOM Range;
  `getClientRects()` tops more than 2 px apart are separate lines.
  - 375 and 1440 px, SRER and JORN (r and p on the richness card, and on JORN's introduced-share card) and DSNY (16 °C;
    cards and modals), 22 statistics: 0 split on master, 0 on the branch.
  - The same cards at every width from 320 to 440 px, step 2, 549 statistic-widths: master 89 split at 45 widths (61 on
    the richness card, 28 on the introduced-share card), branch 0.
  - The permutation p at SRER, JORN, HARV, KONZ, CPER and ONAQ, 375 and 1440 px and the sweep: 0 split on either (the
    short `ec-meta` span moves to a new line whole); the branch serves U+00A0 on each side of its "=".
  - No console error in any run.
- CI template: synced from TG-Data-Apps `990deec` with `neon-ci-sync.mjs --write`; the 15 shared files equal the
  template byte for byte. `ci/setter-priority.allow` holds no entry; the scan reads "setters ok: 26 observers in 14 R
  files". `ci/app.conf` gains `PHONE_SITES="SRER HARV"`, `PHONE_PICKER="map #picker-map"` and `PHONE_ENV="PDE_LIVE=0"`.
- Local PASS: `BOOT_PORT=8871 bash ci/local.sh` exit 0 with Playwright (109 s; "phone ok: ?site=SRER, then HARV
  through the picker, at 390 px ... no update refused"), and `NODE_PATH=/nonexistent BOOT_PORT=8891 bash ci/local.sh`
  exit 0 with one skip line (102 s). `node ci/manifest.mjs fix`: runtime receipt `sha256:5fcc142e…` to
  `sha256:dba8c1fe…`; cover receipt unchanged.
- Not verified: WebKit and Firefox; the deployed app (after the merge, `live` on the merge commit). Left in place, as
  the brief asked: the 2026-12-3 mentions in `R/ui_helpers.R:295` and `README.md:163` (comments and docs).

## 2026-12-06 04:40 UTC - [Claude] a tab chosen at ready stays chosen, steadied chart widths, the table's p digits (branch `fix/tab-switch-and-width`)

- Scope: the three residual risks of the entry below. (1) `ingest()` in `server.R` sends the count-up and the
  site's `loadDone` from `session$onFlushed(once = TRUE)`, after the flush that carries
  `nav_select("tabs", "overview")` and the sidebar updates, and `animateCount()` in `www/app.js` no longer calls
  `smtLoadDone()`: it rendered partway through that flush and said ready too. Shiny's browser side handles messages
  in order, so "ready" now arrives after the switch to Overview is applied. The paths that load nothing still send
  their bare `loadDone` at once. (2) `sampling_layout()` reads `chart_width()`, the Small Mammal Tracker steadied
  width (its PR #111): an observer per chart at priority 100 keeps the width and moves it only on a change of 24 px
  or more, and a hidden chart keeps its last width. (3) The details table prints a corrected p with `clim_fmt_p()`
  (`R/ui_helpers.R`), the card's rule: three decimals under 0.1, two from 0.1, "under 0.001" below that.
  `scripts/check_tab_after_load.mjs` is new. `scripts/test_ui_contracts.R` gains five checks (the p rule against the
  layer's own `fmt_p` on 2,011 values, the table's call, the ready messages inside `session$onFlushed()`, the one
  `smtLoadDone()` caller, the one width read); each fails on master.
- Before and after: Playwright 1.62.1 Chromium against the local app on port 7413, master from a `git archive` of
  `03bffe5`. No console error in any run on either.
  - Tab check (`NODE_PATH="$(npm root -g)" node scripts/check_tab_after_load.mjs`: clicks Diversity in the observer
    that sees `data-site-ready="true"`, reads the tabs input and the open pane 2 s later; SRER, JORN, MOAB, HARV and
    KONZ; three runs): master 15 of 15 switched back to Overview, branch 15 of 15 kept Diversity. The check's first
    version found no open pane for a tab inside the Explore menu (a menu's panes carry the menu's own tabsetid); it
    follows each link to its pane since `a840794`, and the runs above are with that version.
  - Warm switch in one session (SRER, JORN, MOAB, HARV, KONZ, SRER through `pickSite`, the click on "<SITE> ready"):
    master 5 of 5 switched back, branch 0 of 5.
  - Load order, cold, 1440 and 390 px, 10 loads: master marked the site ready and hid the overlay 390 to 460 ms before
    the hero band existed at 10 of 10; the branch does both 11 to 30 ms after it at 10 of 10. The hero arrives as
    before (median 895 ms master, 871 ms branch). The count-ups reach their targets (4 of 4), focus moves to
    `#main-content` and `?site=` is kept at every load on both.
  - `invTrend` and `envTrend`, first show and then four 17 px width changes (1324 and 1307 px at 1440, 274 and 257 px
    at 390), 10 loads: 20 first-show draws on both; redraws master 80 (4 per chart per load), branch 0. A resize from
    1324 to 984 px and back still redraws once each way (SRER, KONZ).
  - Richness details table against the card: master SRER 0.04 against 0.036, JORN 0.06 against 0.056, MOAB 0.04
    against 0.043; branch 0.036, 0.056 and 0.043 in both. The modal screenshots stay outside the repository, in the
    local workspace's `shots/drivers-v3/plant-diversity/tabs-followup/`.
- Local PASS: `BOOT_PORT=7413 bash ci/local.sh` exit 0 (R 4.5.2, macOS 27.2.1 arm64). `node ci/manifest.mjs fix`:
  runtime receipt `sha256:5fcc142e…`; cover receipt unchanged (`sha256:204b5128…`).
- Not verified: WebKit and Firefox; the deployed app (after the merge, `live` on the merge commit); the package half
  of the manifest check, which only CI runs.
- Residual risk: the site is called ready later than before (median 897 ms against 444 ms on master), no later than
  the hero it announces. `smtLoadStart()` leaves `data-site-ready="true"` during a warm load, so a script waiting on
  that attribute after a switch reads the previous site; the status text ("<SITE> ready") marks a warm load. The tab
  check needs a running app and Playwright, and no CI job runs it.
- Next: the lead reviews; after the merge, `live` on the merge commit; the lead decides whether the tab check joins
  a CI job.

## 2026-12-06 03:40 UTC - [Claude] shared climate layer 2026-12-3 and the receipt fixes (branch `drivers/2026-12-3`)

- Scope: `R/climate.R`, `data/driver_priors.csv` and `scripts/test_climate.R` copied byte for byte from the suite
  release 2026-12-3 (md5 `bb8fc3a7…`, `1d82047d…`, `bd4ad47a…`; `data/climate.rds` stays `7996ccc3…`). The
  survey-month rule now lives in the layer: the card passes `survey_month` to `climate_driver_test()`, and
  `clim_for_survey()` and `clim_survey_note()` are gone. At SRER the October to March row, whose season ended before
  the August survey, stays as a second driver. It is counted in the card's second p value; the details table never
  lists it or prints its tier, and one sentence under the table says it is counted (lead decision, 2026-12-05). The
  details view's short-record note reads "5 of 6 years so far.", as the card does.
- The candidate review's receipt defects, fixed: the refresh stage copies `data/climate.rds` and
  `data/driver_priors.csv`; `scripts/write_release_receipts.mjs` stops when either is missing and hashes the table;
  the promote step runs `write_release_receipts.mjs --check` against the promoted tree. `scripts/verify_bundle.R`
  requires the per-visit `effort` table with its eight columns in every bundle. Its bundle check (line 109) never
  required `effort`, and the committed bundles pass with and without the new requirement; the gap was the missing
  requirement this file recorded on 2026-12-05. `data/driver_priors.csv` is in `manifest.json` (162 files), the
  exact-manifest check and `ci/app.conf`, and `ci/test.sh` runs `climate_ci_check()`.
- Local PASS: `BOOT_PORT=7413 bash ci/local.sh` exit 0 (R 4.5.2, macOS 27.2.1 arm64). `scripts/test_climate.R`
  86 passed and 5 skipped (the checks that need the release fixtures); `scripts/test_ui_contracts.R` PASS, its
  climate block rewritten against the layer. Runtime receipt `sha256:c371e01f…`; cover receipt unchanged
  (`sha256:204b5128…`).
- Refresh replay, local: the `skip_download` path of `refresh-data.yml` on a `git archive` of the branch built
  twice with identical bytes, the stage held both climate files, `--check` passed on the promoted tree,
  `verify_bundle.R` passed, the release tarball carried both files, and the publisher's `rsync --delete` into a fresh
  copy deleted nothing and left both md5s as released. With either file missing from the stage the receipt writer
  stops; with a bundle that has no `effort` table, `verify_bundle.R` fails.
- Browser: Playwright 1.62.1 Chromium against the local app on port 7413, 1440 and 390 px, SRER, JORN, MOAB, HARV
  and KONZ, and DCFS for the short-record note. Both cards show at every site; their lines equal the layer's text
  computed from the committed bytes; no console error; no horizontal overflow at 390 px. SRER reads "Suggestive,
  not settled: p = 0.019 for this one stated test and 0.036 when both seasonal drivers on this card are counted."
- Against production (served receipt `sha256:99eaa1b4…`, the same as master `6402fbf`, the five sites read in the
  browser): of 92 cards none changes tier, and 85 lines change. 65 cards gain a "Waiting for ..." line, 14 no-link
  cards read "No clear link yet ..." with the smallest r the record could show, two short records read "5 of 6 years
  so far.", "all 2" becomes "both" at JORN and MOAB, SRER's species card prints both p values in lower case, and
  SRER's introduced-share card gives its reason in the layer's words and adds "Waiting for a spring survey."
- Not verified: the refresh workflow on GitHub (no dispatch); the package half of the manifest check, which only CI
  runs; WebKit; export and PDF parity.
- Residual risk: the details table prints the corrected p to two decimals ("0.04") where the card prints three
  ("0.036"), as on master. `sampling_layout()` in `server.R` still reads a chart width from `session$clientData`
  directly. A tab chosen in the moment between "<site> ready" and the server's next flush is switched back to
  Overview: `ingest()` queues `nav_select("tabs", "overview")` for the flush but sends `loadDone` at once (seen in a
  message timeline; on master as well).
- Next: the lead reviews the counted-row sentence and the `effort` requirement; after the merge, `live` on the
  merge commit.

## 2026-12-05 23:07 UTC - [Claude] review of the December candidate `5309cd2` (branch `review/2026-12-candidate`)

- Scope: the human review the `check` gate requires before candidate `5309cd2` (refresh run `47556769286`,
  query through 2026-11-30) can merge; its PR #35 failed only that gate. The branch is the candidate commit
  unchanged plus this review: the fifteen review surfaces, `docs/project-status.md` and a corrected runtime
  receipt. No data file was edited.
- Measured against master `9fa6709` from the committed bytes (R 4.5.2, macOS arm64, read-only): every site's
  `occ` and `ground` tables are `identical()` to master's at 46 of 46 (1,369,471 and 451,058 rows, 1,574 plots,
  5,840 species-level names). `scripts/review_refresh_rows.R` (no expected changed site) and
  `scripts/review_refresh_candidate.R` pass, with every network total and per-site delta 0. Site-index values
  are identical; only its six receipt attributes moved. Each bundle gains `effort` (32,202 rows, no invariant
  failure, an effort row for each of the 12,323 occurrence plot-year-bouts at 1 m²), and
  `data/annual_signals.rds` keeps its 876 rows and fills `survey_month` at 46 of 46; an independent recompute
  agrees at every site.
- Climate card, recomputed with the app's own functions (`clim_for_survey()`, `climate_driver_test()`,
  `climate_card_lines()`) and read in Chromium against the local app on port 7431 (Playwright 1.62.1, no
  console error): SRER, usual survey month August, July to September rain, r = +0.78, n = 8 (2016 to 2023),
  p = 0.019, suggestive. JORN, April, October to March rain, r = +0.74, n = 9 (2015 to 2024), p = 0.028 and
  0.056 over the card's two seasonal drivers, suggestive. Production shows the hold at both sites.
- Runtime receipt: the bot commit's `www/runtime-receipt.txt` (`sha256:ab5bb6f9…`) does not match the
  candidate's own files. The refresh hashes a staging directory with no `data/climate.rds` (`refresh-data.yml`,
  the `cp -R data/env data/expected data/authority` line; the file arrived with PR #33), and
  `scripts/write_release_receipts.mjs` does not require it. Dropping that one file from the candidate's 162-file
  inventory reproduces the bot's value, and the same recomputation on master reproduces master's committed
  receipt. `node ci/manifest.mjs fix` wrote `sha256:99eaa1b4…` and the one `manifest.json` checksum. PR #35 never
  reached this check because the review gate stops `ci/test.sh` first. The workflow fix is left to the owner.
- Cover: the `docs/index.html` footer now reads "requested through November 30, 2026; the records currently end
  in 2024" (cover receipt `sha256:204b5128…`). The social card SVG and `og-image.png` are unchanged on purpose:
  both facts the card states (RELEASE-2026, records through 2024) hold for this candidate, and a new image with
  no changed fact would be an empty change. The review gate stays red on those two paths until the lead decides.
- Local PASS: `BOOT_PORT=7431 bash ci/local.sh` exit 0 (actionlint 1.7.12; 17 shell and JavaScript files and
  40 R files parse; handler and cover checks; science, portability, UI and 28 climate checks; search index and
  annual signals equal a rebuild; both receipts; `verify_bundle.R`; offline source with 46 sites; boot; 161
  manifest files). By hand, `git diff --quiet origin/master HEAD -- <path>` finds 13 of the 15 review paths
  changed; the two unchanged are the SVG and the PNG.
- Not verified: export and PDF parity on the candidate; WebKit and 375 px; the scheduled run `47524657662`'s
  failure, whose log is truncated (the cause is taken from commit `532019b`); the package half of the manifest
  check, which only CI runs.
- Residual risk: `scripts/verify_bundle.R` does not require the `effort` table, so a later refresh without it
  would pass and return the monsoon-desert cards to the hold. `data/driver_priors.csv`, which the card reads, is
  not in the runtime receipt. The SRER caveat prints "P = 0.019" with a capital P.
- Next, the lead's calls: the two art paths, and which PR carries the candidate. After the merge, `live` on the
  merge commit and the deployed SHA recorded here.

## 2026-12-05 - [Claude] suite `check` and `live` workflows (branch `ci/check-live`)

- `ci.yml` and `post-deploy.yml` are replaced by the suite's `check.yml` (job `check`) and `live.yml` (job
  `live`); the app's part is `ci/app.conf`, `ci/packages.txt`, `ci/test.sh` and `ci/live.sh`.
  `refresh-data.yml` is unchanged. No published file, data file or `manifest.json` changed.
- The manifest is checked in two parts: file checksums against the files (`node ci/manifest.mjs fix`, no
  R), and package names, versions and sources against a CI rebuild, ignoring build stamps. The four-file
  release-byte promotion from a CI artifact is retired.
- The search index is now compared with a rebuild as an R object, not by bytes. On macOS a rebuild of the
  committed bundles gives different bytes (`identical` FALSE) but `all.equal` TRUE.
- Kept in `ci/test.sh`: the refresh-review surface gate (pull requests only), the handler and cover checks,
  the four contract tests, `write_release_receipts.mjs --check`, `verify_bundle.R` and the offline source
  with 46 bundles. The weekly Monday production smoke is gone with `post-deploy.yml`.

## 2026-12-05 01:13 UTC - [Claude] polish pass: tested, fixed, simplified (branch `polish/2026-12-cleanup`)

- Scope: the December polish brief (prove it works, fix what is broken, check the refresh loop, simplify,
  polish) plus a README walkthrough and repo hygiene. The branch starts at PR #26's head `bd2a391` and merges
  after it.
- Known faults on master `d2b9f56`: no page `<title>` or `lang` (the browser tab showed the Connect UUID),
  `keepInView = TRUE` on the picker popup, and em dashes in the cover `<title>` and in UI strings. PR #26 fixes
  all three. On this branch the UI contract test checks the served `<title>` and `lang`, and no em dash is left
  in a shipped string.
- Fixes on this branch:
  - Loading and navigation: the loaded site opens on its hero and first chart (`3e506bc`, `6a115c4`); the tab
    menu closes after a switch made from code, and a hero tile tap shows its tab (`f97988f`); the scope chips
    render while their tab is hidden, because Shiny 1.14 left an empty inline output unrendered until it
    scrolled into view (`0e6888c`).
  - Copy and labels: the search prompt, the NEON notice colon, sentence case and m² units (`3975555`);
    sentences with mixed markup stay in one flex item (`331e4b6`); units stay lower case in upper-cased tile
    labels and habitat classes read as words (`5207701`); the hero shows "9.6%" (`e6ac688`); "4 context
    series", not "seriess" (`5cdcfcf`).
  - Charts and map: design-break and association labels no longer overlap (`f117421`, `4cc29be`); species and
    ground-cover labels fit a phone (`b5b8ae7`); one legend swatch when every plot shares a value (`6e914b5`);
    the Esri basemap credits use a middot instead of an em dash, and R expands the leaflet-providers
    `{attribution.X}` placeholders (`5b890d3`).
  - Console: the SweetAlert2 toast option it rejected is gone (`310ca68`).
  - Shared chrome, edited in place: three small faults in `www/styles.css` (`b9237b7`).
  - Environment tab: an empty context scan now says why. The plant signal is the same every year (0%
    introduced cover at BARR, BONA, DEJU, GRSM, HEAL, NIWO and TEAK), no context series has six complete
    matching years (8 to 12 sites per plant signal), or the matched years do not vary (% introduced at OSBS).
    A series picked in the menu draws its raw history even then (`c552eae`), and the two empty context CSVs
    carry the same reason in their `note` column (`2f0312d`). The scan, its six-year floor and the
    permutation null are unchanged.
  - Refresh: the publisher writes a `::warning::` and a step-summary line when it replaces a waiting
    candidate on `automation/plant-diversity-data-refresh` (`00281ef`).
  - CI repositories, per the suite ruling of 2026-12-04 (`2f0dba0`): `setup-r` listed the live CRAN mirror
    beside the dated Posit snapshot, so pak took the newest version of any unpinned package (shiny 1.15.0
    since 2026-11-20). The CI and refresh-build lanes now set `cran:` to the same 2026-07-15 snapshot as
    RSPM, and their cache keys roll to v4. 89 of the manifest's 91 package versions equal that snapshot's;
    the other two are lattice, which ships with R, and terra 1.8-50 from its pinned archive URL. The R 4.1.1
    fetch lane keeps the live entry for now: the 2024-12-31 snapshot alone gives neonUtilities 2.4.3, below
    the 4.0.1 auth floor, and the 2026-07-15 snapshot alone needs R 4.2 or later for duckdb and duckdbfs.
    Making that lane dated needs a full refresh run to prove it, which is the lead's call.
  - Fetch lane, 2026-12-05: the scheduled refresh failed at the token floor. The R 4.1.1 package cache had
    expired and a fresh resolve gave neonUtilities 2.4.3, since 4.x cannot install on R 4.1.1. The fetch
    job now runs on R 4.5.2 with the 2026-07-15 snapshot, the same lane the other suite apps fetch on. The
    first dispatched run after this change is the proof run for the Arrow-to-base raw boundary.
- Removed, each with zero references by grep and a clean gate run and walk afterwards: `tier_badge()`
  (`6a18951`), the one-time `scripts/fix_bundles_altrep.R` (`9011a78`), the finished June
  `docs/_parity_plan.md`, which also held a local path (`3c9fee0`), and `data-sample/env_demo.csv`, a synthetic
  JORN demo outside the manifest (`21d55c4`).
- Docs: the README follows the Small Mammal model, with a seven-step walkthrough and twelve screenshots in
  `assets/`, each under 400 KB (`da8a30e`, `56504c1`); em dashes and a local path are gone from the docs
  touched (`3c9fee0`).
- Local PASS (R 4.5.2, macOS arm64; shiny 1.14.0, bslib 0.12.0, plotly 4.12.1, where the manifest pins bslib
  0.11.0 and plotly 4.12.0): parse, `test_science_contracts.R`, `test_ui_contracts.R` (fixtures added for the
  new helpers), `test_build_script_portability.R`, `test_raw_portability.R`, the handler check,
  `check_cover.mjs`, `node --check` on both scripts, the offline app source and `git diff --check`.
  `verify_bundle.R` failed only on the manifest checksums of the edited files until the release bytes were
  promoted from CI; on the promoted bytes it passes, and so does `write_release_receipts.mjs --check`.
- Release bytes (`ec0d97d`): CI run `47462698025` at `e2a0c05` passed every gate and failed only at "Require
  committed release bytes". Its artifact `plant-diversity-release-candidate-e2a0c058d97b3ad6bd68b05be8495a7396bfd975`
  was promoted byte for byte. `manifest.json` changes only in the checksums of the nine edited runtime files
  and the runtime receipt, in glue's `Built` stamp (Posit rebuilt that binary in the snapshot on 2026-12-01)
  and in pak install metadata for plotly at the same 4.12.0. No package version changed: R 4.5.2, 91
  packages, shiny 1.14.0, bslib 0.11.0, plotly 4.12.0, terra 1.8-50, no neonUtilities.
  `data/search_index.rds` and `docs/cover-receipt.txt` are unchanged. Runtime receipt
  `sha256:33f9e0e08be37fd023c7a633422984608aa0e88afc37ca86c016420126ad4ea7`; cover receipt
  `sha256:83cb694f36278736d9200a2fdfaf4e8043b7f7ea5ef476582ac910895dcdfb40`.
- Browser walk (Playwright 1.62.1, Chromium, the local app on port 7411, at the last code commit `2f0312d`):
  SRER, STER and the sparse BARR, ten tabs each at 1440 and 375 px, 60 tab visits. No console error, no failed
  request except 8 aborted tile loads at 375 px, no element wider than the viewport, no 0-width widget.
  Picker contract B passed (HARV picked on the map: state MA, site HARV, `?site=HARV`). Eleven downloads per
  width are non-empty: the all-data ZIP (625,637 bytes, 13 entries), the PDF report (51,963 bytes), eight CSV
  exports and the species-area PNG, which decodes. Slowest tab: Native vs invasive at SRER, 2.0 to 2.6 s over
  three timed loads. The environment empty states and both context CSVs were read at BARR, BART, OSBS and
  SRER.
- Refresh loop: the scheduled runs on 2026-10-31 and 2026-11-07, 14, 21 and 28 all succeeded. Only 11-07 fell
  in the first week; it pushed candidate `33ece13` (52 files, provenance only, no row or metric change, built
  before the release pin). Master's workflow has no tracking-issue job, so nothing announced it; PR #26 adds
  the issue, the release watch and a no-op on unchanged content. Verdict: do not merge `33ece13`; PR #26's
  RELEASE-2026 candidate supersedes it.
- Not verified: WebKit; the live app after merge (Connect still serves master `d2b9f56`); the pinned bslib
  and plotly versions; a screen reader.
- Next: merge PR #26 with a merge commit, then this branch; Connect republishes; post-deploy smoke; record the
  deployed SHA here.

## 2026-10-26 17:47 UTC - [Claude Opus 5.5] finish pass: audit closeout and RELEASE-2026 candidate (PR #26)

- Scope: every 2026-10-18 audit finding located in this repo (finish ledger key `plant-diversity`), the
  cross-cutting list and the suite rows that name it. Commits: `75049c4` (code, gates, workflows, copy, cover),
  `8e06ab7` (de-duplicate on the retained columns), `587378f` and `486304d` (three first-run pipeline fixes), `c5ec0becef5e64f73cdb893b15ec5e1c7ee41d62`
  (validated data), and these review surfaces. Planned and reviewed on Opus 5.5 at max because Fable was capped;
  workers on Opus 5.5 at medium.
- Data: refresh run `40364543238` (`workflow_dispatch` from `fix/finish-audit-2026-10`, `skip_download=false`,
  builder `486304df47c87068386d306b597a0655351b19fc`) fetched NEON RELEASE-2026 and built twice with identical
  bytes. It passed the validator (independent oracle, release pin, change log, zero exact duplicates, runtime
  receipt, manifest, offline source) and uploaded `plant-diversity-refresh-486304d...`. Its publisher stopped
  at "Only master publishes", by design. The artifact's `data/`, `data-sample/demo.rds`, `www/runtime-receipt.txt`
  and `manifest.json` were promoted byte for byte. Receipt: built `2026-10-26`, query `2013-01` through
  `2026-09-30`, release `RELEASE-2026`, receipt ID `PDE-DP1.10058.001-query-through-2026-09-30-sha256-3e484580d6c3198cb9eff6c1e300a9da31fa18d82c91b31daae450408f19e6bc`, digest `3e484580d6c3198cb9eff6c1e300a9da31fa18d82c91b31daae450408f19e6bc` (equal to the inventory file
  SHA-256), neonUtilities `4.0.2`, change log with 19 entries.
- Failed attempts and cleanup: run `40348600215` at `8e06ab7` fetched cleanly. Its runners hung twice in
  `setup-r` (fetch on attempt 1, build on attempt 2; a plain cancel did not take, force-cancel did), and its third attempt stopped at the content-key
  guard, which rejected the colon in `occ:<SITE>`. A local replay of the remaining validator steps on that
  run's raw artifact (`gh run download`, local bundle, `verify_bundle.R`) showed that the inventory check would
  refuse `data/source` once the change log sat there. Both are fixed in `587378f` with a regression test. Run
  `40359047336` at `587378f` then rejected ABBY and BARR: the citation check looked for the lower-case DOI
  suffix, which NEON's BibTeX carries only in the entry key (the doi field reads `10.48443/9G4S-HQ52`). DOI
  names are case-insensitive; `486304d` compares without case and adds a test. Run `40364543238` itself
  hung in `setup-r` twice more (fetch on attempt 1, build on attempt 2); each was force-cancelled and only
  the unfinished jobs rerun, and attempt 3 built the candidate from attempt 2's raw artifact.
  The scratch worktree was removed.
- Review: `scripts/review_refresh_rows.R` (`PDE_EXPECTED_CHANGED_SITES` empty) PASSED. There is no new or changed
  observation: 44 occurrence and 35 ground families changed only by exact-duplicate removal (5,678 and 921
  rows), under one schema. `scripts/review_refresh_candidate.R` PASSED: rebuilt under one rule, no headline
  moves at any site. Six index introduced-cover values move 0.1 to 0.5 points (GUAN, LAJA, MOAB, SOAP, WOOD,
  YELL) because of the sampled-quadrat denominator. SRER is unchanged at 203 / 33 / 9.6% (Chao2 191.9 from
  157); JORN summed species mean cover goes from 5.68 to 4.15.
- Local PASS (R 4.5.2, macOS): parse, `test_science_contracts.R`, `test_build_script_portability.R`,
  `test_raw_portability.R`, `test_ui_contracts.R`, handler check (6 handlers), `check_cover.mjs`, receipts
  `--check`, offline app source, and `verify_bundle.R` on the promoted bytes. Suite lint is GREEN (0 red,
  0 yellow).
- Browser check, local app on the earlier bundles:
  - title and `lang`;
  - hero aria labels;
  - `?site=` kept and cleared;
  - after a deep link, change site shows 46 markers;
  - popup Explore with no RangeError;
  - QC flag modal and CSV;
  - phone fold at 375x812 and 320;
  - 44 px radios.

  In the pane, the Expected tab stayed "recalculating" until a resize nudge. Live master does the same, so it
  is a harness artifact. The WebKit slab was not re-measured.
- Cover: the footer and the social card name RELEASE-2026. Cover receipt
  `sha256:83cb694f36278736d9200a2fdfaf4e8043b7f7ea5ef476582ac910895dcdfb40`; runtime receipt `sha256:f2c9f1c2240d923a4254f6e0ab120db07fa08510b05314638481bd4507d435c9`.
- Residual risks:
  - Chao2's sampling-unit count still counts quadrats with a species-level record (18 sites differ from the
    sampled count; TEAK 86 of 120), so its (m-1)/m factor moves by at most 0.33%, at most 0.16 species of Chao2.
  - The 60-day schedule rule: the merge re-arms it, and the keepalive job waits for the Ground Beetle trial.
- Driver disposition unchanged: `CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE`. The Atlas reads
  this repo's bundles at the checked-out commit. Its owner was told the measured effect of a rebuild: no
  richness or plot change in 439 site-years; Hill q1 and q2 change in 96 (at most about 2 effective species);
  introduced share changes in 72 (at most 0.86 points).
- Next:
  - exact-head CI on the PR head;
  - Tim merges with a merge commit, not squash;
  - Connect republishes;
  - post-deploy smoke, then desktop plus 390/375/361/360/320 public verification;
  - record the deployed SHA here.

  Owner steps: `CARTO_BASEMAP_KEY`, the master ruleset, auto-delete of head branches.

## 2026-10-21 - [Claude Fable 5.1] production closeout: plant-snapshot-v2 data refresh deployed

- Deployed application SHA: master merge `d39b8d4adc9107d6f86a1698349815189c4ede2a`
  (PR #23, review head `d86377c0de4c1ea59255ac05a2b60d72c3d54afd`, candidate
  `a9fc28f`). Exact-head validator `39551161098` passed on d86377c; Pages
  `39615035539` and post-deploy semantic smoke `39615036337` (`semantic_health`,
  receipt-exact) passed on d39b8d4. Runtime receipt
  `sha256:6ab0fd66418da09494a84e40811029cf1e1b42f95b75c551a5624b9f5e675cbb`;
  cover receipt `sha256:656709bd7746b8cdde4340a7436b31e5402a36a239ad957b4b9afd2c8f7760cb`.
- Public verification (built-in browser, Connect `?site=SRER`): app and site
  ready, hero 203 species (2023 full-grain survey) / 33 plots / 9.6% introduced
  cover (2024 bout 1) / 10 introduced species, event receipt line present,
  overview insight rendered, zero output errors; splash cards now read the
  plant-snapshot-v2 index (SRER 203 · 9.6%, CPER 92 · 0.4%, JORN 66 · 0.2%,
  STER 30 · 99.9%). Widths 390, 375, 361, 360 and 320: no horizontal overflow,
  status pill, four KPI cards, receipt and event lines intact. Pages footer reads
  "through September 30, 2026; retained observations currently end in 2024" and
  serves the rerasterized 922,978-byte og-image.png.
- This closes audit items 3 (P0) and 11 (P1) in production. Documentation-only
  closeout; no manifest, runtime, cover or bundled-data input changes here.
- Open follow-ups: Driver repository evidence register, implication backlog,
  revamp plan and playbook entries (disposition `scientific-contract` +
  `app-local`; Driver `CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE`);
  the fleet's flora.md still certifies the retired per-plot snapshot; the
  per-plot 2 dp cover rounding registered in SCIENCE-CONTRACT.md; the static
  Expected-tab info_pops are not cropland-aware.

## 2026-10-21 - [Claude Fable 5.1] refresh-review surfaces for candidate a9fc28f (PR #23)

- Candidate `a9fc28fdaebd318744dadde341c0cca55a91a899` was published by refresh run
  `39546911504` (`workflow_dispatch`, `skip_download=false`) from master
  `280539c8713c16b6b13d47d5916e0f50a10edd24`. The first dispatch `39542458760`
  built an equivalent candidate but its publisher refused because master moved
  mid-run (PR #22 merge); the stale-base guard worked as designed. Draft PR #23;
  exact-head validator `39549684079` on a9fc28f failed only the refresh-review
  surface gate (fifteen surfaces), which this pass completes.
- Receipt on every bundle and `data/site_index.rds`: built `2026-10-21`, query
  `2013-01` through `2026-09-30`, receipt id
  `PDE-DP1.10058.001-query-through-2026-09-30-sha256-d7e9e0de7d8e624cb4e4f9d6d64b4a41ae58f09ead497ce1307983b797811cc7`,
  raw digest `d7e9e0de...811cc7` (equal to the inventory file SHA-256),
  neonUtilities `4.0.2`, builder `280539c`, `neonRelease=NA`; both indexes declare
  `snapshot_contract = plant-snapshot-v2`. A digest quoted earlier from the refused
  run's environment (`deec2058...`) was wrong and was corrected in PR #23.
- Semantic review: `scripts/review_refresh_rows.R` (now parameterized by
  `PDE_EXPECTED_CHANGED_SITES`, empty here) PASSED: 46/46 occurrence and 46/46
  ground row multisets unchanged, one schema. `scripts/review_refresh_candidate.R`
  was rewritten in base R to the plant-snapshot-v2 contract (it still sources no
  app helper) and PASSED: 46-site identity, one receipt, independent grain-event
  richness/plots and cover-event introduced-cover parity with `site_index`; every
  per-site delta against master under the same rule is zero (1,375,149 occurrence
  rows, 451,979 ground rows, 1,574 plots, 1,047 grain-event plots, 6,603 1 m²
  units, 5,840 species-level names). The oracle surfaced one unregistered
  precision step (per-plot 2 dp rounding before sums, 0.1 point at YELL); it is
  now registered in SCIENCE-CONTRACT.md and held as an app follow-up.
- Cover: social-card footer `NEON DP1.10058.001 · QUERY THROUGH 2026-09-30`,
  rerasterized with Google Chrome 155.0.8059.85 at 1200×630 (inspected: footer
  legible, art unchanged); SVG `5e56b679...`, PNG `c40e274c...` registered in
  `scripts/check_cover.mjs` and IMAGE-PROVENANCE; cover receipt
  `sha256:656709bd7746b8cdde4340a7436b31e5402a36a239ad957b4b9afd2c8f7760cb`;
  runtime receipt unchanged (`sha256:6ab0fd66...`) because no runtime file changed.
- Docs reviewed (Opus worker, lead-checked): README, DEPLOY, PLANT-SOURCE-RECEIPT,
  SCIENCE-CONTRACT, DATA-TAKEAWAYS, EXPERT-REVIEW, DRIVER-KNOWLEDGE-PACKAGE,
  SUITE-LEARNING-HANDOFF, ENVIRONMENT-CONTEXT-RECEIPT, docs/index.html.
- Local PASS (R 4.5.2): parse, science fixtures, cover check, handler check,
  receipts `--check`, `verify_bundle.R` (no legacy site-index warning; exact
  manifest matches because no runtime file changed). Driver disposition unchanged:
  `CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE`.
- Next: exact-head validator on the pushed review head, then Tim merges; after
  Connect republishes, post-deploy semantic smoke and desktop plus
  390/375/361/360/320 public verification; record the deployed SHA here.

## 2026-10-20 - [Claude Fable 5.1] semantic smoke marker after PR #20 (issue #21)

- Post-deploy run `39541330109` (`semantic_health`) reported DOWN for master merge
  `e6f35b58d233c76c913e461eaa167bd30eeb46ce` although the live Connect app answered
  with `appReady`, `siteReady`, "SRER ready", hero present and no output errors:
  `insightReady` never turned true because the smoke matched the literal
  pre-v2 sentence "The site holds", which the plant-snapshot-v2 overview copy
  replaced. Issue #21 was opened by the workflow.
- Verified on the live app (built-in browser, `?site=SRER`): hero 203 species
  (2023 full-grain survey), 33 plots, 9.6% introduced cover (2024 bout 1), event
  receipt line present, overview insight rendered ("... records 203 plant species
  across 33 plots"), zero `.shiny-output-error` nodes, websocket connected. The
  new readiness expression evaluates true on the live page; the old one false.
- Change (scripts only; no runtime byte, receipt or manifest change):
  `scripts/chromedriver_semantic_smoke.py` reads `insightReady` from
  "<n> plant species across <n> plots" (keeping the old phrase for older
  deployments); `scripts/check_custom_message_handlers.mjs` now fails CI if
  `server.R` stops emitting that sentence or the smoke stops matching it (proved
  by a temporary copy mutation). `write_release_receipts.mjs --check` still OK.
- Not run locally: the ChromeDriver smoke itself (no chromedriver on this Mac).
  Post-deploy runs only on push to master, so the receipt-exact smoke re-executes
  when this merges; issue #21 closes with that explanation.

## 2026-10-20 - [Claude Fable 5.1] second release-byte promotion for PR #20

- Validator rerun `39539903313` on `11d572973bb80f8715c552f0a0d0398edf9722be` passed
  every gate and stopped again at the committed-bytes guard because the runtime
  receipt also covers `scripts/verify_bundle.R`, which the previous promotion
  commit changed; the receipt moved, so the manifest (which lists the receipt)
  moved. `data/search_index.rds` and `docs/cover-receipt.txt` were byte-identical.
- Promoted that run's `manifest.json` and `www/runtime-receipt.txt` (now
  `sha256:8a6ad67b14d799879449189e35dceb262d8e77561d5d10b84e8182bf9e1ba9d1`)
  byte-exact; terra 1.8-50, no neonUtilities. No covered file changes in this
  commit, so the next run reaches a fixed point. Local `--check` and
  `verify_bundle.R` PASSED. Lesson: a promotion commit must touch only the four
  release files and docs outside the receipt inventory.

## 2026-10-20 - [Claude Fable 5.1] release-byte promotion for PR #20

- PR #20 head `6add300f2b4e9d330b4231b5a11c055053ee601d` ran validator
  `39196102150`: parse, science, portability, two-build search index, two-build
  manifest, bundle/reference/index verification and offline source all passed; the
  run stopped only at the committed-release-byte equality guard, by design.
- Downloaded artifact `12162870484`
  (`plant-diversity-release-candidate-6add300f...`, digest
  `sha256:bf2ec96aa1bcf7e32ccc79602632f10fe2fa5fcdcc79bdb0ff374fb6788238fc`)
  and promoted its four files byte-exact: `manifest.json` (packages identical to
  the committed manifest, terra 1.8-50, no neonUtilities; only file checksums
  changed), `data/search_index.rds`, `www/runtime-receipt.txt` (now
  `sha256:9362f6d985a48d58eee797ea75fb03faffd62118198ce4dbe9a73f60c2ef7109`),
  `docs/cover-receipt.txt` (unchanged). Nothing hand-edited.
- Local `verify_bundle.R` against the promoted index first failed its new
  search-value check on five taxon-site `mean_cover` values that round 0.01
  apart between macOS and the pinned Linux validator (binary summation noise at
  an .xx5 boundary). The check now tolerates one published rounding unit on
  `mean_cover` only; counts and labels stay exact and the validator's two-build
  byte equality is untouched. Local verifier then PASSED with the registered
  site-index legacy warning. Next: rerun the validator on the amended head.

## 2026-10-18 20:45:00 MST - [Claude Fable 5.1] plant-snapshot-v2 candidate (audit items 3 and 11)

- Scope began from clean exact `origin/master`
  `70f0bfddb050f7a83449f1c6ab44ffba14a1b89a` on branch
  `fix/snapshot-grain-events-2026-10`. Watched publication branch `master`; Pages
  <https://tgilbert14.github.io/NEON-Plant-Diversity/>; Connect
  <https://019ee109-30ae-006e-cb3b-143afeac57e3.share.connect.posit.cloud/>
  (content ID `019ee109-30ae-006e-cb3b-143afeac57e3`). Pre-change receipts:
  manifest SHA-256 `539ea1d7cf1a2e26a3e0ce732c0ea23f9fae24a773ec0b9eedc6d2d27f9fdf30`,
  runtime receipt `sha256:71dfaafbc00dcf2f3f696db26806f504c474e92e63e4f176226d32caca044651`,
  cover receipt `sha256:c82cc27aaf036b78b6bd3ca5fc6e4e31b32b47096995b550e5d95878f0ba5886`.
  Nothing merged, dispatched, or deployed in this pass.
- Finding (suite audit 2026-10-18, item 3 P0 and item 11 P1): the per-plot
  `latest_snapshot()` selected 1 m²-only years at 40 of 46 sites because NEON has
  surveyed 10 and 100 m² subplots biennially since 2019; the 10 m² species-area
  point merged two 10 m² subplots per corner; search-index and Expected-vs-Observed
  cover were presence-conditional means; Chao2 (1 m² units) was printed under the
  plot-wide species count at 23 sites; cropland sites were scored against a
  rangeland reference list; the annual richness series followed the biennial
  schedule; the environment verdict could fire at 5 years and p = 0.2.
- Change: contract `plant-snapshot-v2` (two labelled site events, grain F and
  cover Q; see SCIENCE-CONTRACT.md), per-subplot 10 m² point, `species_summary()`
  as the single cover recipe for search index and Expected-vs-Observed, Chao2
  printed with its 1 m² S_obs in the compare modal and PDF, cropland applicability
  (`pct_detected = NA`, status), mean 1 m² subplot richness as the annual richness
  response with 2018/2019/2026 design breaks drawn and no line across 2019,
  `MIN_ENV_YEARS = 6` with p < 0.10 for any pattern wording. New fixtures (a)–(k)
  in `scripts/test_science_contracts.R`; `scripts/verify_bundle.R` gains the grain
  gate and a contract-aware site-index comparison; new read-only
  `scripts/report_snapshot_events.R` prints the 46-site before/after table.
- Local PASS on R 4.5.2 (macOS, all runtime packages present): parse of every
  app/R/script file; `test_science_contracts.R`; `test_build_script_portability.R`;
  `test_raw_portability.R`; `check_custom_message_handlers.mjs` (6 handlers);
  `check_cover.mjs`; `write_release_receipts.mjs` write and `--check` (runtime
  receipt now `sha256:8ea4975cd7adf0cf6a9ac98434bc697e09e4b38a120dc77b6c1db0eb39b6cabb`,
  cover receipt unchanged); offline `source()` of global/ui/server with 46 bundles;
  `shiny::testServer` drive of SRER, JORN, STER, CPER; PDF renders for SRER, JORN,
  STER. `scripts/build_search_index.R` and `scripts/build_completeness_index.R` were
  rerun locally (7,546 taxon-site rows; STER and KONA `pct_detected = NA`).
- Local `verify_bundle.R`: every gate passes except the exact manifest checksums
  (expected; the manifest is regenerated only in the pinned validator) and emits
  one registered `::warning::` that `data/site_index.rds` predates
  `plant-snapshot-v2` and is reconciled under the legacy rule. `write_manifest.R`
  stops locally at the installed-closure gate (terra 1.8-50 and the geo closure
  are not compiled from the pinned URLs here), as designed.
- Before/after (old rule = per-plot latest year; new = F grain event / Q cover
  event): SRER 161 species, species-area 6.5/8.2/8.2/17.9, Chao2 194.5 → F 2023
  bout 2, 33 plots: 203 species, 5.5/12.3/26.7/42.6; Q 2024 bout 1, 33 plots: Chao2
  191.9 from 157 at 1 m², 9.6% introduced. CPER 70 plots (2013–2024) 102 species →
  F/Q 2024 bout 1, 33 plots: 92 species, Chao2 73.1 from 58. JORN 80 species with
  Chao2 61.9 → 66 species at 400 m², Chao2 46.5 beside 39 at 1 m². STER 0% and KONA
  5.1% "reference flora detected" → NA, cropland status. Full table:
  `Rscript --vanilla scripts/report_snapshot_events.R`.
- Residual: `data/site_index.rds` (bundle-time) stays on the v1 rule until a manual
  non-skip refresh (workflow_dispatch, skip_download=false) regenerates it onto the
  review branch, so splash-card species counts lag the hero until then.
  `data/search_index.rds`, `manifest.json`, `www/runtime-receipt.txt` and
  `docs/cover-receipt.txt` must be promoted byte-exact from the validator artifact
  on the reviewed PR head. Desktop and 390/375/361/360/320 public verification is
  owed after deployment. Driver repository evidence register, implication backlog,
  revamp plan and playbook entries are still to be written (disposition:
  `scientific-contract` + `app-local`; Driver `CONTEXT / NO DRIVER BYTE CHANGE`).
- Next concrete action: push the branch, open the PR, let the pinned validator
  run on the exact head, download `plant-diversity-release-candidate-<head>`,
  promote its four files, rerun to green, then Tim merges and dispatches the
  non-skip refresh.

## 2026-08-05 19:37:36 MST - [Codex] pinned release-byte promotion

- Draft PR #17 validated exact source head
  `a3e5050bd81a59ddf39b129a481441b4722114a2` in run `31065794657`, job
  `92503121154`. Static, science, portability, deterministic search/manifest,
  bundle/reference, and offline-source gates passed. The run stopped only at the
  intentional committed-release-byte equality guard after uploading the validated
  candidate.
- Downloaded artifact `8953825567`,
  `plant-diversity-release-candidate-a3e5050bd81a59ddf39b129a481441b4722114a2`,
  and verified its archive digest as
  `sha256:62846ac8f8563d28f96a541e4a760c21c1c4f82e5ccb4e83a746bc496af83803`.
  Extracted all four registered files directly without rebuilding or hand editing.
  `data/search_index.rds`, `www/runtime-receipt.txt`, and
  `docs/cover-receipt.txt` reproduced the reviewed source-candidate bytes; only
  `manifest.json` changed, from SHA-256
  `d7e24b0df9d25657a8999b855ed7ad92f37e3c5b45556464cc5fa10a8baaa938` to
  `539ea1d7cf1a2e26a3e0ce732c0ea23f9fae24a773ec0b9eedc6d2d27f9fdf30`.
- This is release-byte promotion for the cover-only source change. It does not
  alter plant/environment/reference bundles, opportunity, estimator, support,
  source receipts, ecological disposition, or Driver artifacts. Next action:
  commit and push the promoted manifest, then require the complete validator to
  pass on that exact amended PR head before review or publication.

## 2026-08-05 19:28:00 MST - [Codex] visible art-label removal candidate

- Scope began from clean exact `origin/master`
  `28fab5b0bb5fa0fb87b7f5bbf4c2aa690cc5b612` on branch
  `agent/remove-cover-art-disclaimer`. The watched publication branch remains
  `master`; Pages remains <https://tgilbert14.github.io/NEON-Plant-Diversity/>,
  and Connect remains
  <https://019ee109-30ae-006e-cb3b-143afeac57e3.share.connect.posit.cloud/>
  (content ID `019ee109-30ae-006e-cb3b-143afeac57e3`). Nothing was pushed,
  merged, dispatched, or deployed in this local candidate pass.
- Pages and the in-app first-run poster no longer overlay the sentence
  `Editorial illustration\u2014not a field photograph or data record.` (the dash
  written as the escape `scripts/check_cover.mjs` matches). The matching
  caption-only CSS was removed. Descriptive alt text, durable image provenance,
  nested-grain/source scope, `DP1.10058.001`, and the productivity/diversity/
  health limitations are unchanged. `scripts/check_cover.mjs` now fails if
  either poster restores the sentence or any visible `figcaption`.
- `node scripts/write_release_receipts.mjs` generated the coupled release files.
  Runtime receipt content is
  `sha256:71dfaafbc00dcf2f3f696db26806f504c474e92e63e4f176226d32caca044651`
  (file SHA-256
  `2be9829c90bbde292f26e8bb33abd9f7f513338afc227b5362446f29590cda72`);
  cover receipt content is
  `sha256:c82cc27aaf036b78b6bd3ca5fc6e4e31b32b47096995b550e5d95878f0ba5886`
  (file SHA-256
  `ede05cc4b9958ba339a8847c6f4e21038b79f06739694733ced69e94ab5fc8f6`).
  The immediate `--check` pass reproduced both values.
- Local PASS on Node `v24.4.1` and R `4.5.3`: cover checker syntax and full
  cover/image contract; six-handler/readiness/deferred-Plotly contract; both app
  JavaScript parses; release-receipt generator parse and `--check`; all app,
  helper, and script R parses; reference-flora build portability; raw-RDS fresh-
  process portability; shell parse; Python semantic-smoke compile (with a private-
  temp bytecode cache after macOS denied its default cache); and final
  `git diff --check`.
- Package-complete commands were attempted but stopped before assertions or
  output: search-index build, science contracts, and bundle verification lack
  local `dplyr`; manifest generation lacks local `rsconnect`. The search index
  and tracked manifest were not hand-edited. Exact search/manifest bytes,
  complete science/bundle verification, and offline app source remain pending
  the pinned Ubuntu 22.04 / R 4.5.2 / Haswell / one-thread PR validator.
- Learning/Driver decision: `NONE / NO DRIVER BYTE CHANGE` (`cover-system` and
  `suite-platform`). No plant/environment/reference bundle, opportunity,
  estimator, support, source receipt, ecological disposition, or Driver artifact
  changed; the current scientific and source contracts remain authoritative.

Next action: push this local commit for review. If the exact-head validator stops
at committed-byte equality, download
`plant-diversity-release-candidate-<reviewed-head>`, promote its exact four files
(`data/search_index.rds`, `www/runtime-receipt.txt`,
`docs/cover-receipt.txt`, `manifest.json`), and rerun. Merge only a green exact
head; then use the logged-in Connect content page to republish `master` if Last
deployed lags. Workflow `Verify Plant Diversity production after master
publication` must match both receipts, the `id="appStatus"` shell marker, and a
real `?site=SRER` Shiny readiness pass before responsive browser QA.

## 2026-08-04 15:14:31 EDT - [Codex] PR #16 manifest-package closure repair

- Scope started from governance branch `agent/suite-synthesis-plant-governance`
  at exact head `b5f8975e3c90f301818f06dd9c7b10ee1129acd8`; the watched branch remains
  `master`, Pages remains <https://tgilbert14.github.io/NEON-Plant-Diversity/>,
  and Connect remains
  <https://019ee109-30ae-006e-cb3b-143afeac57e3.share.connect.posit.cloud/>
  (content ID `019ee109-30ae-006e-cb3b-143afeac57e3`). This repair changes only
  `.github/workflows/ci.yml`, `.github/workflows/refresh-data.yml`, and this
  append-only handoff. No plant, environment, reference, estimator, runtime,
  search, manifest, cover, Pages, Connect, or Driver byte changed.
- PR #16 run `30940960342` passed the scientific release contracts and reached
  manifest generation, then failed because the installed `bslib` had
  non-reproducible source provenance. Both manifest-producing workflows requested
  moving `bslib` while the immutable committed manifest records CRAN/RSPM
  `bslib 0.11.0`. Their prior dependency-cache namespaces could also restore that
  incompatible installed closure. The failure is a package-install/manifest
  provenance mismatch, not a scientific-data or release-byte mismatch.
- The CI validator and refresh candidate builder now request `bslib@0.11.0`,
  exactly matching `manifest.json`, and use new cache namespaces ending in
  `bslib-0.11.0-v3`. The fetch-only R 4.1.1 job does not generate a manifest and
  is intentionally unchanged. The manifest provenance gate is not weakened and
  no package metadata is rewritten to conceal the installed source.
- Local checks under R 4.5.3 passed: Ruby and PyYAML loaded both workflows; all 28
  app/R/script R files parsed; a manifest-to-workflow assertion proved committed
  `bslib 0.11.0`, an exact `bslib@0.11.0` pin, and a rolled cache in both
  manifest producers; and `git diff --check` passed. The first Ruby YAML command
  omitted `require "date"` and failed before reading either workflow with
  `uninitialized constant Date`; the corrected command loaded `date` and both
  workflows passed. No cleanup was required.
- Residual gate: local R 4.5.3 cannot prove the canonical Ubuntu 22.04 / R 4.5.2
  package install, exact manifest regeneration, or committed-byte equality. PR
  #16 must rerun the pinned workflow on the exact repaired head. The coordinating
  session independently retrieved the failed Actions log; no remote green claim is
  made until the amended exact-head run completes.

Next action: commit and push the focused workflow/handoff repair, then require PR
#16's exact repaired head to pass manifest generation, bundle verification, and the
committed release-byte equality gate before merge.

## 2026-08-04 14:51:24 EDT - [Codex] current-production governance closeout

- Scope was documentation-only suite synthesis from clean branch
  `agent/suite-synthesis-plant-governance` at exact current default/docs commit
  `72924657ab93a05d28297616ed337bf55d4c8fbc`. The watched branch remains
  `master`; Pages remains
  <https://tgilbert14.github.io/NEON-Plant-Diversity/> and Connect remains
  <https://019ee109-30ae-006e-cb3b-143afeac57e3.share.connect.posit.cloud/>
  (content ID `019ee109-30ae-006e-cb3b-143afeac57e3`). No runtime, data,
  estimator, manifest, workflow, Pages, Connect, or Driver artifact was changed.
- The refreshed query-snapshot family is promoted production, not a pending
  candidate. Validated candidate
  `374fb704c548ca830f05c46d5fab1331e0027302` entered `master` through source-data
  merge `a060ee64909431f7c694d32be9729f03cb7b04e0`. PR #14 exact-head run
  `30826586359` authorized the compact-width runtime promotion merged as
  `8fc0824493a52a1a7ca2054852a5d84b264a9c8c`; current documentation/default
  authority is `72924657ab93a05d28297616ed337bf55d4c8fbc`. Current-default
  validation `30828066796`, Pages `30828064229`, and production health
  `30828072298` passed. Current `manifest.json` SHA-256 is
  `d7e24b0df9d25657a8999b855ed7ad92f37e3c5b45556464cc5fa10a8baaa938`;
  `data/site_index.rds` SHA-256 is
  `1addb5ae4e5adcc3bce64016ea0a7ecce0b987b184949187742f404cc46a424a`.
- The measured suite audit ran from the Driver worktree with
  `Rscript --vanilla scripts/audit_suite_compatibility.R
  <local workspace>/work/repos
  plant_diversity`. The 46-site current family is visible, but annual eligible
  support and a Driver site-year join remain `UNMEASURED`: the source does not
  preserve an explicit sampled-empty opportunity ledger. The current Driver pin
  `73c92c6c67f7c982eaae76950f718ce932ff7a52` also differs at the consumed
  `data/sites` tree from promoted runtime `8fc0824`.
- Decision axes are now explicit: the current app scientific/release contract is
  `VERIFIED`; the ecological Driver disposition remains
  `CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE`. A complete source
  receipt proves the app family, not an annual opportunity denominator, eligible
  join, independent adapter, or Driver vote.
- Static documentation checks passed: `git diff --check`; a changed-path audit
  limited this closeout to `docs/BUILD-TEST-HANDOFF.md` and
  `docs/DRIVER-KNOWLEDGE-PACKAGE.md`; and exact-identity/disposition assertions
  found the candidate, source-data/runtime/docs authorities, four workflow
  receipts, `UNMEASURED` support/join, pin mismatch, contract-trust axis, and
  no-byte authorization. Full R/app/browser and deployment gates are `N/A`
  because no release byte changed. The first audit invocation used unsupported
  product alias `plant`, exited before reading product data, and changed nothing;
  the documented `plant_diversity` invocation passed. No cleanup was required.

Next action: keep Plant Diversity non-voting context until an explicit sampled-
opportunity ledger, measured eligible join, independent adapter, and old/new parity
can authorize a Driver change.

## 2026-08-03 refreshed-family compact-width production closeout

- PR #13 merged the reviewed complete query-snapshot family as
  `a060ee64909431f7c694d32be9729f03cb7b04e0`. Exact PR-head CI
  `30824231684`, post-merge CI `30824565159`, Pages `30824563599`, and semantic
  production health `30824565205` passed. Public SRER loaded with 161 species,
  33 plots, 10.0% introduced relative cover, and Chao2 194.5. Its live 11-file
  whole-site ZIP passed integrity and value/receipt parity; the 44,575-byte
  one-page Cairo PDF rendered cleanly at 144 dpi with the same surfaced values
  and NRCS reference facts.
- That source release exposed one real compact-width defect: at forced 390×844,
  its new content-addressed query receipt retained a 473 px min-content width
  inside a 375 px document and produced a horizontal scrollbar. PR #14 gives
  `.hero-receipt` an explicit zero flex minimum, 100% maximum, border-box sizing,
  and anywhere/break-word wrapping, and makes those protections an executable
  mobile-cascade contract. This is an app-local presentation repair; plant,
  environment, reference, estimator, export, cover, and Driver data bytes are
  unchanged.
- The source repair `18568efeb2f4f9faf3d0d6586d18b382c2d5e2d1` passed every
  substantive pinned gate in exact-head run `30826012189` and failed only the
  intentional committed-release-byte equality boundary. Its validator artifact
  `8860955279` (digest
  `sha256:33f70f63e2650981721977ae0ed7bff1f81b4315bf33715b71adf69ca24ed209`)
  supplied the exact replacement runtime receipt and manifest; search and cover
  bytes were already identical. Promotion head
  `9a8c4a383f1c277685a8edf9a994296a1ee70aa4` then passed literal-head CI
  `30826586359` and merged through PR #14 as
  `8fc0824493a52a1a7ca2054852a5d84b264a9c8c`.
- The merged authority passed main CI `30827023726`; its exact release artifact
  is `8861393536`, 135,994 bytes, digest
  `sha256:f4d9c431b78b727c9dc21a91a4554eececb54c7fb3b3b2df0288a58f3c323f40`.
  Semantic production verification `30827025550` and Pages deployment
  `30827021757` passed on that same merge. Connect serves runtime receipt
  `sha256:22418f8bf10fd96795b007a81b1b9174020c9e0eac97aec8d52e80b80a7309ce`;
  Pages serves unchanged cover receipt
  `sha256:27ede8c791fa23cac59cf7023f7d7fe4c79910f63dec0831f09ccf1c802e5792`.
- Real production browser QA repeated SRER at 390, 375, 361, 360, and 320 CSS
  pixels. Every width reached `SRER ready`, showed no visible Shiny error or
  disconnect, and had document/body scroll width equal to client width. The
  full receipt wrapped with `overflow-wrap: anywhere`; at 320 px its 255 px
  scroll width exactly matched its 255 px client width. The regression is
  closed without hiding or truncating provenance, and the temporary browser
  viewport override was reset after testing.
- Local JavaScript parse, handler/readiness/mobile-cascade, cover, generated
  receipt, shell syntax, and `git diff --check` gates passed. The package-complete
  R/science/bundle/offline-source authority is the pinned exact-head and merged
  CI above; no unsupported local substitute is claimed. Classification remains
  `app-local` plus a reusable `suite-platform` intrinsic-width guard. Driver
  disposition remains `CONTEXT / NO DRIVER BYTE CHANGE`.

Next action: vendor this exact source/production receipt into the central suite
register, then continue the independently gated companion-app release queue.

## 2026-08-03 complete-query refresh human-review candidate

- Recorded `2026-08-03 10:27 EDT` (`America/New_York`) from validated data
  candidate `374fb704c548ca830f05c46d5fab1331e0027302`, a direct child of
  `1734840a4f09e7acee356431ea1e57e9a637fb31`. The isolated implementation
  branch is `codex/plant-diversity-refresh-review-374fb704`; draft PR #13 must
  remain draft until the literal reviewed head passes CI and the deployment
  gates below. Public production remains the exact 2026-07-19 release recorded
  later in this file.
- Scheduled run `30818211291` produced validated artifact `8858560431`
  (artifact digest beginning `6929f301`). Every one of the 46 plant bundles
  and `data/site_index.rds` carries the same `plant-source-receipt-v2`: built
  `2026-08-03`, requested from `2013-01` through closed query cutoff
  `2026-07-31`, `basic` package, neonUtilities `4.0.1`, no selected official
  release (`neonRelease=NA`), builder commit
  `1734840a4f09e7acee356431ea1e57e9a637fb31`, and source digest
  `48167b04cc689fbcaaa3e83bdac7cc7ed1c8ac34f791e5e76d3f229862d61ac6`.
  The digest is the SHA-256 of the durable 46-line raw-file inventory. Query
  cutoff is not observation vintage: retained observations end in 2024.
- Two independent base-R review oracles, which do not source app helpers,
  reconciled all 46 receipt/index rows and candidate metrics. The candidate has
  1,375,149 occurrence rows, 451,979 ground rows, 1,217,691 species-level rows,
  157,458 coarse-identification rows, 1,574 plots, 9,326 current 1 m² incidence
  units, and 5,840 distinct species-level names across history. Compared with
  production, 63 names were added and none removed. Forty-three occurrence and
  ground row multisets are semantically unchanged after ignoring deterministic
  ordering/serialization; only JORN, KONZ, and SRER gain source rows.
- The three changed sites retain 33 current plots each. JORN moves from 35 to
  80 selected-snapshot species, 0.0% to 0.2% introduced relative cover, and
  Chao2 60.8 to 61.9; KONZ moves from 231 to 200 species, remains 0.2%, and
  moves Chao2 204.9 to 209.9; SRER moves from 203 to 161 species, 22.2% to
  10.0%, and Chao2 143.7 to 194.5. JORN and SRER now select 2024 for all 33
  plots. KONZ now selects 2024 for 11 plots while retaining the supported
  2020/2022/2023 panel for the rest. These are deterministic latest-snapshot
  changes, not row deletions, equal-effort national rankings, trends, health
  scores, or causal effects.
- The 46 environment bundles are byte-identical to production. The 34 reference
  artifacts are byte-identical; only their derived completeness index changes
  with the plant snapshot. Reference completeness stays 24% at JORN, moves 64%
  to 60% at KONZ, and 52% to 38% at SRER. The source still lacks an explicit
  sampled-empty 1 m² opportunity ledger, so provenance completeness does not
  close the Chao2/cover opportunity limitation.
- Validated runtime identities, unchanged by the human-only cover/review
  changes, are:
  manifest `c6350647ca245e9f8f6d656bfe21b685fae1cb8239471be497fd90427309e7ac`,
  search index `9d34390efdf8555f1b915828eedaeba0f6796d1585a259b01d0e71b403455d80`,
  site index `1addb5ae4e5adcc3bce64016ea0a7ecce0b987b184949187742f404cc46a424a`,
  completeness index
  `7da754ba77cd56185862f760b11e72f7e9197b1bb92efaccad6ca8edd6bee1f7`,
  runtime-receipt content
  `sha256:94e89e5c59166476c386f3e337e7cd4f08d59bef6953c4a3d09b07134ed8378e`,
  and runtime-receipt file
  `2484023fffdc4174f2038d7545b8e0a6926a725f8e9afbfbd1f4173c80d3543a`.
  The reviewed social SVG is
  `4d85e7e239a342d46aa841c04c55913522d4bf2f4667c4109fec7b82cad94233`;
  its visually inspected 1200×630 PNG is
  `4eb34b5e05e32d0a8d87534de612ab3b500ace097ceb07a71cbbcc79e7f12964`.
  Generated cover-receipt content is
  `sha256:27ede8c791fa23cac59cf7023f7d7fe4c79910f63dec0831f09ccf1c802e5792`
  (receipt-file SHA-256
  `aad0798de34ab1174aac633a97a998c5f128ddafeb1135302b27a7ec7f57101b`).
- The failing review workflow was validating GitHub's synthetic pull-request
  merge SHA while the human-review surface comparison and artifact labels
  purported to describe the PR head. CI now derives one immutable `SOURCE_SHA`
  from `github.event.pull_request.head.sha` (falling back to `github.sha` for
  non-PR events), checks out that exact revision, proves literal-head equality,
  and uses it for source-family diffs and artifact names. This is a workflow
  identity repair; it does not alter plant, environment, estimator, app, or
  Driver bytes.
- Local R 4.5.3 review passed both independent oracles,
  `scripts/test_build_script_portability.R`, `scripts/test_raw_portability.R`,
  and parse of all 28 app/R/script files. The raw inventory has exactly one
  unique digest for each canonical site and its own SHA-256 equals the embedded
  `sourceDigest`. JavaScript syntax, six-handler/semantic-readiness contracts,
  cover contract, generated-receipt check, shell syntax, Python compile, YAML
  parse, all 10 workflow run-block `bash -n` checks, all 15 changed human-review
  surfaces, `git diff --check`, native-size social-card inspection, and exact
  equality of manifest/search/runtime bytes to data candidate `374fb704` also
  passed. `actionlint` is unavailable locally. The first Ruby run-block helper
  used `filter_map`, which is unavailable in local Ruby 2.6.10, and the first
  zsh surface helper accidentally shadowed zsh's special `path` array; both
  diagnostics failed before evaluating repository content and their corrected
  versions passed.
- The full science test and bundle verifier stop at missing local `dplyr`; the
  offline app source stops at missing local `shiny`. This machine has only
  `htmltools`, `digest`, and `jsonlite` from the runtime closure, so no green
  result is claimed for those package-dependent gates and no ad hoc package
  installation was used. They must run in the pinned R 4.5.2 CI closure.
  Likewise, headless Chrome on this host enforces a 485 CSS-pixel minimum even
  when cropping a 390/320 screenshot, so those captures are not responsive
  evidence. Remaining authority gates are literal-head CI, app/export/PDF
  parity, real desktop plus 390/375/361/360/320 responsive/accessibility review,
  merge, exact Connect/Pages identity, and post-deploy semantic health.
- Failure/cleanup: the original publish-or-update-review-branch stage did not
  establish a publishable reviewed head. No subset, failed deployment, or
  partial family is being promoted by this local review; no GitHub mutation is
  authorized from this worktree. Local `gh auth status` reports the saved
  `tgilbert14` CLI token invalid, which does not affect the local audit but also
  prevents a remote recheck from this worktree. Learning classes are
  `app-local` for surfaced
  snapshot facts, `suite-platform` for literal-head CI identity, and
  `scientific-contract` for receipt/opportunity boundaries. Driver disposition
  remains `CONTEXT / NO DRIVER BYTE CHANGE`.

## 2026-08-03 scheduled-refresh raw-RDS portability repair candidate

- Recorded `2026-08-03 08:46 EDT` (`America/New_York`) from source branch
  `origin/master` at exact commit
  `dfb44231e67fff49f229a835eb9fcdc2bfcefe0d`; implementation branch is
  `agent/plant-diversity-refresh-portability`. Production remains the verified
  legacy runtime and Living Poster authorities recorded below. No generated
  plant/environment bundle, search index, receipt, cover, `manifest.json`,
  Connect deployment, Pages publication, or Driver byte changed in this source
  candidate.
- Scheduled run
  [30736596906](https://github.com/tgilbert14/NEON-Plant-Diversity/actions/runs/30736596906)
  fetched all 46 sites successfully, including 20,738 ABBY `div_1m2Data` rows,
  but the first clean build process stopped at ABBY with
  `div_1m2Data consumed-row mask is invalid`; the publisher was skipped. The
  sole raw artifact expired after one day and now returns HTTP 410, so the exact
  malformed column cannot be re-read. The strongest supported cause is the
  repository's already-documented Arrow ALTREP seam: the R 4.1.1 /
  neonUtilities 4.0.1 fetch process saved Arrow-backed strings directly, while
  the independent R 4.5.2 builder did not load Arrow. This diagnosis is
  high-confidence inference, not a byte-level observation from the expired
  artifact; there is no evidence that a new ecological row code caused the
  failure.
- The repair materializes every fetched data-frame column into a plain base-R
  vector while Arrow is still available, preserving base character, logical,
  integer, numeric, complex, raw, `Date`, `POSIXct`, factor, and ordered-factor
  values/classes. It rejects length/row disagreement, dimensions, unsupported
  storage or attributes, and residual Arrow/ALTREP-like classes before saving.
  Each saved site RDS is then opened by a fresh `Rscript --vanilla` child that
  loads neither Arrow nor neonUtilities, validates all data-frame columns,
  independently recreates both registered consumed-row masks, and re-runs the
  site/date source boundary before the file can be renamed into raw staging.
  The builder repeats the portable-frame gate and now reports expected/actual
  mask shape plus the three contributing field signatures. The mask itself is
  unchanged: only named `plantSpecies` and `otherVariables` records are consumed;
  no missing survey opportunity is converted to zero.
- Focused fixtures preserve exact values, `NA`s, storage types, `Date`/
  `POSIXct` timezone, factor levels/order, and the intended plant/other-variable
  mask. A producer-to-fresh-child regression passes a portable raw RDS, while a
  deliberately malformed three-row frame with a zero-length `scientificName`
  fails with the field and expected row count. Static assertions bind the fetch
  order (`materialize -> save -> child verify -> rename`) and the restricted
  publisher contract. Local R was 4.5.3 with `arrow`, `neonUtilities`, and
  `tibble` absent. Exact local results:
  `Rscript --vanilla scripts/test_raw_portability.R`: PASS;
  `Rscript --vanilla scripts/test_build_script_portability.R`: PASS; parse of
  all 26 app/R/script files: PASS; read-only materialization of the `occ` and
  `ground` frames in all 46 committed bundles preserved exact values, classes,
  and attributes: PASS; corrected Ruby safe-load of both changed
  workflow YAML files: PASS; extraction of the restricted publisher run block
  with PyYAML followed by `bash -n`: PASS; and `git diff --check`: PASS. The
  first Ruby diagnostic used the unavailable `YAML.safe_load_file` method and
  failed before reading either workflow; rerunning with
  `YAML.safe_load(File.read(...))` passed.
  The existing full science/bundle/manifest suite is not claimed locally because
  its pinned package closure is not installed.
- Raw evidence retention is raised from one to seven days. The restricted
  publisher still writes only
  `automation/plant-diversity-data-refresh`, never `master`; it now requires
  exact current-master input, a direct-child promotion commit, a remote branch
  resolving to that exact commit, and an unambiguous `master <- review branch`
  PR identity. It no longer calls `gh pr create` or changes PR readiness with the
  Actions token. When no PR exists it succeeds with a notice instructing a
  repository write user to open the intentionally draft PR; an existing PR is
  commented only after its exact head is observed. Human science/provenance
  changes on an active review branch remain protected from automation overwrite.
- Residual gate: the local fixture uses an Arrow-class analogue because Arrow is
  unavailable locally. The pinned R 4.1.1 fetch job must exercise the real
  neonUtilities/Arrow vectors, retain the raw family for seven days, and pass a
  full new 46-site fetch, two exact builds, manifest/verifier suite, and
  exact-head review workflow. Rerunning only the old failed jobs cannot succeed:
  their raw artifact is gone. A new full fetch will legitimately produce a new
  serialized raw digest even when ecological values are unchanged. Local
  `gh auth status` also reports that the saved `tgilbert14` token is invalid; no
  push, PR, dispatch, or other GitHub mutation had been attempted at audit time;
  publication still requires the exact receipts below.
  Learning is `app-local + suite-platform`, disposition `NONE`; the registered
  Plant Driver disposition remains `CONTEXT / NO DRIVER BYTE CHANGE`.

## 2026-07-22 Suite Living Poster V1 source candidate

- Working branch: `agent/plant-diversity-living-poster-v1`; production remains
  the verified release recorded below until the pinned validator, review, merge,
  and Connect/Pages promotion path completes.
- Pages and the in-app first-run surface now share the approved poster contract:
  **“How much can one square hold?”** / **“Explore plant communities from one
  square metre outward.”** / **“Pick a place.”** The face has one Driver route,
  one contextual CTA, dominant responsive editorial art, an explicit
  illustration/data boundary, and compact source and claim-boundary notes. The
  prior fact cards, method blocks, release receipt, and full suite directory were
  removed from the companion face.
- The documented nested-quadrat desktop/mobile art was reused without a new
  generative operation and mirrored byte-for-byte into `www/assets/`. The
  1200×630 social card was recomposed from its checked-in SVG around the same
  hook and promise; `docs/IMAGE-PROVENANCE.md` carries the new exact hashes.
- Local source verification passed `node --check scripts/check_cover.mjs`,
  `node scripts/check_cover.mjs`, `node --check www/app.js`, the six-handler
  contract, `git diff --check`, a clean 1280×720 browser render with one
  H1/Driver route and no root overflow or page-console errors, and an exact
  1200×630 social-card inspection. This shell has no R runtime, so the R parse,
  manifest/receipt, deterministic artifact, 390/320 browser, Connect, and Pages
  gates remain for the pinned validator. No scientific estimator, source family,
  bundle, or Driver byte changed.

## Production release receipt, 2026-07-19

**Outcome: PASS for the exact legacy application release; CONTEXT / NO DRIVER BYTE CHANGE for Cascade.** The method, export, interface, deployment, and production-health gates closed. The plant source family remains `legacy-partial`, so this release does not invent an upstream build date, official NEON release, or query cutoff and does not authorize current-source or causal Driver promotion.

### Release lineage

- Science, data-contract, export, cover, provenance, refresh-safety, and CI rebuild: [PR #4](https://github.com/tgilbert14/NEON-Plant-Diversity/pull/4), head `7b2b2cdc971265ea0e0880063e131f8c1ff63c92`, merged as `dce2f3592619c71495f5a095b5f26164c736371b`; CI run `29677103854`.
- Live Plotly and Shiny lifecycle closure: [PR #6](https://github.com/tgilbert14/NEON-Plant-Diversity/pull/6), head `215cad7f1b0c646f5f57e8ea06a1498b83cfebab`, merged as `85447135ed42d6ce62c1e8122ed5bfdc04bd36e1`; CI run `29678025549`.
- Mobile loaded-site header, disconnect semantics, and deterministic ChromeDriver production health: [PR #7](https://github.com/tgilbert14/NEON-Plant-Diversity/pull/7), exact green head `9eed7d9e9c8f7699c6adbf893f90677d5b94fcce`, merged as `a374e0883ea67db1de2bd27b8797802fc54de0b4`; CI run `29692774450`.
- Full-width readiness at 320 px: [PR #8](https://github.com/tgilbert14/NEON-Plant-Diversity/pull/8), exact green head `2753916b09202e7ba76d2e0df69b6558b8f9b3c7`, merged as `8b5c1b1000678c11de7f5e8cc819c59ab54fbf33`; CI run `29694395248`.
- Framework-aware 44 x 44 px compact Help control: [PR #9](https://github.com/tgilbert14/NEON-Plant-Diversity/pull/9), exact green head `d51291bf570963c475595ab1cb9a9d41eba1bd59`, merged as final production commit `d6c48625f8268873bcd42d86285becaadbd57b4c`; CI run `29695040575`, job `88214223755`.
- Final master validation: [run `29695179837`](https://github.com/tgilbert14/NEON-Plant-Diversity/actions/runs/29695179837), job `88214587699`, green on exact merge `d6c48625f8268873bcd42d86285becaadbd57b4c`.
- Final Pages publication: [run `29695179559`](https://github.com/tgilbert14/NEON-Plant-Diversity/actions/runs/29695179559), deploy job `88214620774`, green on exact merge `d6c48625f8268873bcd42d86285becaadbd57b4c`.
- Semantic production health: [run `29695179854`](https://github.com/tgilbert14/NEON-Plant-Diversity/actions/runs/29695179854), exact post-republish attempt 2 job `88216101765`, green; exact runtime/cover receipts plus live Shiny/site readiness passed and outage issue `#5` remained closed.

### Exact release bytes

- Final PR-head artifact: `8444763625`; digest `sha256:d45ba722b254212cd0ff54551a584a11e7d1061a4102e399ab9d1d8c78c335a9`.
- Canonical master artifact: `8444800158`; digest `sha256:a23b2f6ce8df2172626d83d683473bc2da53861f0d2f36580bcfeab6869f386a`.
- Runtime receipt: `sha256:0765d8951843cf6fea09a295b260bfb53f1eb6708370748905a4a3941c85d2cb`; receipt-file SHA-256 `8c60432c053d45f033fe84d15d0a9a20db5c9f88040c35051af72cb816795768`.
- Cover receipt: `sha256:de6718b3b4e3557fdc395911cd98ce55be29db4d2a9b9038f1903814ed00413c`; receipt-file SHA-256 `c52ff4e6198aae3174af2174699caaea95c9f39cddd5d76c16063da34ed2061d`.
- `manifest.json` SHA-256: `12ffe3496ac54a6504a04656236604abc64f4638d1ae92bfe103565c0d15cd51`.
- Search-index SHA-256: `889764559d21f4de9b0f71f1f7e9140f63f73015352063cf3b4ff720acdefd1b`.
- Inventory: 46 plant bundles, 46 environment bundles, 34 site-reference artifacts, 150 manifest files, 91 R packages, R 4.5.2.
- Source identity: `legacy-partial`; exact-family guard `8f967bf7d0369879d0e9d3ac1ce19717d755ae681bc8eaa6d1341c3ade1f2a8a`; `repositoryImportedAt=2026-06-19`; `sourceBundleCommit=4ffcb24c3c1bf0dcab1f6c42fd3b9b5fe4de4e1e`; upstream build, official release, and cutoff remain `NA`.

### Deployment and public QA

- Connect content `019ee109-30ae-006e-cb3b-143afeac57e3`; public app <https://019ee109-30ae-006e-cb3b-143afeac57e3.share.connect.posit.cloud/>.
- Final publish request `00bdcf5f-babc-4a33-8307-144a221517f6`; Connect 2026.06.1 supplied all 91 packages under R 4.5.2 and began listening at `2026-07-19T09:40:19-07:00`.
- Connect Info identified exact deployed commit `d6c48625f8268873bcd42d86285becaadbd57b4c`.
- Public `?site=SRER` reached `data-app-ready=true`, `data-site-ready=true`, and `SRER ready`; the disconnect overlay was absent, the hero and Overview insight rendered, and there were zero Shiny output errors.
- Desktop plus 390, 375, 361, 360, and 320 px checks were overflow-free. `SRER ready` remained fully visible; the real Shiny Help control was 44 x 44 px at every compact width, retained the `How it works` accessible text in the DOM, and used a 16 px icon. The 360/320 layouts used the registered three-column grid. No disconnect overlay or Shiny output error was present.
- Ranked-species CSV, whole-site ZIP, completeness/QC ZIP, and the one-page Cairo PDF were downloaded and inspected on the scientific release. PRs #8 and #9 changed only mobile chrome, its regression checker, and exact release receipts/manifest; CI reconfirmed science, bundle, index, export, and offline-source contracts, and the search index remained byte-identical. Export frames, dictionary, README, provenance, source limitations, NRCS scope, and current-state/annual distinctions matched the registered contracts; the PDF rendered without clipping, overlap, or broken glyphs.
- The live cover and 1200×630 social card returned the exact cover receipt and passed canonical/social metadata checks. Their creative direction is now part of a separate suite-wide poster-system review, not an unrecorded release mutation.

### Failure closure, residual risk, and next action

- Closeout recorded `2026-07-19 09:57 MST` (`America/Phoenix`) for Plant Diversity Pass 3 release, governance, and Driver/suite handoff. Execution surfaces were GitHub Actions `ubuntu-22.04` with R 4.5.2 and the pinned Haswell/one-thread runtime, Posit Connect Cloud 2026.06.1 with R 4.5.2, and the signed-in public browser at desktop plus the five responsive widths.
- Local reproducible checks were `node --check www/app.js`, `node scripts/check_custom_message_handlers.mjs`, `node scripts/check_cover.mjs`, `node scripts/write_release_receipts.mjs --check`, `bash -n scripts/post_deploy_smoke.sh`, and `git diff --check`. The authoritative R parse, science fixtures, build portability, two-build search/manifest determinism, exact bundle/manifest equality, and offline source ran in the pinned CI jobs cited above.
- Production QA after PR #8 found a real framework seam that the earlier mock did not reproduce: Shiny's `actionButton()` keeps the Help label as a text node inside `.action-label`, so the sibling selector did not hide it and the control grew to roughly 94 px at 360/320. PR #9 preserved the DOM text, zeroed only its inherited visual font size, restored the icon size, and added a brace-walked static contract. No plant, environment, reference, search, cover, estimator, export, or Driver byte changed.
- PR #9's first validator run `29694888946` passed every science, portability, determinism, bundle, manifest-generation, and offline-source step, then failed only the intentional committed-byte equality gate. Artifact `8444715871` (digest `sha256:be763c5432e20950bbfa2e72f61ea53da27deb3cae93047f92708693d3cb9855`) proved the cover receipt and search index byte-identical and changed only the runtime receipt plus the manifest entries for that receipt and `www/styles.css`. Those exact validator files were promoted; the next exact-head run passed.
- Connect's public exact receipt was green, but its Info panel still showed the preceding merge during closeout. The authorized republish request above rebound Last deployed to `d6c48625f8268873bcd42d86285becaadbd57b4c`; public receipt and responsive checks were repeated afterward.
- Cleanup: the intentional failed exact-byte run left no repository mutation; its downloaded artifact was compared from the workspace staging directory and only the validator-produced runtime receipt and manifest were promoted. No failed deployment, open outage issue, partial data candidate, or unowned repository change remained.
- Residual scientific risk is explicit rather than a release failure: upstream source vintage/release/cutoff is unknown, sampled-empty 1 m² opportunities are not separately preserved, reference flora is spatially narrow, and short annual/environment screens remain descriptive context.
- Learning classes: `app-local` interface/export closure; `suite-platform` exact-byte, semantic-health, framework-markup, and breakpoint-seam prevention; `scientific-contract` nested-grain/opportunity/panel/nativity/reference limits; `Driver-impacting` disposition only. Driver decision is `CONTEXT / NO DRIVER BYTE CHANGE`.
- Next action: merge this documentation/governance closeout, update the Driver suite register and playbook without changing Driver artifacts, and hold the next companion's cover work until the owner approves the artistic poster direction.

## Candidate identity

Record before testing:

- commit SHA;
- R version and repository snapshot;
- plant source-receipt class and exact-family guard;
- for the legacy family: `builtAt=NA`, `neonRelease=NA`, `sourceCutoff=NA`, plus the separately labelled `repositoryImportedAt=2026-06-19` and `sourceBundleCommit=4ffcb24c3c1bf0dcab1f6c42fd3b9b5fe4de4e1e`;
- for a future refreshed family: actual bundle build date, query cutoff and immutable snapshot/query ID, official NEON release only if actually selected, raw/source digests, and builder commit;
- manifest SHA-256;
- counts for site, environment, expected-reference, search, and authority artifacts.

The legacy exact-family identity and canonical SHA-256 guard are registered in [Plant Source Receipt](PLANT-SOURCE-RECEIPT.md). Do not use the current date, repository commit/import date, filesystem mtimes, manifest hash, or runtime hash as an implicit source cutoff, release, or build date.

## Local and CI gates

1. Parse every tracked R file.
2. Source `global.R`, `ui.R`, and `server.R` with live fetch disabled.
3. Run `scripts/test_science_contracts.R` with hard assertions.
4. Run `scripts/verify_bundle.R`; require exactly 46 site and 46 environment bundles plus valid cross-index keys.
5. Run the strict export/codebook contract; no generic “see docs” fallback is allowed.
6. Run `scripts/check_custom_message_handlers.mjs`; every Shiny custom-message handler must accept exactly one payload argument.
7. Run `scripts/check_cover.mjs`; require canonical/social metadata, one H1, main/nav landmarks, local assets, and no fake health request.
8. Parse both app JavaScript files.
9. Build deterministic derived artifacts twice from the same staged inputs and compare bytes.
10. Generate the runtime and cover receipts, then regenerate `manifest.json`; require all four derived release files to be tracked and byte-equal to the candidate.
11. Verify the environment layer against [Environment Context Receipt](ENVIRONMENT-CONTEXT-RECEIPT.md): exact 46-site identity, month/date keys, finite/range rules, and unchanged bytes unless a separate reviewed environment rebuild is in scope.
12. Exercise an offline core boot. Remote basemap tiles are optional and may fail without breaking data/analysis.

The plant receipt gate fails closed. The exact legacy family must match its canonical content-addressed guard and must continue to expose unknown upstream fields as `NA`. Any family with embedded refreshed receipts must have a complete, identical receipt across all 46 bundles and `data/site_index.rds`; a partial, mixed, or mismatched receipt is a release failure.

## Data refresh gates

- Fetch into an isolated staging directory.
- Any failed/missing site exits non-zero.
- Never publish a subset while old bundles remain.
- Compare candidate and production inventories, row counts, schemas, vintage, and deletions.
- Build atomically into a candidate root.
- Preserve the actual build date separately from the query cutoff/snapshot ID; record a true official release only when it was explicitly selected.
- Preserve raw/source per-file and aggregate digests plus the builder commit.
- Require one complete matching receipt across all 46 new bundles and `data/site_index.rds` before the candidate can replace the legacy-partial receipt.
- Open a review PR; never push refreshed data directly to `master`.
- `skip_download` means revalidate the committed inputs and unchanged receipt. It must never mean “silently reuse unknown inputs” or stamp a new build date, cutoff, release, query ID, or source vintage.

## Human review

- Read the candidate cover and app at desktop plus 390/375/361/360/320 px. Require full status text, no root overflow, and 44 x 44 px compact controls on the real framework markup.
- Verify the national map sizes markers by plot support.
- Load at least SRER plus one Alaska/Puerto Rico or no-reference edge case.
- Traverse every navigation menu and keyboard-focus path.
- Confirm no raw richness is presented as a fair national ranking.
- Confirm Chao2, expected flora, cross-scale occurrence, and environment caveats are visible at the point of use.
- Download and inspect the whole-site ZIP, one plot CSV, one QC ZIP, and the PDF.
- Check the social card at 1200×630.

## Deployment receipt

Publish the exact reviewed commit. Then record:

- Connect content URL and deployment identifier;
- deployed commit and manifest hash;
- plant source-receipt class, source-bundle identity, and exact-family guard;
- public HTML 200 response;
- semantic `data-app-ready="true"` after Shiny connects;
- one site load with semantic site-ready status;
- absence of console errors;
- desktop and mobile screenshots;
- cover canonical/OG asset success;
- post-deploy smoke workflow result.

If Connect cannot restore an archived dependency, fix the package closure and retest a cold deployment. Never hand-edit package versions in the manifest to make provenance appear newer.

## Promotion and rollback

- Merge only after CI and review receipts are attached.
- For a release-byte promotion, Connect and Pages must point to the same promoted application commit. A later documentation-only closeout may merge without creating a new app release; record its repository/Pages commit separately while retaining the exact deployed application SHA and receipts.
- If public semantic health fails, stop promotion and restore the last known-good commit through a normal revert/redeploy workflow.
- Preserve the failed receipt and root cause for the suite learning loop.
- Keep Driver ingestion and inferential promotion on hold until explicit sampled
  opportunity, a measured eligible join, an independent adapter, and old/new
  parity pass. A complete source receipt alone is not authorization.
