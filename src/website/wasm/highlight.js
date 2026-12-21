// Mirror the editable buffer as text nodes. Never interpret pasted source as HTML.
const words = new Set(("abstract as async await break case catch class const def else enum export extends false final fn for from fun function if " +
  "implements import in interface is late let match mut new null of override public return static super switch this throw true try type var void while with yield lambda None True False").split(" "));

function kind(token) {
  if (words.has(token)) return "keyword";
  if (/^(?:#|\/\/|\/\*)/.test(token)) return "comment";
  if (/^['"`]/.test(token)) return "string";
  if (/^[0-9]/.test(token)) return "number";
  if (/^[@A-Z]/.test(token)) return "type";
  return "";
}

export function highlight(editor, layer, flavor) {
  const comment = flavor === "py" ? "#[^\\n]*" : "\\/\\/[^\\n]*";
  const token = new RegExp(comment + /|\/\*[\s\S]*?\*\/|'(?:\\.|[^'\\\n])*'|"(?:\\.|[^"\\\n])*"|`(?:\\.|[^`\\])*`|@?\w+/g.source, "g");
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
