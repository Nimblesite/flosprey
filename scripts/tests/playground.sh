#!/usr/bin/env bash
# [WEB-FLAVORS] Headless browser acceptance against the built site. Requires Playwright (Chromium or PLAYWRIGHT_BROWSER=webkit).
set -euo pipefail
node - "${1:-http://127.0.0.1:8080/playground.html}" <<'NODE'
const pw = require("playwright");
const assert = require("node:assert/strict");

const COMPILER_RE = /\/(osprey-browser\.wasm|osprey_runtime_wasm_arc\.wasm|flosprey-bundle\.json|browser-compiler\.js)$/;

async function run(page, engine, compilerRequests) {
  const editor = page.locator("#flavor-editor");
  const canvas = page.locator("canvas");
  const output = page.locator("[data-playground-console]");
  const action = page.locator("[data-action-compile]");
  const reset = page.locator("[data-action-reset]");
  const tallyTab = page.locator("label[for=tally-file]");
  const bridgeTab = page.locator("label[for=bridge-file]");
  const rendered = () => canvas.getAttribute("aria-label");

  async function waitIdle() {
    await page.waitForFunction(() => document.querySelector("progress").hidden, null, { timeout: 125000 });
  }

  async function drawOps() {
    return page.evaluate(() => JSON.stringify(window.frameOps.filter(line => !line.startsWith("M\t"))));
  }

  async function build(source, paste = false) {
    if (paste && engine === "chromium") {
      await page.evaluate(code => navigator.clipboard.writeText(code), source);
      await editor.focus();
      await editor.selectText();
      await page.keyboard.press("ControlOrMeta+v");
    } else await editor.fill(source);
    assert.equal(await editor.inputValue(), source);
    assert.equal(await page.locator("[data-highlight]").textContent(), source + "\n");
    await action.click();
    await waitIdle();
    console.log(await output.textContent(), await rendered());
  }

  async function tapLabel(label, expected) {
    const position = await canvas.evaluate((el, text) => {
      const op = window.frameOps.map(line => line.split("\t")).find(p => p[0] === "T" && p[10] === text);
      if (!op) throw new Error("Missing button " + text);
      return {
        x: (+op[1] + 8) * el.clientWidth / el.dataset.logicalWidth,
        y: (+op[2] + 8) * el.clientHeight / el.dataset.logicalHeight,
      };
    }, label);
    await canvas.click({ position });
    await page.waitForFunction(value => document.querySelector("canvas").getAttribute("aria-label").startsWith(value), expected);
  }

  // 1. Favicon & Apple touch icon exist and return HTTP 200.
  for (const selector of ['link[rel="icon"]', 'link[rel="apple-touch-icon"]']) {
    const href = await page.locator(selector).getAttribute("href");
    assert.ok(href && !href.endsWith("osprey.png"), `unexpected icon href: ${href}`);
    const res = await page.request.get(new URL(href, page.url()).href);
    assert.equal(res.status(), 200, `${href} HTTP ${res.status()}`);
  }

  // 2. Startup, switching all 5 flavors, and Reset run precompiled starter WASM with ZERO compiler fetches.
  await waitIdle();
  const starter = await editor.inputValue();
  assert.match(starter, /stateful\(View\(/);
  assert.equal(await rendered(), "0 taps · +1 · Reset");
  const dartStarterOps = await drawOps();
  await tapLabel("+1", "1 tap");
  await tapLabel("Reset", "0 taps");
  for (const key of ["ts", "ml", "osp", "py", "dart"]) {
    await page.locator("label[for=" + key + "]").click();
    await waitIdle();
    assert.equal(await rendered(), "0 taps · +1 · Reset");
    assert.equal(await drawOps(), dartStarterOps, key + " starter draw ops differ from Dart");
    await tapLabel("+1", "1 tap");
    await tapLabel("Reset", "0 taps");
  }
  await reset.click();
  await waitIdle();
  assert.deepEqual(compilerRequests, [], "Compiler assets must not be fetched before Compile & Run: " + compilerRequests.join(", "));

  // 3. Second file tab exposes editable ui.dart (including flavorShell); editing ui.dart compiles live with ML!
  await page.locator("label[for=ml]").click();
  await waitIdle();
  await bridgeTab.click();
  await page.waitForFunction(() => !document.querySelector("#flavor-editor").readOnly, null, { timeout: 10000 });
  const originalBridge = await editor.inputValue();
  assert.match(originalBridge, /class StatefulState extends State<Stateful>/);
  assert.match(originalBridge, /Widget flavorShell\(/);
  assert.deepEqual(compilerRequests, [], "Opening ui.dart tab must not fetch compiler assets");

  // Edit only the field in ui.dart, leaving each tally's View.initial at zero.
  const countEdit = originalBridge.replace("int count = 0;", "int count = 26;");
  assert.notEqual(countEdit, originalBridge);
  await editor.fill(countEdit);
  assert.deepEqual(compilerRequests, [], "Typing must not load the compiler");
  for (const key of ["ml", "dart", "ts", "osp", "py"]) {
    if (key !== "ml") {
      await page.locator("label[for=" + key + "]").click();
      await waitIdle();
      assert.ok(await page.locator("#tally-file").isChecked());
      await bridgeTab.click();
    }
    assert.equal(await editor.inputValue(), countEdit);
    assert.equal(await rendered(), "0 taps · +1 · Reset");
    await action.click();
    await waitIdle();
    assert.equal(await rendered(), "26 taps · +1 · Reset", key + " " + await output.textContent());
    assert.match(await output.textContent(), /Compiled flavors\/\S+ and flavors\/ui\.dart/);
    await tapLabel("+1", "27 taps");
    await tapLabel("+1", "28 taps");
    await tapLabel("Reset", "0 taps");
    assert.equal(await rendered(), "0 taps · +1 · Reset");
  }
  await editor.fill(originalBridge);
  assert.equal(await page.locator("[data-compiler-badge]").textContent(), "Source changed");
  await editor.fill(countEdit);
  await page.locator("label[for=ml]").click();
  await waitIdle();
  const ml = await editor.inputValue();
  await build(ml.replace("initial = 0", "initial = 7"));
  assert.equal(await rendered(), "7 taps · +1 · Reset");
  await tapLabel("+1", "8 taps");
  await reset.click();
  await waitIdle();
  assert.equal(await editor.inputValue(), ml);
  await bridgeTab.click();
  assert.equal(await editor.inputValue(), countEdit);

  const editedBridge = originalBridge.replace("UiText(data: final data) => Text(data),", "UiText(data: final data) => Text('Bridge: $data'),");
  assert.notEqual(editedBridge, originalBridge);
  await build(editedBridge);
  assert.ok(compilerRequests.length > 0, "Expected browser compiler assets to load on Compile & Run");
  assert.equal(await rendered(), "Bridge: 0 taps · Bridge: +1 · Bridge: Reset");
  await tapLabel("Bridge: +1", "Bridge: 1 tap");
  await tapLabel("Bridge: Reset", "Bridge: 0 taps");

  // Broken or empty ui.dart shows ui.dart diagnostic, and Reset restores ui.dart (including from tally tab if emptied).
  await build("class BrokenBridge {");
  assert.match(await output.textContent(), /ui\.dart:/);
  assert.equal(await rendered(), "App preview");
  await build("");
  assert.match(await output.textContent(), /ui\.dart is empty/);
  assert.equal(await rendered(), "App preview");
  await tallyTab.click();
  await reset.click();
  await waitIdle();
  await bridgeTab.click();
  assert.equal(await editor.inputValue(), originalBridge);
  await tallyTab.click();

  // The Dart label and the shared field must both affect the same compiled frame.
  await page.locator("label[for=dart]").click();
  await waitIdle();
  await editor.fill(starter.replace("taps", "caps"));
  await bridgeTab.click();
  await build(originalBridge.replace("int count = 0;", "int count = 15;"));
  assert.equal(await rendered(), "15 caps · +1 · Reset");
  await tapLabel("+1", "16 caps");
  await tapLabel("Reset", "0 caps");
  await reset.click();
  await waitIdle();
  await tallyTab.click();

  // 4. Real clipboard paste of standalone Dart StatelessWidget with main()/runApp(), syntax error, empty editor.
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
  assert.match(await output.textContent(), /Compiled flavors\/tally\.dart in this browser/);
  assert.notEqual(await page.locator("[data-highlight] .keyword").first().evaluate(el => getComputedStyle(el).color),
    await page.locator("[data-highlight] .string").first().evaluate(el => getComputedStyle(el).color));
  await build("class Broken {");
  assert.match(await output.textContent(), /Line 1:/);
  assert.equal(await rendered(), "App preview");
  await build("");
  assert.match(await output.textContent(), /empty/);

  // 5. Standalone Dart StatefulWidget with private _ScoreState keeps state across taps.
  const counter = `import 'package:flutter/material.dart';

class Score extends StatefulWidget {
  const Score({super.key});
  @override
  State<Score> createState() => _ScoreState();
}

class _ScoreState extends State<Score> {
  int count = 5;
  @override
  Widget build(BuildContext _context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12.0,
    children: [
      Text(count == 1 ? '1 tap' : '$count taps'),
      ElevatedButton(onPressed: () => setState(() { count = count + 7; }), child: const Text('Go')),
      ElevatedButton(onPressed: () => setState(() { count = 0; }), child: const Text('Reset')),
    ],
  );
}

void main() => runApp(MaterialApp(home: Scaffold(body: Center(child: const Score()))));`;
  await build(counter);
  assert.match(await rendered(), /5 taps · Go · Reset/);
  for (const [label, expected] of [["Go", "12 taps"], ["Go", "19 taps"], ["Reset", "0 taps"]]) {
    await tapLabel(label, expected);
  }

  // 6. All four non-Dart flavors compile edits live in the browser and tap interactively.
  for (const key of ["ts", "ml", "osp", "py"]) {
    await page.locator("label[for=" + key + "]").click();
    await waitIdle();
    assert.ok(await page.locator("[data-highlight] span").count() > 3);
    await build((await editor.inputValue()).replace("Reset", "Restart"));
    assert.match(await rendered(), /0 taps · \+1 · Restart/);
    await tapLabel("+1", "1 tap");
    await tapLabel("Restart", "0 taps");
  }

  // 7. Drafts persist across tab switches and Reset restores Dart starter.
  await page.locator("label[for=dart]").click();
  await waitIdle();
  assert.equal(await editor.inputValue(), counter);
  await reset.click();
  await waitIdle();
  assert.equal(await editor.inputValue(), starter);
  assert.equal(await rendered(), "0 taps · +1 · Reset");

  await checkFiles(page, editor, starter, build, rendered, tapLabel, waitIdle);
  await checkCacheSkew(page.context(), page.url());
}

async function checkCacheSkew(context, url) {
  // Simulate a stale cached playground.js (no bridgeSource) + stale flosprey-bundle.json (no flavors/ui.dart).
  const page = await context.newPage();
  try {
    await page.addInitScript(() => {
      const origPost = Worker.prototype.postMessage;
      Worker.prototype.postMessage = function(msg, ...rest) {
        if (msg && typeof msg === "object" && "bridgeSource" in msg) {
          const stale = { ...msg };
          delete stale.bridgeSource;
          return origPost.call(this, stale, ...rest);
        }
        return origPost.call(this, msg, ...rest);
      };
    });
    await page.route("**/wasm/flosprey-bundle.json*", async route => {
      const res = await route.fetch();
      const body = await res.json();
      body.files = body.files.filter(([name]) => name !== "flavors/ui.dart");
      await route.fulfill({ response: res, body: JSON.stringify(body), contentType: "application/json" });
    });
    await page.goto(url);
    await page.waitForFunction(() => document.querySelector("progress").hidden, null, { timeout: 60000 });
    await page.locator("[data-action-compile]").click();
    await page.waitForFunction(() => document.querySelector("progress").hidden, null, { timeout: 120000 });
    assert.equal(await page.locator("canvas").getAttribute("aria-label"), "0 taps · +1 · Reset",
      "Cache-skew fallback failed: " + await page.locator("[data-playground-console]").textContent());
  } finally {
    await page.close();
  }
}

async function checkFiles(page, editor, starter, build, rendered, tapLabel, waitIdle) {
  const files = page.locator("[data-files] label");
  const dialog = page.getByRole("dialog");
  const name = dialog.locator("#filename");
  const tabs = () => files.allTextContents();
  async function change(action, filename) {
    await page.locator('[data-file-action="' + action + '"]').click();
    if (filename) await name.fill(filename);
    await dialog.locator("[type=submit]").click();
  }
  assert.deepEqual(await tabs(), ["tally.dart", "ui.dart"]);
  await change("Add", "../bad.dart");
  assert.ok(await dialog.isVisible());
  await name.fill("ui.dart");
  await dialog.locator("[type=submit]").click();
  assert.ok(await dialog.isVisible());
  await dialog.getByText("Cancel").click();
  await change("Add", "number.dart");
  await editor.fill("int startCount() => 41;");
  await change("Rename", "seed.dart");
  assert.equal(await editor.inputValue(), "int startCount() => 41;");
  await change("Add", "tick.dart");
  await editor.fill("int increment() => 3;");
  assert.deepEqual(await tabs(), ["tally.dart", "ui.dart", "seed.dart", "tick.dart"]);
  await page.locator("label[for=ml]").click();
  await waitIdle();
  assert.deepEqual(await tabs(), ["TallyMl.ospml", "ui.dart"]);
  await page.locator("label[for=dart]").click();
  await waitIdle();
  const source = "import 'seed.dart';\nimport 'tick.dart';\n" +
    starter.replace("initial: 0", "initial: startCount()").replace("satAdd(count, 1)", "satAdd(count, increment())");
  await build(source);
  assert.equal(await rendered(), "41 taps · +1 · Reset");
  await tapLabel("+1", "44 taps");
  await files.filter({ hasText: "seed.dart" }).click();
  await build("int startCount() => 19;");
  assert.equal(await rendered(), "19 taps · +1 · Reset");
  await build("int startCount() => ;");
  assert.match(await page.locator("[data-playground-console]").textContent(), /seed\.dart:1:/);
  await change("Delete");
  await files.filter({ hasText: "tick.dart" }).click();
  await change("Delete");
  assert.deepEqual(await tabs(), ["tally.dart", "ui.dart"]);
  await build(starter);
  assert.equal(await rendered(), "0 taps · +1 · Reset");
}

(async () => {
  const engine = process.env.PLAYWRIGHT_BROWSER || "chromium";
  const opts = { headless: true };
  if (process.env.PLAYWRIGHT_EXECUTABLE) opts.executablePath = process.env.PLAYWRIGHT_EXECUTABLE;
  const browser = await pw[engine].launch(opts);
  try {
    const context = await browser.newContext({ viewport: { width: 1440, height: 940 } });
    if (engine === "chromium") await context.grantPermissions(["clipboard-read", "clipboard-write"]);
    const page = await context.newPage();
    const unexpected = [];
    const compilerRequests = [];
    const versions = new Map();
    page.on("pageerror", error => unexpected.push(error.message));
    page.on("request", request => {
      const url = new URL(request.url());
      if (url.pathname.endsWith("/flavors.wasm") || request.method() !== "GET") unexpected.push(request.url());
      if (COMPILER_RE.test(url.pathname)) compilerRequests.push(url.pathname);
      const match = url.pathname.match(/\/wasm\/(playground\.js|playground-worker\.js|project\.js)$/);
      if (match) versions.set(match[1], url.searchParams.get("v") || "");
    });
    // Capture painted display-list ops from the worker to click painted button labels and check five-flavor parity.
    await page.addInitScript(() => {
      window.workerStackOverflows = 0;
      window.Worker = class extends Worker {
        constructor(...args) {
          super(...args);
          this.addEventListener("message", ({ data }) => {
            if (data.ops) window.frameOps = data.ops;
            if (data.stackOverflow) window.workerStackOverflows++;
          });
        }
      };
    });
    await page.goto(process.argv[2]);
    await run(page, engine, compilerRequests);
    assert.equal(await page.evaluate(() => window.workerStackOverflows), 0,
      "Browser compiler overflowed WebKit 512 KB Web Worker stack (fails on real iPhone Safari/Chrome)");
    for (const file of ["playground.js", "playground-worker.js", "project.js"]) {
      assert.ok(versions.get(file), `Expected non-empty ?v= cache revision on ${file}`);
    }
    assert.equal(new Set(versions.values()).size, 1,
      `Expected matching ?v= across playground assets, got ${JSON.stringify([...versions])}`);
    assert.deepEqual(unexpected, []);
    console.log(`playground.sh (${engine}): ALL PASS!`);
  } finally { await browser.close(); }
})();
NODE
