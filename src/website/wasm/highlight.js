// Mirror the editable buffer as text nodes. Never interpret pasted source as HTML.
const words = new Set(("abstract and as assert async await base break case catch class const continue def default del do effect elif else enum except export extends extern factory false final finally fn for from fun function get global handle hide if " +
  "implements import in interface is lambda late let match mixin mut namespace new nonlocal not of on operator or override part pass perform pub public raise readonly rethrow return sealed set show static super switch this throw true try type typedef var where while with yield None True False").split(" "));
const primitives = new Set(["int", "double", "bool", "num", "void", "dynamic", "string", "number", "boolean", "any", "unknown", "never", "undefined"]);

function kind(token) {
  if (words.has(token)) return "keyword";
  if (primitives.has(token) || /^[@A-Z]/.test(token)) return "type";
  if (/^(?:#|\/\/|\/\*)/.test(token)) return "comment";
  if (/^(?:[frbFRB]?['"`])/.test(token)) return "string";
  if (/^[0-9]/.test(token)) return "number";
  return "";
}

export function highlight(editor, layer, flavor) {
  const comment = flavor === "py" ? "#[^\\n]*" : "\\/\\/[^\\n]*";
  const token = new RegExp(comment + /|\/\*[\s\S]*?\*\/|[frbFRB]?'''[\s\S]*?'''|[frbFRB]?"""[\s\S]*?"""|[frbFRB]?'(?:\\.|[^'\\\n])*'|[frbFRB]?"(?:\\.|[^"\\\n])*"|`(?:\\.|[^`\\])*`|\b\d+(?:\.\d+)?\b|@?\w+/g.source, "g");
  const fragment = document.createDocumentFragment();
  const source = editor.value;
  let start = 0;
  for (const match of source.matchAll(token)) {
    const color = kind(match[0]);
    if (!color) continue;
    const span = document.createElement("span");
    span.className = color;
    span.textContent = match[0];
    fragment.append(source.slice(start, match.index), span);
    start = match.index + match[0].length;
  }
  fragment.append(source.slice(start) + "\n");
  layer.replaceChildren(fragment);
  layer.scrollTop = editor.scrollTop;
  layer.scrollLeft = editor.scrollLeft;
}
