// [WEB-FLAVORS] Compile the selected tally and its editable widget bridge on demand.
import { ImageStore, loadFonts, paintOps } from "./wonderous-host.js";
import { highlight } from "./highlight.js";

const root = document.querySelector("[data-playground-root]");
const find = selector => root.querySelector(selector);
const editor = find("[data-playground-editor]");
const layer = find("[data-highlight]");
const status = find("[data-playground-console]");
const badge = find("[data-compiler-badge]");
const canvas = find("canvas");
const progress = find("progress");
const link = find("[data-source-link]");
const run = find("[data-action-compile]");
const bridgeTab = find("#bridge-file");
const bridge = { path: "flavors/ui.dart", original: null, draft: null };
const width = Number(canvas.dataset.logicalWidth);
const height = Number(canvas.dataset.logicalHeight);
const ctx = canvas.getContext("2d");
const fonts = loadFonts();
const tabs = [...root.querySelectorAll('input[name="code"]')].map((input, id) => {
  const sample = find(`[data-snippet="${input.id}"]`);
  const path = sample.nextElementSibling.getAttribute("href");
  const original = sample.textContent.trim() + "\n";
  return { input, id, path, original, draft: original };
});

let active;
let worker;
let timer;
let tick;
let ops = [];
let pending = false;
let runId = 0;
let printed = "";
let starter, toolchain, bridgeLoad;
let previewMode;
// WebKit caps Web Worker pthread stacks at 512 KB, while its main thread has 8 MB.
// When a worker hits stack overflow during compilation, compile on the main thread and still execute inside the worker.
let compileOnMain = false;
const images = new ImageStore(paint);

async function loadAsset(path, parse) {
  const response = await fetch(new URL(path, import.meta.url));
  if (!response.ok) throw new Error(path + " HTTP " + response.status);
  return parse(response);
}

async function compileWasm(response) {
  if (WebAssembly.compileStreaming) {
    try { return await WebAssembly.compileStreaming(response.clone()); } catch { /* fallback when MIME != application/wasm */ }
  }
  return WebAssembly.compile(await response.arrayBuffer());
}

function loadToolchain() {
  return toolchain ??= Promise.all([
    loadAsset("./compiler/osprey-browser.wasm", compileWasm),
    loadAsset("./compiler/osprey_runtime_wasm_arc.wasm", r => r.arrayBuffer().then(b => new Uint8Array(b))),
    loadAsset("./flosprey-bundle.json", r => r.json()),
  ]).catch(error => {
    toolchain = undefined;
    throw error;
  });
}

function loadBridge() {
  return bridgeLoad ??= loadAsset("../" + bridge.path, r => r.text()).then(source => {
    bridge.original = bridge.draft = source;
  }).catch(error => {
    bridgeLoad = undefined;
    throw error;
  });
}

function paint() {
  const ratio = Math.min(devicePixelRatio, 3);
  canvas.width = width * ratio;
  canvas.height = height * ratio;
  ctx.setTransform(ratio, 0, 0, ratio, 0, 0);
  paintOps(ctx, ops, images, width, height);
  const labels = ops.filter(op => op.startsWith("T\t")).map(op => op.split("\t").slice(10).join("\t"));
  canvas.setAttribute("aria-label", labels.join(" · ") || "App preview");
}

function stop(note) {
  runId++;
  worker?.terminate();
  worker = null;
  clearTimeout(timer);
  cancelAnimationFrame(tick);
  pending = false;
  printed = "";
  progress.hidden = true;
  ops = [];
  paint();
  badge.textContent = note;
  status.textContent = note;
}

function select(tab) {
  active = tab;
  find("[data-tally-file]").textContent = tab.path.split("/").pop();
  showFile();
  startExample();
}

function openFile() { return bridgeTab.checked ? bridge : active; }

function showFile() {
  const file = openFile();
  editor.value = file.draft ?? "";
  editor.readOnly = file.draft === null;
  editor.placeholder = editor.readOnly ? "Loading ui.dart…" : "";
  editor.scrollTop = editor.scrollLeft = 0;
  link.href = file.path;
  link.textContent = file.path.split("/").pop() + " ↗";
  highlight(editor, layer, file === bridge ? "dart" : active.input.id);
  if (editor.readOnly) loadBridge().then(() => {
    if (openFile() === bridge) showFile();
  }).catch(error => {
    if (openFile() === bridge) editor.placeholder = error.message;
  });
}

function send(payload, transfer = []) {
  if (!worker || pending) return;
  pending = true;
  const timeout = payload.path || payload.wasmBytes ? 120000 : 5000;
  timer = setTimeout(() => stop("Execution timed out. Edit your program and try again."), timeout);
  worker.postMessage({ width, height, id: active.id, ...payload }, transfer);
}

function spawnWorker() {
  const next = new Worker(new URL("./playground-worker.js", import.meta.url), { type: "module" });
  next.onmessage = event => { if (worker === next) receive(event); };
  next.onerror = event => { if (worker === next) stop(event.message || "Cannot run the WebAssembly preview."); };
  return next;
}

function receive({ data }) {
  if (data.stackOverflow && !compileOnMain) {
    compileOnMain = true;
    compile();
    return;
  }
  if (data.error) {
    stop("Build or execution failed");
    status.textContent = data.error;
    return;
  }
  if ("text" in data) {
    printed += (printed ? "\n" : "") + data.text;
    if (progress.hidden) status.textContent += "\n" + data.text;
    return;
  }
  pending = false;
  clearTimeout(timer);
  if (!progress.hidden) {
    progress.hidden = true;
    badge.textContent = previewMode === "starter" ? "Running the example" : "Running your code";
    const starterStatus = active.draft === active.original && bridge.draft === bridge.original ? "Precompiled tally ready."
      : "Precompiled tally ready. Choose Compile & Run to run your draft.";
    status.textContent = (previewMode === "starter" ? starterStatus : "Compiled " + active.path + " in this browser.")
      + (printed ? "\n" + printed : "");
  }
  ops = data.ops;
  paint();
  if (data.scheduled) tick = requestAnimationFrame(() => send({}));
}

async function startExample() {
  stop("Loading the precompiled tally…");
  const current = runId;
  previewMode = "starter";
  progress.hidden = false;
  try {
    starter ??= loadAsset("./tally-starter.wasm", r => r.arrayBuffer());
    const wasmBytes = await starter;
    if (current !== runId) return;
    worker = spawnWorker();
    send({ wasmBytes });
  } catch (error) {
    starter = undefined;
    if (current === runId) stop(error.message || "Could not load the precompiled tally.");
  }
}

async function compile() {
  stop("Compiling " + active.path + " to WebAssembly…");
  const current = runId;
  const { path, draft: source } = active;
  previewMode = "editor";
  progress.hidden = false;
  let compiler, runtime, bundle;
  try {
    [[compiler, runtime, bundle]] = await Promise.all([loadToolchain(), loadBridge()]);
  } catch (error) {
    if (current === runId) stop(error.message || "Cannot load the browser compiler.");
    return;
  }
  if (current !== runId) return;
  const bridgeSource = bridge.draft;
  if (compileOnMain) {
    await new Promise(resolve => requestAnimationFrame(() => setTimeout(resolve, 0)));
    if (current !== runId) return;
    try {
      const [{ buildProject }, { compileProject }] = await Promise.all([
        import("./project.js"), import("./compiler/browser-compiler.js"),
      ]);
      if (current !== runId) return;
      const wasmBytes = await buildProject(compiler, runtime, bundle, path, source, compileProject, bridgeSource);
      if (current !== runId) return;
      worker = spawnWorker();
      send({ wasmBytes }, [wasmBytes.buffer]);
    } catch (error) {
      if (current === runId) {
        stop("Build or execution failed");
        status.textContent = error.message;
      }
    }
    return;
  }
  worker = spawnWorker();
  send({ source, path, compiler, runtime, bundle, bridgeSource });
}

canvas.addEventListener("click", event => {
  const box = canvas.getBoundingClientRect();
  const x = Math.round((event.clientX - box.left) * width * 1000 / box.width);
  const y = Math.round((event.clientY - box.top) * height * 1000 / box.height);
  send({ tap: [x, y] });
});
editor.addEventListener("input", () => {
  const file = openFile();
  file.draft = editor.value;
  highlight(editor, layer, file === bridge ? "dart" : active.input.id);
  if (previewMode === "editor" && !progress.hidden) startExample();
  else if (progress.hidden) status.textContent = "Source changed. Choose Compile & Run to update the preview.";
});
editor.addEventListener("scroll", () => {
  layer.scrollTop = editor.scrollTop;
  layer.scrollLeft = editor.scrollLeft;
});
for (const tab of tabs) tab.input.addEventListener("change", () => select(tab));
for (const tab of root.querySelectorAll('input[name="source-file"]')) tab.addEventListener("change", showFile);
find("[data-action-reset]").addEventListener("click", () => {
  const file = openFile();
  file.draft = file.original;
  showFile();
  startExample();
});
run.addEventListener("click", compile);
select(tabs.find(tab => tab.input.checked));
fonts.then(paint);
