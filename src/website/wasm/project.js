// [WEB-FLAVORS] The active buffer is the only user file in a build. Other tabs keep their own drafts.
const literals = /\/\/[^\n]*|\/\*[\s\S]*?\*\/|'(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*"/g;

// Osprey #701: a private State cannot export snapshot functions to the frame host.
// Give only that identifier a fresh, same-width name inside the isolated build.
// Keep comments, strings, line numbers and the user's actual buffer intact.
function dartProgram(source) {
  const declarations = source.replace(literals, text => " ".repeat(text.length));
  const state = declarations.match(/\bclass\s+(\w+)\s+extends\s+State\s*</)?.[1];
  if (!state?.startsWith("_")) return { source, state };
  for (const letter of "ABCDEFGHIJKLMNOPQRSTUVWXYZ") {
    const alias = letter + state.slice(1);
    if (declarations.includes(alias)) continue;
    const tokens = new RegExp(literals.source + "|[a-zA-Z_$][\\w$]*", "g");
    return { state: alias, source: source.replace(tokens, token => token === state ? alias : token) };
  }
  throw new Error("Use a public name for the State class so the frame host can access it.");
}

// A pasted app's own State class keeps its count between frames; the shared tally keeps the Ui bridge's State.
// A program without main() is mounted the way every flavor's tally is.
function dartEntry(state, hasMain) {
  const type = state ? 'DartTally::' + state : 'Ui::StatefulState';
  const app = hasMain ? 'DartTally::main' : '\\() => Material::runApp (Ui::flavorShell (DartTally::tally ()))';
  return `namespace samples_wasm
import samples::DartTally
import samples::Ui
import flutter::Material
import flutter_wasm_request

mut snap = ${type}_empty ()

osprey_web_dispatch payload =
    req = flutter_wasm_request::parse payload
    handle flutter_wasm_request::KeepSnap
        keepSnap next => snap := next
    flutter_wasm_request::keptFrame (
        ${type}_scope, ${type}_restore, ${type}_snapshot, snap, req, ${app})

main () = 0
`;
}

export function projectFiles(files, path, source, bridgeSource) {
  if (!source.trim()) throw new Error("The editor is empty. Paste a program or press Reset.");
  if (!bridgeSource?.trim()) throw new Error("ui.dart is empty. Restore the bridge or enter its source.");
  if (!files.some(([name]) => name === path)) throw new Error("Missing project source: " + path);
  const dart = path.endsWith(".dart");
  const program = dart ? dartProgram(source) : { source };
  const entry = "flavors/wasm/entry.ospml";
  const bridge = "flavors/ui.dart";
  const shared = [path, entry, bridge];
  const hasMain = /\bmain\s*\(/.test(program.source.replace(literals, ""));
  return [...files.filter(([name]) => name !== bridge), [bridge, bridgeSource]]
    .filter(([name]) => !dart || !name.startsWith("flavors/") || shared.includes(name))
    .map(([name, original]) => {
      if (dart && name === entry) return [name, dartEntry(program.state, hasMain)];
      if (name !== path) return [name, original];
      const directives = original.split("\n").filter(line => /^(?:\/\/|#) osprey: (namespace|module)=/.test(line));
      return [name, [...directives, program.source].join("\n")];
    });
}

export function isStackOverflow(error) {
  return /call stack|too much recursion|stack overflow/i.test(error?.message || "");
}

export async function buildProject(compiler, runtime, bundle, path, source, compileProject, bridgeSource) {
  const files = projectFiles(bundle.files, path, source, bridgeSource);
  return compileProject(compiler, runtime, bundle.manifest, files).catch(error => {
    if (isStackOverflow(error)) throw error;
    const sourceFile = files.find(([name]) => name === path)[1];
    const offset = sourceFile.split("\n").length - source.split("\n").length;
    const diagnostic = error.message.replaceAll("/project/" + path + ":", "Editor:")
      .replace(/Editor:(\d+):/g, (_, line) => "Line " + Math.max(1, Number(line) - offset) + ":")
      .replaceAll("/project/flavors/ui.dart:", "ui.dart:");
    throw new Error(diagnostic);
  });
}
