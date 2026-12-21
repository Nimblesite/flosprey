// [WEB-FLAVORS] Compile the selected tally and its editable widget bridge on demand.
import { ImageStore, loadFonts, paintOps } from "./wonderous-host.js";
import { highlight } from "./highlight.js";
import { usesBridge } from "./project.js";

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
const fileTabs = find("[data-files]");
const dialog = find(".file-dialog");
const filename = find("#filename");
const bridge = { path: "flavors/ui.dart", original: null, draft: null };
const width = Number(canvas.dataset.logicalWidth);
const height = Number(canvas.dataset.logicalHeight);
const ctx = canvas.getContext("2d");
const fonts = loadFonts();
const tabs = [...root.querySelectorAll('input[name="code"]')].map((input, id) => {
  const sample = find(`[data-snippet="${input.id}"]`);
  const path = sample.nextElementSibling.getAttribute("href");
  const original = sample.textContent.trim() + "\n";
  return { input, id, path, original, draft: original, extras: [] };
});

let active;
let selected;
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
  renderTabs(tab);
  startExample();
}

function renderTabs(current) {
  fileTabs.replaceChildren(fileTabs.querySelector("legend"));
  for (const [index, file] of [active, bridge, ...active.extras].entries()) {
    const input = document.createElement("input");
    const id = ["tally-file", "bridge-file"][index] ?? "extra-" + index;
    Object.assign(input, { id, type: "radio", name: "source-file", className: "sr", checked: file === current });
    const label = document.createElement("label");
    label.htmlFor = id;
    label.textContent = file.path.split("/").pop();
    input.addEventListener("change", () => showFile(file));
    fileTabs.append(input, label);
  }
  showFile(current);
}

function revealTab() {
  const tab = fileTabs.querySelector(":checked + label");
  const bounds = fileTabs.getBoundingClientRect();
  const label = tab.getBoundingClientRect();
  if (label.left < bounds.left || label.right > bounds.right) {
    fileTabs.scrollLeft += label.left - bounds.left - 4;
  }
}

function showFile(file) {
  selected = file;
  link.hidden = active.extras.includes(file);
  find("[data-file-tools]").hidden = !link.hidden;
  revealTab();
  editor.value = file.draft ?? "";
  editor.readOnly = file.draft === null;
  editor.placeholder = editor.readOnly ? "Loading ui.dart…" : "";
  editor.scrollTop = editor.scrollLeft = 0;
  link.href = file.path;
  link.textContent = file.path.split("/").pop() + " ↗";
  highlight(editor, layer, file.path.split(".").pop());
  if (editor.readOnly) loadBridge().then(() => {
    if (selected === bridge) showFile(bridge);
  }).catch(error => {
    if (selected === bridge) editor.placeholder = error.message;
  });
}

function openDialog(action) {
  const deleting = action === "Delete";
  dialog.dataset.action = action;
  filename.value = action === "Add" ? "" : selected.path.split("/").pop();
  filename.placeholder = "helper." + active.path.split(".").pop();
  filename.setCustomValidity("");
  filename.disabled = filename.hidden = deleting;
  find("label[for=filename]").hidden = find("#file-help").hidden = deleting;
  find("#file-heading").textContent = deleting ? "Delete " + filename.value + "?" : action + " file";
  dialog.querySelector("[type=submit]").textContent = action;
  dialog.showModal();
  if (deleting) find("[data-cancel]").focus();
  else filename.select();
}

function fileError(path, action) {
  if (!/^flavors\/[a-zA-Z_]\w*\.(dart|ts|py|ospml|osp)$/.test(path)) {
    return "Use letters, numbers or underscores and a supported extension. Start with a letter or underscore.";
  }
  const reserved = [...tabs, bridge, ...active.extras];
  if (reserved.some(file => !(action === "Rename" && file === selected) && file.path.toLowerCase() === path.toLowerCase())) {
    return "This file name is already in use.";
  }
  return "";
}

function changeFile(action, path) {
  let next = selected;
  if (action === "Add") {
    next = { path, draft: "", original: "" };
    active.extras.push(next);
  } else if (action === "Rename") {
    selected.path = path;
  } else {
    active.extras.splice(active.extras.indexOf(selected), 1);
    next = active;
  }
  dialog.close();
  renderTabs(next);
  sourceChanged();
  editor.focus();
}

for (const button of root.querySelectorAll("[data-file-action]")) {
  button.addEventListener("click", () => openDialog(button.dataset.fileAction));
}
find("[data-cancel]").addEventListener("click", () => dialog.close());
filename.addEventListener("input", () => filename.setCustomValidity(""));
dialog.querySelector("form").addEventListener("submit", event => {
  event.preventDefault();
  const action = dialog.dataset.action;
  const path = "flavors/" + filename.value.trim();
  if (action !== "Delete") {
    filename.setCustomValidity(fileError(path, action));
    if (!filename.reportValidity()) return;
  }
  changeFile(action, path);
});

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

function buildFiles() {
  const files = previewMode === "standalone" ? [active] : [active, bridge];
  return new Intl.ListFormat("en").format([...files, ...active.extras].map(file => file.path));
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
    const starterStatus = !active.extras.length && active.draft === active.original && bridge.draft === bridge.original ? "Precompiled tally ready."
      : "Precompiled tally ready. Choose Compile & Run to run your draft.";
    status.textContent = (previewMode === "starter" ? starterStatus : "Compiled " + buildFiles() + " in this browser.")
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
  stop("Preparing build…");
  const current = runId;
  const { path, draft: source } = active;
  const extraFiles = active.extras.map(file => [file.path, file.draft]);
  progress.hidden = false;
  let compiler, runtime, bundle;
  try {
    previewMode = usesBridge(path, source) ? "editor" : "standalone";
    badge.textContent = status.textContent = "Compiling " + buildFiles() + " to WebAssembly…";
    [[compiler, runtime, bundle]] = await Promise.all([
      loadToolchain(), previewMode === "editor" ? loadBridge() : null,
    ]);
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
      const wasmBytes = await buildProject(compiler, runtime, bundle, path, source, compileProject, bridgeSource, extraFiles);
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
  send({ source, path, compiler, runtime, bundle, bridgeSource, extraFiles });
}

canvas.addEventListener("click", event => {
  const box = canvas.getBoundingClientRect();
  const x = Math.round((event.clientX - box.left) * width * 1000 / box.width);
  const y = Math.round((event.clientY - box.top) * height * 1000 / box.height);
  send({ tap: [x, y] });
});
editor.addEventListener("input", () => {
  selected.draft = editor.value;
  highlight(editor, layer, selected.path.split(".").pop());
  sourceChanged();
});
function sourceChanged() {
  if (previewMode !== "starter" && !progress.hidden) startExample();
  else if (progress.hidden) {
    badge.textContent = "Source changed";
    status.textContent = "Choose Compile & Run to update the preview.";
  }
}
editor.addEventListener("scroll", () => {
  layer.scrollTop = editor.scrollTop;
  layer.scrollLeft = editor.scrollLeft;
});
for (const tab of tabs) tab.input.addEventListener("change", () => select(tab));
find("[data-action-reset]").addEventListener("click", () => {
  selected.draft = selected.original;
  if (selected !== bridge && bridge.original !== null && !bridge.draft?.trim()) {
    bridge.draft = bridge.original;
  }
  showFile(selected);
  startExample();
});
run.addEventListener("click", compile);
loadBridge().catch(() => {});
select(tabs.find(tab => tab.input.checked));
new ResizeObserver(revealTab).observe(fileTabs);
fonts.then(paint);
