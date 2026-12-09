#!/usr/bin/env node
// Browser check: the compare dialog's site picker keeps the accessible name "Site to
// compare with" when the dialog opens, after a site is picked and after Backspace takes
// it back to its prompt. The picker's only name used to be that prompt, "Pick a site to
// compare...", which goes once a site is picked, so a screen reader met an unnamed
// combobox. The name read here is the one Chrome computes (its accessibility tree, over
// the DevTools protocol), not an attribute read from the page. It also checks the picker
// still works: arrow keys and Enter pick a site, Backspace clears it and the comparison.
//
// Needs Playwright with Chromium (npm install -g playwright; npx playwright install chromium).
// Usage, against a running app:
//   NODE_PATH="$(npm root -g)" node scripts/check_compare_picker_name.mjs [base-url] [SITE] [WIDTH,WIDTH]
// Defaults: http://127.0.0.1:7413, SRER, and 1440 and 390 px. Exit 0 when the name holds in
// all three states at every width, 1 when it does not, 2 when the check could not run.
import { createRequire } from "node:module";

const require = createRequire(import.meta.url);
let chromium;
try {
  ({ chromium } = require("playwright"));
} catch (e) {
  console.error('Playwright is not installed: npm install -g playwright, then run with NODE_PATH="$(npm root -g)".');
  process.exit(2);
}

const NAME = "Site to compare with";
const base = (process.argv[2] || "http://127.0.0.1:7413").replace(/\/+$/, "");
const site = (process.argv[3] || "SRER").trim().toUpperCase();
const widths = (process.argv[4] || "1440,390").split(",").map(Number).filter((w) => w > 0);

let browser;
try {
  browser = await chromium.launch();
} catch (e) {
  console.error(`Chromium did not start: ${String(e.message).split("\n")[0]}`);
  process.exit(2);
}

// The name Chrome computes for one element, from its accessibility tree.
async function computedName(cdp, selector) {
  const { root } = await cdp.send("DOM.getDocument", { depth: 0 });
  const { nodeId } = await cdp.send("DOM.querySelector", { nodeId: root.nodeId, selector });
  if (!nodeId) return null;
  const { nodes } = await cdp.send("Accessibility.getPartialAXTree", { nodeId, fetchRelatives: false });
  return nodes[0] && nodes[0].name ? String(nodes[0].name.value || "") : "";
}

let failed = 0;
let broken = 0;
for (const width of widths) {
  const phone = width < 600;
  const ctx = await browser.newContext(phone
    ? { viewport: { width, height: 844 }, isMobile: true, hasTouch: true }
    : { viewport: { width, height: 900 } });
  await ctx.route(/neonscience\.org/i, (r) => r.abort());
  const page = await ctx.newPage();
  const errors = [];
  page.on("pageerror", (e) => errors.push(e.message));
  page.on("console", (m) => { if (m.type() === "error") errors.push(m.text()); });
  try {
    const cdp = await ctx.newCDPSession(page);
    await cdp.send("DOM.enable");
    await cdp.send("Accessibility.enable");
    await page.goto(`${base}/?site=${encodeURIComponent(site)}`, { waitUntil: "domcontentloaded", timeout: 120000 });
    await page.waitForFunction((code) => {
      const s = document.getElementById("appStatus");
      return !!s && s.dataset.siteReady === "true" && (s.textContent || "").includes(code);
    }, site, { timeout: 120000 });
    await page.waitForTimeout(1000);
    const picker = "#compareSite2-selectized";
    await page.locator("#compareBtn").focus();
    await page.keyboard.press("Enter");
    await page.waitForSelector("#shiny-modal.show", { timeout: 20000 });
    await page.waitForSelector(picker, { state: "attached", timeout: 20000 });
    await page.waitForTimeout(500);
    const onOpen = await computedName(cdp, picker);

    await page.locator(picker).focus();
    await page.waitForTimeout(300);
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("Enter");
    await page.waitForFunction(() => !!document.getElementById("compareSite2")?.value, null, { timeout: 20000 });
    await page.waitForSelector("#compareOut table", { timeout: 30000 });
    const picked = await page.evaluate(() => document.getElementById("compareSite2").value);
    const afterPick = await computedName(cdp, picker);

    await page.locator(picker).focus();
    await page.keyboard.press("Backspace");
    await page.waitForFunction(() => document.getElementById("compareSite2")?.value === "" &&
      !document.querySelector("#compareOut table"), null, { timeout: 20000 });
    const afterBackspace = await computedName(cdp, picker);

    const states = [["on open", onOpen], [`after a pick (${picked})`, afterPick], ["after Backspace", afterBackspace]];
    const ok = states.every(([, n]) => n === NAME);
    if (!ok) failed++;
    console.log(`${ok ? "ok  " : "FAIL"} ${width} px, ${site}: ${states.map(([s, n]) => `${s} "${n}"`).join("; ")}` +
      `${ok ? "" : ` (each should be "${NAME}")`}${errors.length ? `; console errors: ${errors.length}` : ""}`);
  } catch (e) {
    broken++;
    console.log(`ERR  ${width} px, ${site}: ${String(e.message).split("\n")[0]}`);
  }
  await ctx.close();
}
await browser.close();
if (broken) {
  console.log(`${broken} of ${widths.length} widths could not be checked.`);
  process.exit(2);
}
console.log(failed ? `The picker lost its name at ${failed} of ${widths.length} widths.` : `The picker kept its name in every state at ${widths.join(" and ")} px.`);
process.exit(failed ? 1 : 0);
