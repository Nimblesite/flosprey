// osprey: flavor=typescript
// osprey: namespace=samples
// osprey: module=TsTally
import { stateful } from "./ui";

function label(count) {
  return count === 1 ? "1 tap" : `${count} taps`;
}

export function tally() {
  return stateful({
    initial: 0,
    show: label,
    steps: [
      { label: "+1", next: (n) => satAdd(n, 1) },
      { label: "Reset", next: (_) => 0 },
    ],
  });
}
