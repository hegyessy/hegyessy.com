"""Install Equity in the published site only, after the Git checkout."""
import base64
import os
from pathlib import Path

public = Path("public")
fonts = public / "fonts"
fonts.mkdir(exist_ok=True)
faces = []
for name, weight, style in [
    ("regular", 400, "normal"),
    ("bold", 700, "normal"),
    ("italic", 400, "italic"),
    ("bold_italic", 700, "italic"),
]:
    key = f"EQUITY_{name.upper()}_BASE64"
    data = base64.b64decode(os.environ[key], validate=True)
    if data[:4] != b"wOF2" or int.from_bytes(data[8:12], "big") != len(data):
        raise ValueError(f"Invalid WOFF2 file in {key}")
    filename = f"equity_a_{name}.woff2"
    (fonts / filename).write_bytes(data)
    faces.append(
        f'@font-face{{font-family:"Equity Web";font-weight:{weight};'
        f'font-style:{style};font-display:swap;src:url("/fonts/{filename}") format("woff2")}}'
    )

with (public / "static/built/tailwind.css").open("a") as css:
    css.write("\n" + "\n".join(faces) + "\n")
