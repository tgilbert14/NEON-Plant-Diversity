#!/usr/bin/env bash
# This app's own tests. check.yml runs this after the packages are installed;
# run it yourself with `bash ci/test.sh` before you push.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

# A pull request that changes the plant source family (site bundles, the site
# index or data/source) must also update every provenance, science, Driver,
# cover and release document a person reviews. check.yml checks out the merge
# commit, so HEAD^1 is the base. Runs on pull requests only.
if [[ "${GITHUB_EVENT_NAME:-}" == "pull_request" ]]; then
  if git diff --quiet HEAD^1 HEAD -- data/sites data/site_index.rds data/source; then
    echo "Plant source family unchanged; review-surface gate not required."
  else
    required=(
      README.md DEPLOY.md
      docs/PLANT-SOURCE-RECEIPT.md docs/SCIENCE-CONTRACT.md docs/DATA-TAKEAWAYS.md
      docs/EXPERT-REVIEW.md docs/DRIVER-KNOWLEDGE-PACKAGE.md
      docs/SUITE-LEARNING-HANDOFF.md docs/ENVIRONMENT-CONTEXT-RECEIPT.md
      docs/BUILD-TEST-HANDOFF.md docs/index.html
      docs/assets/cover-generated/plant-social-card-v1.svg docs/og-image.png
      docs/IMAGE-PROVENANCE.md docs/cover-receipt.txt
    )
    # The social card and its PNG state two facts (the NEON release and the
    # newest year of records). When a refresh leaves both true there is nothing
    # honest to change in the images, so they may stay as they are if this pull
    # request adds a dated review heading to docs/IMAGE-PROVENANCE.md that ends
    # "(no image change)". Deleting either image still fails.
    art=(docs/assets/cover-generated/plant-social-card-v1.svg docs/og-image.png)
    art_reviewed_unchanged=0
    provenance_diff=$(git diff HEAD^1 HEAD -- docs/IMAGE-PROVENANCE.md)
    if grep -Eq '^\+## [0-9]{4}-[0-9]{2}-[0-9]{2} .*\(no image change\)$' <<<"$provenance_diff"; then
      art_reviewed_unchanged=1
    fi
    missing=()
    for path in "${required[@]}"; do
      if [[ ! -e "$path" ]]; then
        missing+=("$path")
      elif git diff --quiet HEAD^1 HEAD -- "$path"; then
        if (( art_reviewed_unchanged )) && [[ " ${art[*]} " == *" $path "* ]]; then
          echo "Image reviewed and left unchanged: $path"
        else
          missing+=("$path")
        fi
      fi
    done
    if (( ${#missing[@]} )); then
      echo "::error title=Plant refresh review incomplete::a changed source family requires human review of every provenance, science, Driver, empirical cover, and release surface"
      printf 'missing reviewed change: %s\n' "${missing[@]}"
      exit 1
    fi
    echo "Plant refresh review surfaces changed with the source family."
  fi
fi

# The browser and the server must agree on message names, and the cover page
# must keep its agreed content. The post-deploy browser smoke must parse.
node scripts/check_custom_message_handlers.mjs
node scripts/check_cover.mjs
python3 -c 'import ast, sys; ast.parse(open(sys.argv[1]).read(), sys.argv[1])' \
  scripts/chromedriver_semantic_smoke.py

# The numbers: science contracts, build and raw-source portability, and the UI.
Rscript --vanilla scripts/test_science_contracts.R
Rscript --vanilla scripts/test_build_script_portability.R
Rscript --vanilla scripts/test_raw_portability.R
Rscript --vanilla scripts/test_ui_contracts.R
Rscript --vanilla scripts/test_climate.R
# The climate card's shared files are the release, load, and are published.
Rscript --vanilla -e 'source("R/climate.R"); climate_ci_check("data", "terrestrial", c("plant_richness_m2", "plant_intro_pct"))'

# The committed search index must hold what the committed site bundles build.
# Compared as R objects, not bytes: summation order changes the last bits of
# mean_cover between platforms.
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
cp -R data data-sample "$scratch/"
PDE_OUTPUT_ROOT="$scratch" Rscript --vanilla scripts/build_search_index.R
Rscript --vanilla -e '
  committed <- readRDS("data/search_index.rds")
  rebuilt <- readRDS(file.path(commandArgs(TRUE)[1], "data", "search_index.rds"))
  same <- all.equal(committed, rebuilt)
  if (!isTRUE(same)) {
    cat("::error title=Search index drift::data/search_index.rds differs from a rebuild of the committed bundles\n")
    print(same)
    quit(status = 1)
  }
  cat("search index ok: equals a rebuild of the committed bundles\n")
' "$scratch"

# The Atlas feed (suite contract neon-annual-signals-v1) must be exactly what the
# committed bundles build, compared by content, with no build stamp in it.
PDE_OUTPUT_ROOT="$scratch" Rscript --vanilla scripts/build_annual_signals.R
Rscript --vanilla -e '
  committed <- readRDS("data/annual_signals.rds")
  rebuilt <- readRDS(file.path(commandArgs(TRUE)[1], "data", "annual_signals.rds"))
  # compared by content: R sums differ in the last digits between Apple silicon
  # and Linux, so value and effort may differ by up to 1e-6; the rest must match
  num <- c("value", "effort"); at <- function(x) { z <- attributes(x); z[order(names(z))] }
  ok <- identical(dim(committed), dim(rebuilt)) && identical(names(committed), names(rebuilt)) &&
    identical(committed[setdiff(names(committed), num)], rebuilt[setdiff(names(rebuilt), num)]) &&
    identical(is.na(committed$value), is.na(rebuilt$value)) &&
    all(abs(committed$value - rebuilt$value) <= 1e-6, na.rm = TRUE) &&
    all(abs(committed$effort - rebuilt$effort) <= 1e-6) && identical(at(committed), at(rebuilt))
  if (!isTRUE(ok)) {
    cat("::error title=Annual signals drift::data/annual_signals.rds is not what the committed bundles build. Fix: run Rscript --vanilla scripts/build_annual_signals.R and commit data/annual_signals.rds\n")
    print(all.equal(committed, rebuilt))
    quit(status = 1)
  }
  cat("annual signals ok: matches a rebuild of the committed bundles (value and effort within 1e-6)\n")
' "$scratch"

# The release receipts the live check compares must match the committed files.
node scripts/write_release_receipts.mjs --check

# Every bundle, reference, index and the manifest's files and packages.
Rscript --vanilla scripts/verify_bundle.R

# The app sources offline and finds all 46 bundled sites.
Rscript --vanilla -e 'Sys.setenv(PDE_LIVE="0"); source("global.R"); source("ui.R"); source("server.R"); stopifnot(inherits(ui, "shiny.tag.list") || inherits(ui, "shiny.tag"), is.function(server), length(BUNDLED) == 46L); cat("offline source ok: 46 bundled sites\n")'
