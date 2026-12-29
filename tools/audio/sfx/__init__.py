"""Sound effects. Importing the package fills the register in toolbox.EFFECTS."""
from . import bosses, desk, fight
from .toolbox import EFFECTS, render

__all__ = ["EFFECTS", "render", "bosses", "desk", "fight"]
