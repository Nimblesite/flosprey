// [WEB-FLAVORS] [FLUTTER-WASM-HOST] Interactive five-flavor playground: live Osprey-to-WASM compilation + Canvas 2D host.
import { mountWonderous } from "./wonderous-host.js";

const COMPILER_SOURCES = [
  {
    label: "local bundle",
    js: new URL("./compiler/browser-compiler.mjs", import.meta.url).href,
    compilerWasm: new URL("./compiler/osprey-browser.wasm", import.meta.url).href,
    runtimeWasm: new URL("./compiler/osprey_runtime_wasm_arc.wasm", import.meta.url).href,
  },
  {
    label: "ospreylang.dev",
    js: "https://www.ospreylang.dev/wasm/browser-compiler.mjs",
    compilerWasm: "https://www.ospreylang.dev/wasm/build/osprey-browser.wasm",
    runtimeWasm: "https://www.ospreylang.dev/wasm/build/osprey_runtime_wasm_arc.wasm",
  },
];

const FLAVORS = [
  { id: 0, key: "dart", label: "Dart", path: "flavors/tally.dart" },
  { id: 1, key: "ts", label: "TypeScript", path: "flavors/tally.ts" },
  { id: 2, key: "ml", label: "ML", path: "flavors/TallyMl.ospml" },
  { id: 3, key: "osp", label: "Default", path: "flavors/TallyDefault.osp" },
  { id: 4, key: "py", label: "Python", path: "flavors/tally.py" },
];

let compilerPromise = null;
let bundlePromise = null;

async function loadBundle() {
  if (!bundlePromise) {
    bundlePromise = fetch("wasm/flosprey-bundle.json").then((res) => {
      if (!res.ok) throw new Error(`HTTP ${res.status} loading wasm/flosprey-bundle.json`);
      return res.json();
    });
  }
  return bundlePromise;
}

async function loadCompiler() {
  if (compilerPromise) return compilerPromise;
  compilerPromise = (async () => {
    const errors = [];
    for (const src of COMPILER_SOURCES) {
      try {
        const probe = await fetch(src.js, { method: "HEAD" });
        if (!probe.ok) {
          errors.push(`${src.label}: HTTP ${probe.status}`);
          continue;
        }
        const [mod, compRes, rtRes] = await Promise.all([
          import(src.js),
          fetch(src.compilerWasm),
          fetch(src.runtimeWasm),
        ]);
        if (!compRes.ok || !rtRes.ok) {
          errors.push(`${src.label}: HTTP ${compRes.status}/${rtRes.status}`);
          continue;
        }
        const [compBytes, rtBytes] = await Promise.all([compRes.arrayBuffer(), rtRes.arrayBuffer()]);
        const compilerMod = await WebAssembly.compile(compBytes);
        return {
          label: src.label,
          compileProject: mod.compileProject,
          compilerMod,
          runtimeU8: new Uint8Array(rtBytes),
        };
      } catch (err) {
        errors.push(`${src.label}: ${err.message}`);
      }
    }
    throw new Error(errors.join("; "));
  })();
  return compilerPromise;
}

function extractCompiledWasm(result) {
  if (result instanceof Uint8Array) return { wasm: result, log: "" };
  if (result && result.wasm instanceof Uint8Array) return { wasm: result.wasm, log: result.stderr || result.log || "" };
  if (result && result.bytes instanceof Uint8Array) return { wasm: result.bytes, log: result.stderr || result.log || "" };
  if (result && result.ok === false) {
    throw new Error(result.stderr || result.error || result.diagnostics || "Compilation failed");
  }
  throw new Error("Browser compiler returned an unexpected output format");
}

async function initPlayground(root) {
  const editor = root.querySelector("[data-playground-editor]");
  const consoleEl = root.querySelector("[data-playground-console]");
  const badgeEl = root.querySelector("[data-compiler-badge]");
  const fileLink = root.querySelector("[data-source-link]");
  const compileBtn = root.querySelector("[data-action-compile]");
  const resetBtn = root.querySelector("[data-action-reset]");
  const stage = root.querySelector("[data-flosprey-playground]");
  const radios = [...root.querySelectorAll('input[name="code"]')];

  const initialSources = new Map();
  const drafts = new Map();
  for (const flavor of FLAVORS) {
    const pre = root.querySelector(`[data-snippet="${flavor.key}"]`);
    const text = pre ? pre.textContent.trim() : "";
    initialSources.set(flavor.key, text);
    drafts.set(flavor.key, text);
  }

  let active = FLAVORS[0];
  const log = (msg) => { if (consoleEl) consoleEl.textContent = msg; };
  const setBadge = (msg) => { if (badgeEl) badgeEl.textContent = msg; };

  // Mount pre-compiled five-flavor WebAssembly immediately so all 5 flavors run live on arrival.
  const host = await mountWonderous(stage, { radioName: "code" });

  function selectFlavor(key) {
    active = FLAVORS.find((f) => f.key === key) || FLAVORS[0];
    if (editor) editor.value = drafts.get(active.key) || "";
    if (fileLink) {
      fileLink.href = active.path;
      fileLink.textContent = `${active.path.replace(/^flavors\//, "")} ↗`;
    }
    if (host) host.setFlavor(active.id);
  }

  selectFlavor(radios.find((r) => r.checked)?.id || "dart");

  radios.forEach((radio) => {
    radio.addEventListener("change", () => {
      if (radio.checked) selectFlavor(radio.id);
    });
  });

  if (editor) {
    editor.addEventListener("input", () => {
      drafts.set(active.key, editor.value);
    });
    editor.addEventListener("keydown", (e) => {
      if ((e.metaKey || e.ctrlKey) && e.key === "Enter") {
        e.preventDefault();
        runCompile();
      }
    });
  }

  if (resetBtn) {
    resetBtn.addEventListener("click", () => {
      const orig = initialSources.get(active.key) || "";
      drafts.set(active.key, orig);
      if (editor) editor.value = orig;
      log(`Restored ${active.label} source (${active.path}).`);
    });
  }

  setBadge("5 flavors live in WASM · Click Compile & Run to recompile");
  log("All five flavors are running live in WebAssembly (wasm/flavors.wasm). Tap +1 or Reset on the canvas, or edit code and press Compile & Run (⌘/Ctrl+Enter).");

  async function runCompile() {
    if (!compileBtn) return;
    compileBtn.disabled = true;
    const started = performance.now();
    log(`Compiling ${active.label} (${active.path}) to WebAssembly in your browser…`);
    try {
      const [compiler, bundle] = await Promise.all([loadCompiler(), loadBundle()]);
      const editedFiles = bundle.files.map(([path, src]) => {
        const match = FLAVORS.find((f) => f.path === path);
        if (!match) return [path, src];
        const header = src.match(/^((?:\/\/|#)\s*osprey:[^\n]*\n)+/m)?.[0] || "";
        const body = drafts.get(match.key) || src;
        return [path, body.includes("osprey: namespace=") ? body : `${header}${body}`];
      });
      const result = await compiler.compileProject(
        compiler.compilerMod,
        compiler.runtimeU8,
        bundle.manifest,
        editedFiles
      );
      const { wasm, log: compilerLog } = extractCompiledWasm(result);
      if (host) {
        await host.reloadBytes(wasm);
        host.setFlavor(active.id);
      }
      const ms = Math.round(performance.now() - started);
      const kb = (wasm.byteLength / 1024).toFixed(0);
      setBadge(`Compiled live in ${ms} ms (${kb} KB)`);
      log(`Compiled ${active.label} → WebAssembly in ${ms} ms (${kb} KB).${compilerLog ? `\n${compilerLog}` : ""}`);
    } catch (err) {
      compilerPromise = null;
      log(`In-browser compiler unavailable (${err.message}).\nLive pre-compiled flavors.wasm remains interactive on the canvas; once ospreylang.dev publishes /wasm/browser-compiler.mjs + /wasm/build/{osprey-browser,osprey_runtime_wasm_arc}.wasm, Compile & Run builds your edits directly in the browser.`);
    } finally {
      compileBtn.disabled = false;
    }
  }

  if (compileBtn) compileBtn.addEventListener("click", runCompile);
}

document.querySelectorAll("[data-playground-root]").forEach((root) => {
  initPlayground(root);
});
