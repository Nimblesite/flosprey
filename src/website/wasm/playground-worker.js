// Compile and run user code off the UI thread. Each Run gets a fresh worker and guest.
import { runModule } from "./compiler/wasi-shim.js";
import { buildProject, isStackOverflow } from "./project.js";

let guest;
let ops = [];
let scheduled = false;
const decoder = new TextDecoder();

async function asset(path) {
  const response = await fetch(new URL(path, import.meta.url));
  if (!response.ok) throw new Error(path + " HTTP " + response.status);
  return response;
}

function message(ptr) {
  const bytes = new Uint8Array(guest.memory.buffer);
  const end = bytes.indexOf(0, ptr);
  if (end < 0) throw new Error("Incomplete display command");
  return decoder.decode(bytes.subarray(ptr, end));
}

const host = {
  attach(exports) { guest = exports; },
  imports: { osprey_web: {
    command(ptr) {
      const command = message(ptr);
      if (command === "B") ops = [];
      else if (!command.startsWith("M\t")) ops.push(command);
      return 0n;
    },
    render(ptr) { scheduled = message(ptr) === "1"; return 0n; },
  } },
};

async function compile({ path, source, compiler, runtime, bundle, wasmBytes, bridgeSource, extraFiles }) {
  if (wasmBytes) {
    await runModule(wasmBytes, text => postMessage({ text }), "", undefined, host);
    return;
  }
  const { compileProject } = await import("./compiler/browser-compiler.js");
  const [mod, rt, bnd] = compiler && runtime && bundle ? [compiler, runtime, bundle] : await Promise.all([
    asset("compiler/osprey-browser.wasm").then(response => response.arrayBuffer()).then(bytes => WebAssembly.compile(bytes)),
    asset("compiler/osprey_runtime_wasm_arc.wasm").then(response => response.arrayBuffer()).then(b => new Uint8Array(b)),
    asset("flosprey-bundle.json").then(response => response.json()),
  ]);
  const bytes = await buildProject(mod, rt, bnd, path, source, compileProject, bridgeSource, extraFiles);
  await runModule(bytes, text => postMessage({ text }), "", undefined, host);
}

function frame({ id, width, height, tap, drag }) {
  const fields = [width * 1000, height * 1000, tap ? 1 : 0, ...(tap || [0, 0]), Math.round(performance.now()), ...(drag || [0, 0, 0]), id];
  const data = new TextEncoder().encode(fields.join("\t") + "\0");
  const ptr = Number(guest.osp_alloc(BigInt(data.length)));
  new Uint8Array(guest.memory.buffer, ptr, data.length).set(data);
  const result = guest.osprey_web_dispatch(ptr);
  guest.osp_release(ptr);
  if (result < 0 || !ops.length) throw new Error("No frame rendered. Check that main calls runApp.");
  postMessage({ ops, scheduled });
}

self.onmessage = async ({ data }) => {
  try {
    if (data.path || data.wasmBytes) await compile(data);
    frame(data);
  } catch (error) {
    if (isStackOverflow(error) && data.path && !data.wasmBytes) {
      postMessage({ stackOverflow: true });
      return;
    }
    postMessage({ error: error.message });
  }
};
