// [WEB-FLAVORS] Compile only the visible draft. The canvas belongs to the current build.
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
const images = new ImageStore(paint);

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
  worker?.terminate();
  worker = null;
  clearTimeout(timer);
  cancelAnimationFrame(tick);
  pending = false;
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

function send(payload) {
  if (!worker || pending) return;
  pending = true;
  timer = setTimeout(() => stop("Execution timed out. Edit your program and try again."), payload.path ? 120000 : 5000);
  worker.postMessage({ width, height, id: active.id, ...payload });
}

function receive({ data }) {
  if (data.error) {
    stop("Build or execution failed");
    status.textContent = data.error;
    return;
  }
  if ("text" in data) { status.textContent += "\n" + data.text; return; }
  pending = false;
  clearTimeout(timer);
  if (!progress.hidden) {
    progress.hidden = true;
    badge.textContent = "Running your code";
    status.textContent = "Compiled " + active.path + " in this browser.";
  }
  ops = data.ops;
  paint();
  if (data.scheduled) tick = requestAnimationFrame(() => send({}));
}

function compile() {
  stop("Compiling " + active.path + " to WebAssembly…");
  progress.hidden = false;
  worker = new Worker(new URL("./playground-worker.js", import.meta.url), { type: "module" });
  worker.onmessage = receive;
  worker.onerror = event => stop(event.message || "Cannot load the browser compiler.");
  send({ source: editor.value, path: active.path });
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
