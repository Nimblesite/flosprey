// osprey: flavor=typescript
// osprey: namespace=samples
// osprey: module=TsTally
import { stateful, column, text, elevatedButton } from "./ui";

export function tally() {
  return stateful({
    initial: 0,
    build: (count) => column([
      text(count === 1 ? "1 tap" : `${count} taps`),
      elevatedButton({ onPressed: (count) => satAdd(count, 1), child: text("+1") }),
      elevatedButton({ onPressed: (_) => 0, child: text("Reset") }),
    ]),
  });
}
