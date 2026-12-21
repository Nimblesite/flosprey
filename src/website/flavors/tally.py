# osprey: flavor=python
# osprey: namespace=samples
# osprey: module=PyTally
from samples.Ui import stateful, View, Step

__all__ = ["tally"]


def label(count):
    return "1 tap" if count == 1 else f"{count} taps"


def tally():
    return stateful(View(initial=0, show=label, steps=[
        Step(label="+1", next=lambda n: satAdd(n, 1)),
        Step(label="Reset", next=lambda _: 0),
    ]))
