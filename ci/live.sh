#!/usr/bin/env bash
# After a push to the watched branch, wait until Connect serves this commit.
# The app and the cover page each publish a content receipt (a SHA-256 over
# their files; scripts/write_release_receipts.mjs). scripts/post_deploy_smoke.sh
# polls until the served receipts equal the committed ones, then loads SRER in
# a headless browser, so a pass means this commit is what is live.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
export SMOKE_MAX_ATTEMPTS="${SMOKE_MAX_ATTEMPTS:-7}"
export SMOKE_SLEEP_BASE="${SMOKE_SLEEP_BASE:-12}"
export SMOKE_BROWSER=1
export SMOKE_SITE=SRER
export SMOKE_BROWSER_TIMEOUT=120
export SMOKE_TOTAL_DEADLINE="${SMOKE_TOTAL_DEADLINE:-780}"
export SMOKE_REQUIRE_RECEIPTS=1
SMOKE_APP_RECEIPT="$(tr -d '\r\n' < www/runtime-receipt.txt)"
SMOKE_COVER_RECEIPT="$(tr -d '\r\n' < docs/cover-receipt.txt)"
export SMOKE_APP_RECEIPT SMOKE_COVER_RECEIPT
sleep "${LIVE_FIRST_WAIT:-45}"
bash scripts/post_deploy_smoke.sh \
  "Connect Cloud app=$CONNECT_URL" \
  "GitHub Pages landing=$COVER_URL"
