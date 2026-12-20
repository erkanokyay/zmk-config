#!/usr/bin/env bash
# Generates PNG images for each keymap layer into img/ AND rebuilds docs/tastenplan.html
# from docs/tastenplan.template.html so config/sofle_choc_pro.keymap stays the single source of truth.
# Requires: uv/uvx (or keymap-drawer on PATH), rsvg-convert (librsvg), python3 with pyyaml
set -euo pipefail
cd "$(dirname "$0")"

KEYMAP=config/sofle_choc_pro.keymap
LAYOUT=boards/arm/sofle_choc_pro/sofle_choc_pro-layouts.dtsi
TEMPLATE=docs/tastenplan.template.html
TASTENPLAN=docs/tastenplan.html

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

# Prefer keymap directly if installed (e.g. in CI), otherwise run via uvx
if command -v keymap >/dev/null 2>&1; then
  KD_BIN=(keymap)
else
  KD_BIN=(uvx --from keymap-drawer keymap)
fi

# 1. Config for PNG overview / per-layer graphics (img/*.png)
PNG_CFG="$TMP_DIR/png.yaml"
cat << 'CFG' > "$PNG_CFG"
parse_config:
  # Legends name the modifier roles, not the key codes. README.md explains the roles.
  raw_binding_map:
    "&hm LC(LA(LGUI)) ESCAPE": {t: ESC, h: WM}
    "&kp RGUI": APP
    "&kp RCTRL": CTRL
    "&kp RALT": ALT
    "&bt BT_SEL 0": "BT 1"
    "&bt BT_SEL 1": "BT 2"
    "&bt BT_SEL 2": "BT 3"
    "&bt BT_SEL 3": "BT 4"
    "&bt BT_SEL 4": "BT 5"
    "&out OUT_TOG": "USB/BT"
    "&bootloader": BOOT
    "&sys_reset": RESET
CFG

# 2. Config for embedded themeable SVGs in docs/tastenplan.html
HTML_CFG="$TMP_DIR/html.yaml"
cat << 'CFG' > "$HTML_CFG"
parse_config:
  raw_binding_map:
    "&hm LC(LA(LGUI)) ESCAPE": {t: ESC, h: WM}
    "&kp RGUI": APP
    "&kp RCTRL": CTRL
    "&kp RALT": ALT
    "&kp LSHFT": SHIFT
    "&kp RSHFT": SHIFT
    "&kp LSHIFT": SHIFT
    "&kp C_MUTE": MUTE
    "&kp C_PLAY": PLAY
    "&kp PSCRN": PRINT
    "&kp K_CMENU": MENU
    "&kp CLCK": CAPS
    "&kp LEFT": "←"
    "&kp DOWN": "↓"
    "&kp UP": "↑"
    "&kp RIGHT": "→"
    "&bt BT_CLR": "BT CLR"
    "&bt BT_SEL 0": "BT 1"
    "&bt BT_SEL 1": "BT 2"
    "&bt BT_SEL 2": "BT 3"
    "&bt BT_SEL 3": "BT 4"
    "&bt BT_SEL 4": "BT 5"
    "&out OUT_TOG": "USB/BT"
    "&ext_power EP_TOG": "EXT PWR"
    "&rgb_ug RGB_HUD": "HUE −"
    "&rgb_ug RGB_HUI": "HUE +"
    "&rgb_ug RGB_SAD": "SAT −"
    "&rgb_ug RGB_SAI": "SAT +"
    "&rgb_ug RGB_EFF": EFFEKT
    "&rgb_ug RGB_BRD": "HELL −"
    "&rgb_ug RGB_BRI": "HELL +"
    "&rgb_ug RGB_TOG": RGB
    "&bootloader": BOOT
    "&sys_reset": RESET
CFG

mkdir -p img
"${KD_BIN[@]}" -c "$PNG_CFG" parse -z "$KEYMAP" -o img/keymap.yaml

# Extract layer names dynamically from the parsed YAML
LAYERS=$(python3 -c "import yaml; data = yaml.safe_load(open('img/keymap.yaml')); print(' '.join(data.get('layers', {}).keys()))")

draw_png() {
  local out=$1; shift
  "${KD_BIN[@]}" -c "$PNG_CFG" draw -d "$LAYOUT" img/keymap.yaml "$@" -o "$TMP_DIR/$out.svg"
  rsvg-convert -z 2 -b white "$TMP_DIR/$out.svg" -o "img/$out.png"
  echo "Generated img/$out.png"
}

draw_png keymap
for layer in $LAYERS; do
  draw_png "keymap-$layer" -s "$layer"
done

# 3. Rebuild docs/tastenplan.html from docs/tastenplan.template.html
if [[ -f "$TEMPLATE" ]]; then
  HTML_YAML="$TMP_DIR/tastenplan.yaml"
  "${KD_BIN[@]}" -c "$HTML_CFG" parse -z "$KEYMAP" -o "$HTML_YAML"

  # On the default layer, show shifted underscore on minus and uppercase LOWER/RAISE labels
  # (keeping &mo unmapped in raw_binding_map preserves automatic "held" highlighting on layers)
  python3 - "$HTML_YAML" << 'PY'
import sys, yaml
from pathlib import Path

p = Path(sys.argv[1])
data = yaml.safe_load(p.read_text(encoding="utf-8"))
default = data.get("layers", {}).get("default")
if isinstance(default, list):
    if len(default) > 11 and default[11] == "-":
        default[11] = {"t": "-", "s": "_"}
    for i, key in enumerate(default):
        if key in ("lower", "raise"):
            default[i] = key.upper()
p.write_text(yaml.safe_dump(data, sort_keys=False, allow_unicode=True), encoding="utf-8")
PY

  for layer in default lower raise adjust; do
    "${KD_BIN[@]}" -c "$HTML_CFG" draw -d "$LAYOUT" "$HTML_YAML" -s "$layer" -o "$TMP_DIR/html-$layer.svg"
  done

  python3 - "$TEMPLATE" "$TASTENPLAN" "$TMP_DIR" << 'PY'
import re, sys
from pathlib import Path

template_path = Path(sys.argv[1])
out_path = Path(sys.argv[2])
tmp_dir = Path(sys.argv[3])

labels = {
    "default": "Tastaturebene Basis",
    "lower": "Tastaturebene LOWER",
    "raise": "Tastaturebene RAISE",
    "adjust": "Tastaturebene ADJUST",
}

html = template_path.read_text(encoding="utf-8")

for layer, aria_label in labels.items():
    svg = (tmp_dir / f"html-{layer}.svg").read_text(encoding="utf-8")
    # Strip inline <style> so tastenplan.html CSS variables (incl. dark mode) style the diagram
    svg = re.sub(r"<style>.*?</style>\s*", "", svg, count=1, flags=re.DOTALL)
    # Strip the top layer title text since each .board card already has an <h3> heading
    svg = re.sub(r'<text[^>]*class="label"[^>]*>.*?</text>\s*', "", svg, count=1, flags=re.DOTALL)
    # Crop the top 40px label margin and add accessibility attributes
    svg = re.sub(
        r"<svg\b[^>]*>",
        f'<svg viewBox="0 40 900 388" role="img" aria-label="{aria_label}" class="keymap" '
        f'xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink">',
        svg,
        count=1,
    )
    placeholder = f"<!-- KEYMAP_SVG:{layer} -->"
    if placeholder not in html:
        raise SystemExit(f"Missing placeholder {placeholder} in {template_path}")
    html = html.replace(placeholder, svg.strip(), 1)

out_path.write_text(html, encoding="utf-8")
print(f"Generated {out_path}")
PY
fi
