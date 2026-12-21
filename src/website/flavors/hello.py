# osprey: flavor=python
# osprey: namespace=samples
# osprey: module=PyView
from samples.Ui import center, text

__all__ = ["greeting"]

def greeting():
    return center(text("Hello, Osprey!"))
