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

function dartEntry(state) {
  const prelude = 'namespace samples_wasm\nimport samples::DartTally\nimport flutter_wasm_request\n';
  if (!state) return prelude + `import flosprey_display_list

osprey_web_dispatch payload =
    req = flutter_wasm_request::parse payload
    flosprey_display_list::boundary (\\() => flutter_wasm_request::renderFrame (req, DartTally::main))

main () = 0
`;
  const type = 'DartTally::' + state;
  return prelude + `
mut snap = ${type}_empty ()

osprey_web_dispatch payload =
    req = flutter_wasm_request::parse payload
    handle flutter_wasm_request::KeepSnap
        keepSnap next => snap := next
    flutter_wasm_request::keptFrame (
        ${type}_scope, ${type}_restore, ${type}_snapshot, snap, req, DartTally::main)

main () = 0
`;
}

export function projectFiles(files, path, source) {
  if (!source.trim()) throw new Error("The editor is empty. Paste a program or press Reset.");
  if (!files.some(([name]) => name === path)) throw new Error("Missing project source: " + path);
  const dart = path.endsWith(".dart");
  const program = dart ? dartProgram(source) : { source };
  const entry = "flavors/wasm/entry.ospml";
  return files.filter(([name]) => !dart || !name.startsWith("flavors/") || name === path || name === entry)
    .map(([name, original]) => {
      if (dart && name === entry) return [name, dartEntry(program.state)];
      if (name !== path) return [name, original];
      const directives = original.split("\n").filter(line => /^(?:\/\/|#) osprey: (namespace|module)=/.test(line));
      return [name, [...directives, program.source].join("\n")];
    });
}

export function isStackOverflow(error) {
  return /call stack|too much recursion|stack overflow/i.test(error?.message || "");
}

export async function buildProject(compiler, runtime, bundle, path, source, compileProject) {
  const files = projectFiles(bundle.files, path, source);
  return compileProject(compiler, runtime, bundle.manifest, files).catch(error => {
    if (isStackOverflow(error)) throw error;
    const sourceFile = files.find(([name]) => name === path)[1];
    const offset = sourceFile.split("\n").length - source.split("\n").length;
    const diagnostic = error.message.replaceAll("/project/" + path + ":", "Editor:")
      .replace(/Editor:(\d+):/g, (_, line) => "Line " + Math.max(1, Number(line) - offset) + ":");
    throw new Error(diagnostic);
  });
}
