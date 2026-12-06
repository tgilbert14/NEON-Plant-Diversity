#!/usr/bin/env node
// Browser check: a tab chosen the moment the app says a site is ready must stay
// chosen. For each site it opens ?site=<SITE>, clicks the Diversity tab in the
// same instant #appStatus turns data-site-ready="true", waits two seconds, and
// requires the tabs input and the open tab pane to still be Diversity. The load
// queues nav_select("tabs", "overview") for the end of its flush; if the app says
// ready before that flush lands, the queued switch undoes the click.
//
// Needs Playwright with Chromium (npm install -g playwright; npx playwright install chromium).
// Usage, against a running app:
//   NODE_PATH="$(npm root -g)" node scripts/check_tab_after_load.mjs [base-url] [SITE,SITE,...]
// Defaults: http://127.0.0.1:7413 and SRER,JORN,MOAB,HARV,KONZ. Exit 0 when every
// site keeps the tab, 1 when any does not, 2 when the check could not run.
import { createRequire } from "node:module";

const require = createRequire(import.meta.url);
let chromium;
try {
  ({ chromium } = require("playwright"));
} catch (e) {
  console.error('Playwright is not installed: npm install -g playwright, then run with NODE_PATH="$(npm root -g)".');
  process.exit(2);
}

const base = (process.argv[2] || "http://127.0.0.1:7413").replace(/\/+$/, "");
const sites = (process.argv[3] || "SRER,JORN,MOAB,HARV,KONZ").split(",").map((s) => s.trim().toUpperCase()).filter(Boolean);
const TAB = "diversity";
const HOLD_MS = 2000;

let browser;
try {
  browser = await chromium.launch();
} catch (e) {
  console.error(`Chromium did not start: ${String(e.message).split("\n")[0]}`);
  process.exit(2);
}

let failed = 0;
let broken = 0;
for (const site of sites) {
  const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
  const page = await ctx.newPage();
  const errors = [];
  page.on("pageerror", (e) => errors.push(e.message));
  page.on("console", (m) => { if (m.type() === "error") errors.push(m.text()); });
  // Click inside the page, in the observer that sees the ready flag change, so
  // nothing between "ready" and the click can let a queued update land first.
  await page.addInitScript((tab) => {
    window.__tabCheck = { readyAt: null, clicked: false };
    document.addEventListener("DOMContentLoaded", () => {
      const status = document.getElementById("appStatus");
      if (!status) return;
      const t0 = performance.now();
      new MutationObserver(() => {
        if (window.__tabCheck.clicked || status.dataset.siteReady !== "true") return;
        window.__tabCheck.readyAt = Math.round(performance.now() - t0);
        const link = document.querySelector(`#tabs a[data-value="${tab}"]`);
        if (link) { link.click(); window.__tabCheck.clicked = true; }
      }).observe(status, { attributes: true, attributeFilter: ["data-site-ready"] });
    });
  }, TAB);
  try {
    await page.goto(`${base}/?site=${encodeURIComponent(site)}`, { waitUntil: "domcontentloaded", timeout: 120000 });
    await page.waitForFunction(() => window.__tabCheck && window.__tabCheck.clicked, null, { timeout: 120000 });
    await page.waitForTimeout(HOLD_MS);
    const state = await page.evaluate(() => {
      // The open pane, named by the link that opens it. Every tab's link is in
      // the nav, a menu's items too; a menu's panes carry the menu's own
      // tabsetid, so each link is followed to its pane rather than matching ids.
      const nav = document.getElementById("tabs");
      const links = nav ? Array.from(nav.querySelectorAll('a[data-value][href^="#tab-"]')) : [];
      const open = links.filter((a) => {
        const pane = document.getElementById(a.getAttribute("href").slice(1));
        return pane && pane.classList.contains("active");
      }).map((a) => a.getAttribute("data-value"));
      return {
        readyAt: window.__tabCheck.readyAt,
        input: window.Shiny && window.Shiny.shinyapp ? window.Shiny.shinyapp.$inputValues.tabs : null,
        pane: open.length ? open.join(" and ") : null,
      };
    });
    const ok = state.input === TAB && state.pane === TAB;
    if (!ok) failed++;
    console.log(`${ok ? "ok  " : "FAIL"} ${site}: ready at ${state.readyAt} ms, clicked ${TAB}; ${HOLD_MS / 1000} s later the tabs input is ${state.input} and the open pane is ${state.pane}${ok ? "" : " (switched back)"}${errors.length ? `; console errors: ${errors.length}` : ""}`);
  } catch (e) {
    broken++;
    console.log(`ERR  ${site}: ${String(e.message).split("\n")[0]}`);
  }
  await ctx.close();
}
await browser.close();
if (broken) {
  console.log(`${broken} of ${sites.length} sites could not be checked.`);
  process.exit(2);
}
console.log(failed ? `${failed} of ${sites.length} sites switched the chosen tab back.` : `All ${sites.length} sites kept the chosen tab.`);
process.exit(failed ? 1 : 0);
