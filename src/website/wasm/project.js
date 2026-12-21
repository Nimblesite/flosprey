// [WEB-FLAVORS] The active buffer, ui.dart and any user-added files are the user files in a build.
const literals = /\/\/[^\n]*|\/\*[\s\S]*?\*\/|'(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*"/g;
const comments = /\/\/[^\n]*|\/\*[\s\S]*?\*\//g;
const directiveRe = /^(?:\/\/|#) osprey: (namespace|module)=/;
const extraPathRe = /^flavors\/[a-zA-Z_]\w*\.(dart|ts|py|ospml|osp)$/;
const bridgeDirectives = "// osprey: namespace=samples\n// osprey: module=Ui";

// Osprey #701: a private State cannot export snapshot functions to the frame host.
// Give each private State a fresh, same-width public alias inside the isolated build,
// keeping comments, strings, line numbers and the user's actual buffer intact.
function rewriteDartStates(source) {
  const declarations = source.replace(literals, text => " ".repeat(text.length));
  const rawStates = [...declarations.matchAll(/\bclass\s+(\w+)\s+extends\s+State\s*</g)].map(match => match[1]);
  const taken = new Set(rawStates);
  let rewritten = source;
  const states = rawStates.map(name => {
    if (!name.startsWith("_")) return name;
    for (const letter of "ABCDEFGHIJKLMNOPQRSTUVWXYZ") {
      const alias = letter + name.slice(1);
      if (taken.has(alias) || declarations.includes(alias)) continue;
      taken.add(alias);
      const tokens = new RegExp(literals.source + "|[a-zA-Z_$][\\w$]*", "g");
      rewritten = rewritten.replace(tokens, token => token === name ? alias : token);
      return alias;
    }
    throw new Error("Use a public name for " + name + " so the frame host can access it.");
  });
  return { source: rewritten, states, declarations };
}

function dartProgram(source) {
  const { source: rewritten, states, declarations } = rewriteDartStates(source);
  const noComments = source.replace(comments, text => " ".repeat(text.length));
  const hasMain = /\bmain\s*\(/.test(declarations);
  const usesUi = !hasMain || /\bimport\s+['"](?:\.\/)?ui\.dart['"]/.test(noComments);
  return { source: rewritten, states, hasMain, usesUi };
}

function withDirectives(original, source) {
  const needed = original.split("\n").filter(line => directiveRe.test(line));
  const missing = needed.filter(line => !source.includes(line));
  return missing.length ? [...missing, source].join("\n") : source;
}

function moduleName(path) {
  const stem = path.split("/").pop().replace(/\.[^.]+$/, "");
  return stem.split("_").filter(Boolean).map(p => p[0].toUpperCase() + p.slice(1)).join("") || "Extra";
}

function withExtraDirectives(path, source) {
  const ext = path.split(".").pop();
  const prefix = ext === "py" ? "#" : "//";
  if (ext !== "dart" && ext !== "ts" && ext !== "py") return source;
  const needed = [];
  if (ext === "ts") needed.push(["flavor", `${prefix} osprey: flavor=typescript`]);
  if (ext === "py") needed.push(["flavor", `${prefix} osprey: flavor=python`]);
  needed.push(["namespace", `${prefix} osprey: namespace=samples`], ["module", `${prefix} osprey: module=${moduleName(path)}`]);
  const missing = needed.filter(([key]) => !new RegExp(`^(?://|#) osprey: ${key}=`, "m").test(source)).map(([, line]) => line);
  return missing.length ? [...missing, source].join("\n") : source;
}

function declaredModule(path, source) {
  return source.match(/^(?:\/\/|#) osprey: module=([A-Za-z_]\w*)/m)?.[1] ?? moduleName(path);
}

function appendManifest(manifest, key, paths) {
  if (!paths.length || !manifest) return manifest;
  return manifest.replace(new RegExp(`^(${key}\\s*=\\s*\\[)([^\\]]*)(\\])`, "m"), (_, open, body, close) => {
    const added = paths.filter(p => !body.includes(JSON.stringify(p))).map(p => JSON.stringify(p));
    if (!added.length) return open + body + close;
    return open + (body.trim() ? body.trimEnd() + ", " : "") + added.join(", ") + close;
  });
}

function normalizeExtras(extraFiles, reserved) {
  const seen = new Set(reserved.map(p => p.toLowerCase()));
  return (extraFiles || []).map(([extraPath, extraSource]) => {
    if (typeof extraPath !== "string" || !extraPathRe.test(extraPath)) {
      throw new Error("Invalid extra file path: " + extraPath);
    }
    const lower = extraPath.toLowerCase();
    if (seen.has(lower)) throw new Error("Duplicate file path: " + extraPath);
    seen.add(lower);
    return [extraPath, String(extraSource ?? "")];
  });
}

function keptDispatch(imports, types, app) {
  if (!types.length) {
    return `${imports}\n\nosprey_web_dispatch payload =\n    req = flutter_wasm_request::parse payload\n    flosprey_display_list::boundary (\\() => flutter_wasm_request::renderFrame (req, ${app}))\n\nmain () = 0\n`;
  }
  if (types.length === 1) {
    const type = types[0];
    return `${imports}\n\nmut snap = ${type}_empty ()\n\nosprey_web_dispatch payload =\n    req = flutter_wasm_request::parse payload\n    handle flutter_wasm_request::KeepSnap\n        keepSnap next => snap := next\n    flutter_wasm_request::keptFrame (\n        ${type}_scope, ${type}_restore, ${type}_snapshot, snap, req, ${app})\n\nmain () = 0\n`;
  }
  const snaps = types.map((type, i) => `mut snap${i} = ${type}_empty ()`).join("\n");
  const last = types.length - 1;
  const steps = [`step${last} (req, start) =\n    handle flutter_wasm_request::KeepSnap\n        keepSnap next => snap${last} := next\n    flutter_wasm_request::keptFrame (${types[last]}_scope, ${types[last]}_restore, ${types[last]}_snapshot, snap${last}, req, start)`];
  for (let i = last - 1; i >= 0; i--) {
    steps.push(`step${i} (req, start) =\n    handle flutter_wasm_request::KeepSnap\n        keepSnap next => snap${i} := next\n    ${types[i]}_scope (\\() =>\n        _ = ${types[i]}_restore snap${i}\n        drawn = step${i + 1} (req, start)\n        _ = perform flutter_wasm_request::KeepSnap.keepSnap (${types[i]}_snapshot ())\n        drawn)`);
  }
  return `${imports}\n\n${snaps}\n\n${steps.join("\n\n")}\n\nosprey_web_dispatch payload =\n    req = flutter_wasm_request::parse payload\n    flosprey_display_list::boundary (\\() => step0 (req, ${app}))\n\nmain () = 0\n`;
}

// Keep every user State class (and Ui::StatefulState when ui.dart is used) across frames.
// Standalone pasted Dart apps with main() and no ui.dart import stay isolated from ui.dart symbols.
function dartEntry({ states, hasMain, usesUi }, extraStates = []) {
  const types = [
    ...(usesUi ? ["Ui::StatefulState"] : []),
    ...states.map(name => "DartTally::" + name),
    ...extraStates.map(([mod, name]) => `${mod}::${name}`),
  ];
  const extraImports = [...new Set(extraStates.map(([mod]) => "import samples::" + mod))];
  const app = hasMain ? "DartTally::main" : "\\() => Material::runApp (Ui::flavorShell (DartTally::tally ()))";
  const imports = [
    "namespace samples_wasm",
    "import samples::DartTally",
    ...(usesUi ? ["import samples::Ui", "import flutter::Material"] : []),
    ...extraImports,
    "import flutter_wasm_request",
    ...(types.length !== 1 ? ["import flosprey_display_list"] : []),
  ].join("\n");
  return keptDispatch(imports, types, app);
}

export function usesBridge(path, source) {
  return !path.endsWith(".dart") || dartProgram(source).usesUi;
}

function buildExtraEntries(extras) {
  const extraStates = [];
  const entries = extras.map(([extraPath, extraSource]) => {
    if (!extraPath.endsWith(".dart")) return [extraPath, withExtraDirectives(extraPath, extraSource)];
    const { source: rewritten, states } = rewriteDartStates(extraSource);
    const built = withExtraDirectives(extraPath, rewritten);
    const mod = declaredModule(extraPath, built);
    for (const state of states) extraStates.push([mod, state]);
    return [extraPath, built];
  });
  return { entries, extraStates };
}

function manifestWithExtras(manifest, usesUi, extraPaths) {
  let next = usesUi ? manifest : manifest.replace(/"flavors\/ui\.dart",\s*/g, "");
  next = appendManifest(next, "source_roots", extraPaths);
  next = appendManifest(next, "dart_sources", extraPaths.filter(p => p.endsWith(".dart")));
  next = appendManifest(next, "typescript_sources", extraPaths.filter(p => p.endsWith(".ts")));
  return appendManifest(next, "python_sources", extraPaths.filter(p => p.endsWith(".py")));
}

export function projectSpec(manifest, files, path, source, bridgeSource, extraFiles = []) {
  if (!source.trim()) throw new Error("The editor is empty. Paste a program or press Reset.");
  if (!files.some(([name]) => name === path)) throw new Error("Missing project source: " + path);
  const dart = path.endsWith(".dart");
  const program = dart ? dartProgram(source) : { source, states: [], hasMain: false, usesUi: true };
  const entry = "flavors/wasm/entry.ospml", bridge = "flavors/ui.dart";
  const bundledBridge = files.find(([name]) => name === bridge)?.[1];
  const resolvedBridge = bridgeSource ?? bundledBridge;
  if (program.usesUi && !resolvedBridge?.trim()) throw new Error("ui.dart is empty. Restore the bridge or enter its source.");
  const extras = normalizeExtras(extraFiles, [bridge, entry, ...files.map(([n]) => n).filter(n => n.startsWith("flavors/"))]);
  const { entries: extraEntries, extraStates } = buildExtraEntries(extras);
  const extraPaths = extras.map(([p]) => p);
  const shared = [...(program.usesUi ? [path, entry, bridge] : [path, entry]), ...extraPaths];
  const baseFiles = files.filter(([name]) => name !== bridge);
  if (program.usesUi) baseFiles.push([bridge, withDirectives(bundledBridge ?? bridgeDirectives, resolvedBridge)]);
  const nextFiles = [
    ...baseFiles.filter(([name]) => !dart || !name.startsWith("flavors/") || shared.includes(name)).map(([name, orig]) =>
      dart && name === entry ? [name, dartEntry(program, extraStates)] : name === path ? [name, withDirectives(orig, program.source)] : [name, orig]),
    ...extraEntries,
  ];
  return { manifest: manifestWithExtras(manifest, program.usesUi, extraPaths), files: nextFiles };
}

export function projectFiles(files, path, source, bridgeSource, extraFiles = []) {
  return projectSpec("", files, path, source, bridgeSource, extraFiles).files;
}

export function isStackOverflow(error) {
  return /call stack|too much recursion|stack overflow/i.test(error?.message || "");
}

function adjustLines(text, marker, label, built, raw) {
  const offset = typeof built === "string" && typeof raw === "string"
    ? built.split("\n").length - raw.split("\n").length : 0;
  return text.replaceAll(marker, "__MARK__:").replace(/__MARK__:(\d+):/g, (_, line) => label + Math.max(1, Number(line) - offset) + ":");
}

async function fallbackBridge(files, path, source, bridgeSource) {
  if (bridgeSource != null || !usesBridge(path, source)) return bridgeSource;
  const bundled = files.find(([name]) => name === "flavors/ui.dart")?.[1];
  if (bundled?.trim()) return bundled;
  if (typeof fetch !== "function") return bridgeSource;
  const response = await fetch(new URL("../flavors/ui.dart", import.meta.url));
  return response.ok ? response.text() : bridgeSource;
}

export async function buildProject(compiler, runtime, bundle, path, source, compileProject, bridgeSource, extraFiles = []) {
  const effectiveBridge = await fallbackBridge(bundle.files, path, source, bridgeSource);
  const { manifest, files } = projectSpec(bundle.manifest, bundle.files, path, source, effectiveBridge, extraFiles);
  return compileProject(compiler, runtime, manifest, files).catch(error => {
    if (isStackOverflow(error)) throw error;
    const builtMain = files.find(([name]) => name === path)?.[1];
    const builtUi = files.find(([name]) => name === "flavors/ui.dart")?.[1];
    let diagnostic = adjustLines(error.message, "/project/" + path + ":", "Line ", builtMain, source);
    diagnostic = adjustLines(diagnostic, "/project/flavors/ui.dart:", "ui.dart:", builtUi, effectiveBridge);
    for (const [extraPath, extraSource] of extraFiles || []) {
      const builtExtra = files.find(([name]) => name === extraPath)?.[1];
      diagnostic = adjustLines(diagnostic, "/project/" + extraPath + ":", extraPath.split("/").pop() + ":", builtExtra, extraSource);
    }
    throw new Error(diagnostic);
  });
}
