# osprey: flavor=python
# osprey: namespace=samples
# osprey: module=PyTally
from samples.Ui import stateful, View, column, text, Button

__all__ = ["tally"]


def tally():
    return stateful(View(initial=0, build=lambda count: column([
        text("1 tap" if count == 1 else f"{count} taps"),
        Button(onPressed=lambda count: satAdd(count, 1), child=text("+1")),
        Button(onPressed=lambda _: 0, child=text("Reset")),
    ])))
