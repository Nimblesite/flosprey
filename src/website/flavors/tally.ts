// osprey: flavor=typescript
// osprey: namespace=samples
// osprey: module=TsTally
import { stateful, column, text, elevatedButton } from "./ui";

function label(count) {
  return count === 1 ? "1 tap" : `${count} taps`;
}

export function tally() {
  return stateful({
    initial: 0,
    build: (count) => column([
      text(label(count)),
      elevatedButton({ onPressed: (n) => satAdd(n, 1), child: text("+1") }),
      elevatedButton({ onPressed: (_) => 0, child: text("Reset") }),
    ]),
  });
}
