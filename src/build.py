"""Bundle the animation and scene into one offline HTML file."""

import json
from pathlib import Path

from scene import wide_scene

src = Path(__file__).resolve().parent
page = (src / "template.html").read_text(encoding="utf-8")
script = (src / "animation.js").read_text(encoding="utf-8")
data = json.dumps(wide_scene(), separators=(",", ":")).replace("<", r"\u003c")
bundle = "const [fixed, lamps, snow, colors, star] = " + data + ";\n" + script
(src.parent / "docs" / "index.html").write_text(
    page.replace("/* SCRIPT */", bundle), encoding="utf-8"
)
