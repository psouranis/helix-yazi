"""Builds Yazi's themes: themes.py <Yazi's config folder>

Each theme is Catppuccin Mocha (flavor.toml, the glow style and the official
code colours) with its colours swapped for those below. The names are Helix's,
so `:theme <name>` there matches. F3 in Yazi picks one (keymap.toml).
"""

import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
DEFAULT = "mocha-dark"

# Catppuccin's colour names, which the templates are written in.
MOCHA = dict(
    base="1e1e2e", mantle="181825", surface0="313244", surface1="45475a", surface2="585b70",
    overlay0="6c7086", overlay1="7f849c", overlay2="9399b2", subtext0="a6adc8", subtext1="bac2de",
    text="cdd6f4", lavender="b4befe", blue="89b4fa", sapphire="74c7ec", sky="89dceb", teal="94e2d5",
    green="a6e3a1", yellow="f9e2af", peach="fab387", maroon="eba0ac", red="f38ba8", mauve="cba6f7",
    pink="f5c2e7", flamingo="f2cdcd", rosewater="f5e0dc", bar="5b4a8a",
)  # fmt: skip
GREYS = "surface0 surface1 surface2 overlay0 overlay1 overlay2 subtext0 subtext1".split()

# Per theme: the interface's colours, then what differs in code. "blue" is the
# main accent (folders, borders, the mode) and "bar" the line under the cursor.
# In code: mauve = keywords, blue = functions, green = strings, yellow = types,
# peach = numbers, maroon = parameters, lavender = fields, sky and teal =
# operators, overlay2 = comments.
THEMES = {
    "mocha-learn": ({}, {}),
    "mocha-dark": (dict(base="121212", text="cdd6f4", bar="4b3d75"), {}),
    "tokyonight": (
        dict(base="1a1b26", text="c0caf5", red="f7768e", green="9ece6a", yellow="e0af68", blue="7aa2f7",
             mauve="bb9af7", pink="bb9af7", teal="7dcfff", peach="ff9e64", bar="33467c"),
        dict(mauve="9d7cd8", yellow="2ac3de", sky="89ddff", teal="89ddff", maroon="e0af68", lavender="73daca", overlay2="565f89"),
    ),
    "rose_pine": (
        dict(base="191724", text="e0def4", red="eb6f92", green="9ccfd8", yellow="f6c177", blue="c4a7e7",
             mauve="ebbcba", pink="ebbcba", teal="9ccfd8", peach="f6c177", bar="4a4166"),
        dict(mauve="3e8fb0", blue="ebbcba", green="f6c177", yellow="9ccfd8", sky="908caa", teal="908caa", maroon="c4a7e7", lavender="9ccfd8", overlay2="6e6a86"),
    ),
    "kanagawa": (
        dict(base="1f1f28", text="dcd7ba", red="e46876", green="98bb6c", yellow="e6c384", blue="7e9cd8",
             mauve="957fb8", pink="d27e99", teal="7aa89f", peach="ffa066", bar="2d4f67"),
        dict(yellow="7aa89f", peach="d27e99", sky="c0a36e", teal="c0a36e", maroon="b8b4d0", lavender="e6c384", overlay2="727169"),
    ),
    "aura-dark": (
        dict(base="15141b", text="edecee", red="ff6767", green="61ffca", yellow="ffca85", blue="a277ff",
             mauve="f694ff", pink="f694ff", teal="82e2ff", peach="ffca85", bar="3d375e"),
        dict(mauve="a277ff", blue="ffca85", yellow="82e2ff", peach="61ffca", sky="a277ff", teal="a277ff", maroon="edecee", lavender="f694ff", overlay2="6d6d6d"),
    ),
    "carbonfox": (
        dict(base="161616", text="f2f4f8", red="ee5396", green="25be6a", yellow="08bdba", blue="78a9ff",
             mauve="be95ff", pink="ff7eb6", teal="33b1ff", peach="3ddbd9", bar="2f4a78"),
        dict(blue="8cb6ff", sky="b6b8bb", teal="b6b8bb", maroon="33b1ff", lavender="78a9ff", overlay2="738091"),
    ),
    "gruvbox_material_dark_hard": (
        dict(base="1d2021", text="d4be98", red="ea6962", green="a9b665", yellow="d8a657", blue="7daea3",
             mauve="d3869b", pink="d3869b", teal="89b482", peach="e78a4e", bar="504945"),
        dict(mauve="ea6962", blue="a9b665", green="89b482", peach="d3869b", sky="e78a4e", teal="e78a4e", maroon="d4be98", lavender="7daea3", overlay2="928374"),
    ),
    "fleet_dark": (
        dict(base="181818", text="d1d1d1", red="ff5269", green="a8cc7c", yellow="ebc88d", blue="87c3ff",
             mauve="af9cff", pink="e394dc", teal="82d2ce", peach="f8ab17", bar="194176"),
        dict(mauve="82d2ce", blue="ebc88d", green="e394dc", yellow="87c3ff", peach="ebc88d", sky="d1d1d1", teal="d1d1d1", maroon="d1d1d1", lavender="af9cff", overlay2="898989"),
    ),
    "vesper": (
        dict(base="101010", text="ffffff", red="ff8080", green="99ffe4", yellow="ffc799", blue="ffc799",
             mauve="99ffe4", pink="ffc799", teal="99ffe4", peach="ff8080", bar="45403a"),
        dict(mauve="a0a0a0", peach="ffc799", sky="a0a0a0", teal="a0a0a0", maroon="ffffff", lavender="ffffff", overlay2="8b8b8b"),
    ),
}  # fmt: skip


def mix(a, b, part):
    """The colour `part` of the way from a to b."""
    pairs = ((int(a[i : i + 2], 16), int(b[i : i + 2], 16)) for i in (0, 2, 4))
    return "".join(f"{round(x + (y - x) * part):02x}" for x, y in pairs)


def full(ui):
    """All of Catppuccin's names for a theme: its greys are steps from the background to the text."""
    if not ui:
        return MOCHA
    base, text = ui["base"], ui["text"]
    greys = {name: mix(base, text, (i + 1) / 9) for i, name in enumerate(GREYS)}
    c = {**MOCHA, **greys, "mantle": mix(base, "000000", 0.2), **ui}
    if c["pink"] != MOCHA["pink"]:
        c.update(lavender=c["blue"], sapphire=c["teal"], sky=c["teal"], maroon=c["red"], flamingo=c["pink"], rosewater=text)
    return c


def swap(template, colours):
    new = {f"#{old}": f"#{colours[name]}" for name, old in MOCHA.items()}
    return re.sub("#[0-9a-fA-F]{6}", lambda m: new.get(m[0].lower(), m[0]), template)


def main():
    config = Path(sys.argv[1])
    flavors = config / "flavors"
    look = (HERE / "flavor.toml").read_text()
    glow = (HERE / "glow-catppuccin-mocha.json").read_text()
    code = (flavors / "catppuccin-mocha.yazi/tmtheme.xml").read_text()
    for name, (ui, syntax) in THEMES.items():
        folder = flavors / f"{name}.yazi"
        folder.mkdir(exist_ok=True)
        colours = full(ui)
        (folder / "flavor.toml").write_text(swap(look, colours))
        (folder / "glow.json").write_text(swap(glow, colours))
        (folder / "tmtheme.xml").write_text(swap(code, {**colours, **syntax}))
        (folder / "theme.toml").write_text(f'[flavor]\ndark = "{name}"\nlight = "{name}"\n')

    # The theme in use is a link to its theme.toml: keep the one that was picked.
    current = config / "theme.toml"
    if not (current.is_symlink() and current.resolve().parent.parent == flavors.resolve() and current.exists()):
        if current.exists() and not current.is_symlink():
            current.rename(config / "theme.toml.bak")
        current.unlink(missing_ok=True)
        current.symlink_to(f"flavors/{DEFAULT}.yazi/theme.toml")
    print(f"{len(THEMES)} themes; in use: {current.resolve().parent.stem}")


main()
