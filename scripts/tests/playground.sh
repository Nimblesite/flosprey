#!/usr/bin/env bash
# [WEB-FLAVORS] Headless browser acceptance against the built site. Requires Playwright with Chromium.
set -euo pipefail
node - "${1:-http://127.0.0.1:8080/playground.html}" <<'NODE'
const { chromium } = require("playwright");
const assert = require("node:assert/strict");

async function run(page) {
  const editor = page.locator("#flavor-editor");
  const canvas = page.locator("canvas");
  const output = page.locator("[data-playground-console]");
  const action = page.locator("[data-action-compile]");
  const rendered = () => canvas.getAttribute("aria-label");
  async function build(source, shortcut = false) {
    if (shortcut) {
      await page.evaluate(code => navigator.clipboard.writeText(code), source);
      await editor.focus();
      await editor.selectText();
      await page.keyboard.press("ControlOrMeta+v");
    } else await editor.fill(source);
    assert.equal(await editor.inputValue(), source);
    assert.equal(await page.locator("[data-highlight]").textContent(), source + "\n");
    if (shortcut) await editor.press("Control+Enter");
    else await action.click();
    await page.waitForFunction(() => document.querySelector("progress").hidden, null, { timeout: 125000 });
    console.log(await output.textContent(), await rendered());
  }

  const starter = await editor.inputValue();
  assert.match(starter, /void main/);
  const pasted = `import 'package:flutter/material.dart';
void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: Center(child: Text('A pasted app')));
  }
}`;
  await build(pasted, true);
  assert.equal(await rendered(), "A pasted app");
  assert.notEqual(await page.locator("[data-highlight] .keyword").first().evaluate(el => getComputedStyle(el).color),
    await page.locator("[data-highlight] .string").first().evaluate(el => getComputedStyle(el).color));
  await build("class Broken {");
  assert.match(await output.textContent(), /Line 1:/);
  assert.equal(await rendered(), "Flutter preview");
  await build("");
  assert.match(await output.textContent(), /empty/);

  const counter = starter.replaceAll("TallyState", "_ScoreState").replaceAll("Tally", "Score")
    .replace("count + 1", "count + 7").replace("'+1'", "'Go'").replace("0;", "5;");
  await build(counter);
  assert.match(await rendered(), /5 taps · Go/);
  for (const [label, expected] of [["Go", 12], ["Go", 19], ["Reset", 0]]) {
    const position = await canvas.evaluate((el, text) => {
      const op = window.frameOps.map(line => line.split("\t")).find(p => p[0] === "T" && p[10] === text);
      if (!op) throw new Error("Missing button " + text);
      return {
        x: (+op[1] + 8) * el.clientWidth / el.dataset.logicalWidth,
        y: (+op[2] + 8) * el.clientHeight / el.dataset.logicalHeight,
      };
    }, label);
    await canvas.click({ position });
    await page.waitForFunction(value => document.querySelector("canvas").getAttribute("aria-label").startsWith(value), expected + " taps");
  }
  for (const key of ["ts", "ml", "osp", "py"]) {
    await page.locator("label[for=" + key + "]").click();
    assert.ok(await page.locator("[data-highlight] span").count() > 3);
    await build((await editor.inputValue()).replace("Reset", "Restart"));
    assert.match(await rendered(), /Restart/);
  }
  await page.locator("label[for=dart]").click();
  assert.equal(await editor.inputValue(), counter);
  await page.locator("[data-action-reset]").click();
  assert.equal(await editor.inputValue(), starter);
}

(async () => {
  const browser = await chromium.launch({ headless: true });
  try {
    const page = await browser.newPage({ permissions: ["clipboard-read", "clipboard-write"], viewport: { width: 1440, height: 940 } });
    const unexpected = [];
    page.on("pageerror", error => unexpected.push(error.message));
    page.on("request", request => {
      const url = new URL(request.url());
      if (url.pathname.endsWith("/flavors.wasm") || request.method() !== "GET") unexpected.push(request.url());
    });
    // Use the labels' actual paint positions, including when the layout is centered.
    await page.addInitScript(() => {
      window.Worker = class extends Worker {
        constructor(...args) {
          super(...args);
          this.addEventListener("message", ({ data }) => {
            if (data.ops) window.frameOps = data.ops;
          });
        }
      };
    });
    await page.goto(process.argv[2]);
    await run(page);
    assert.deepEqual(unexpected, []);
  } finally { await browser.close(); }
})();
NODE
