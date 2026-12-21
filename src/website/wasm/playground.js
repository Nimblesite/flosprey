// [WEB-FLAVORS] Compile only the visible draft. The canvas belongs to the current build.
import { ImageStore, loadFonts, paintOps } from "./wonderous-host.js";
import { compileProject } from "./compiler/browser-compiler.js";
import { highlight } from "./highlight.js";
import { buildProject } from "./project.js";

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
const width = Number(canvas.dataset.logicalWidth);
const height = Number(canvas.dataset.logicalHeight);
const ctx = canvas.getContext("2d");
const fonts = loadFonts();
const tabs = [...root.querySelectorAll('input[name="code"]')].map((input, id) => {
  const sample = find(`[data-snippet="${input.id}"]`);
  const path = sample.nextElementSibling.getAttribute("href");
  const main = id === 0 ? "\n\nvoid main() => runApp(MaterialApp(\n  home: Scaffold(body: Center(child: tally())),\n));" : "";
  const original = sample.textContent.trim() + main + "\n";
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

const toolchain = Promise.all([
  loadAsset("./compiler/osprey-browser.wasm", compileWasm),
  loadAsset("./compiler/osprey_runtime_wasm_arc.wasm", r => r.arrayBuffer().then(b => new Uint8Array(b))),
  loadAsset("./flosprey-bundle.json", r => r.json()),
]);

function paint() {
  const ratio = Math.min(devicePixelRatio, 3);
  canvas.width = width * ratio;
  canvas.height = height * ratio;
  ctx.setTransform(ratio, 0, 0, ratio, 0, 0);
  paintOps(ctx, ops, images, width, height);
  const labels = ops.filter(op => op.startsWith("T\t")).map(op => op.split("\t").slice(10).join("\t"));
  canvas.setAttribute("aria-label", labels.join(" · ") || "Flutter preview");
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

function select(tab, autoRun = true) {
  active = tab;
  editor.value = tab.draft;
  editor.scrollTop = editor.scrollLeft = 0;
  link.href = tab.path;
  link.textContent = tab.path.split("/").pop() + " ↗";
  highlight(editor, layer, active.input.id);
  if (autoRun) compile();
  else stop("Press Compile & Run to build this source.");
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
  next.onmessage = receive;
  next.onerror = event => stop(event.message || "Cannot load the browser compiler.");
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
    badge.textContent = "Running your code";
    status.textContent = "Compiled " + active.path + " in this browser." + (printed ? "\n" + printed : "");
  }
  ops = data.ops;
  paint();
  if (data.scheduled) tick = requestAnimationFrame(() => send({}));
}

async function compile() {
  stop("Compiling " + active.path + " to WebAssembly…");
  const current = runId;
  const source = editor.value;
  progress.hidden = false;
  let compiler, runtime, bundle;
  try {
    [compiler, runtime, bundle] = await toolchain;
  } catch (error) {
    if (current === runId) stop(error.message || "Cannot load the browser compiler.");
    return;
  }
  if (current !== runId) return;
  if (compileOnMain) {
    await new Promise(resolve => requestAnimationFrame(() => setTimeout(resolve, 0)));
    if (current !== runId) return;
    try {
      const wasmBytes = await buildProject(compiler, runtime, bundle, active.path, source, compileProject);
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
  send({ source, path: active.path, compiler, runtime, bundle });
}

canvas.addEventListener("click", event => {
  const box = canvas.getBoundingClientRect();
  const x = Math.round((event.clientX - box.left) * width * 1000 / box.width);
  const y = Math.round((event.clientY - box.top) * height * 1000 / box.height);
  send({ tap: [x, y] });
});
editor.addEventListener("input", () => {
  active.draft = editor.value;
  highlight(editor, layer, active.input.id);
  if (worker) stop("Source changed. Compile & Run to update the preview.");
});
editor.addEventListener("scroll", () => {
  layer.scrollTop = editor.scrollTop;
  layer.scrollLeft = editor.scrollLeft;
});
editor.addEventListener("keydown", event => {
  if ((event.metaKey || event.ctrlKey) && event.key === "Enter") {
    event.preventDefault();
    compile();
  }
});
for (const tab of tabs) tab.input.addEventListener("change", () => select(tab));
find("[data-action-reset]").addEventListener("click", () => {
  active.draft = active.original;
  select(active);
});
run.addEventListener("click", compile);
select(tabs.find(tab => tab.input.checked));
fonts.then(paint);
