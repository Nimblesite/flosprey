// osprey: flavor=typescript
// osprey: namespace=samples
// osprey: module=TsTally
import { stateful, column, text, button } from "./ui";

export function tally() {
  return stateful({ initial: 0, build: (count) => column([
    text(count === 1 ? "1 tap" : `${count} taps`),
    button({ onPressed: (count) => satAdd(count, 1), child: text("+1") }),
    button({ onPressed: (_) => 0, child: text("Reset") }),
  ]) });
}
