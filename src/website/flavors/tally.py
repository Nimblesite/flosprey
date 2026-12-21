# osprey: flavor=python
# osprey: namespace=samples
# osprey: module=PyTally
from samples.Ui import stateful, View, column, text, Button

__all__ = ["tally"]


def label(count):
    return "1 tap" if count == 1 else f"{count} taps"


def tally():
    return stateful(View(initial=0, build=lambda count: column([
        text(label(count)),
        Button(onPressed=lambda n: satAdd(n, 1), child=text("+1")),
        Button(onPressed=lambda _: 0, child=text("Reset")),
    ])))
