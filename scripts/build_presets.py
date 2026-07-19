from __future__ import annotations

import json
from pathlib import Path

from PIL import Image, ImageOps


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "source" / "banner.png"
OUTPUT_ROOT = ROOT / "presets"
BANNER_SIZE = (2240, 1600)
IMMERSIVE_SIZE = (2560, 1440)
SOURCE_EXPECTED_SIZE = (1942, 809)
VARIANTS = json.loads(r"""[
  {
    "slug": "preset-kungfu-football-banner",
    "name": "功夫女足 · 今日开踢",
    "brandSubtitle": "KUNGFU · FOOTBALL · DREAM",
    "tagline": "做人如果没有梦想，跟咸鱼有什么分别",
    "quote": "开球前，先把梦想踢进现实",
    "statusText": "状态满满",
    "appearance": "auto",
    "focusX": 0.76,
    "focusY": 0.82,
    "safeArea": "left",
    "taskMode": "banner",
    "composition": "banner",
    "canvasColor": "#fff3c8",
    "maxImageHeightRatio": 0.62,
    "palette": {
      "background": "#fff6da",
      "panel": "#fffdf2",
      "panelAlt": "#e9f0cf",
      "accent": "#e2a837",
      "accentAlt": "#ffd36e",
      "secondary": "#2f8f67",
      "highlight": "#2d4776",
      "text": "#3c3322",
      "muted": "#766a50",
      "line": "rgba(166, 126, 44, .32)"
    }
  },
  {
    "slug": "preset-kungfu-football",
    "name": "功夫女足",
    "brandSubtitle": "KUNGFU · FOOTBALL · DREAM",
    "tagline": "做人如果没有梦想，跟咸鱼有什么分别",
    "quote": "功夫女足",
    "statusText": "KUNGFU FOOTBALL ONLINE",
    "appearance": "auto",
    "focusX": 0.7,
    "focusY": 0.5,
    "safeArea": "left",
    "taskMode": "ambient",
    "composition": "immersive",
    "canvasColor": "#fff6da",
    "maxImageHeightRatio": 0.62,
    "palette": {
      "background": "#fff6da",
      "panel": "#fffdf2",
      "panelAlt": "#e9f0cf",
      "accent": "#e2a837",
      "accentAlt": "#ffd36e",
      "secondary": "#2f8f67",
      "highlight": "#2d4776",
      "text": "#3c3322",
      "muted": "#766a50",
      "line": "rgba(166, 126, 44, .32)"
    }
  }
]""")


def hex_to_rgb(value: str) -> tuple[int, int, int]:
    value = value.strip().lstrip("#")
    if len(value) != 6:
        raise ValueError(f"Invalid color: {value!r}")
    return tuple(int(value[index : index + 2], 16) for index in (0, 2, 4))


def flatten_rgba(image: Image.Image, fill: str) -> Image.Image:
    rgba = image.convert("RGBA")
    canvas = Image.new("RGBA", rgba.size, (*hex_to_rgb(fill), 255))
    canvas.alpha_composite(rgba)
    return canvas


def compose_banner(source: Image.Image, config: dict[str, object]) -> Image.Image:
    target_width, target_height = BANNER_SIZE
    source = flatten_rgba(source, str(config["canvasColor"]))
    max_height = round(target_height * float(config.get("maxImageHeightRatio", 0.62)))
    aspect = source.width / source.height
    full_width_height = round(source.height * target_width / source.width)
    if aspect >= 1.45 and full_width_height <= max_height:
        width = target_width
        height = full_width_height
        x = 0
    else:
        scale = min(target_width / source.width, max_height / source.height)
        width = max(1, round(source.width * scale))
        height = max(1, round(source.height * scale))
        safe_area = str(config.get("safeArea", "left"))
        if safe_area == "left":
            x = target_width - width
        elif safe_area == "right":
            x = 0
        else:
            x = round((target_width - width) * float(config.get("focusX", 0.5)))
        x = max(0, min(target_width - width, x))
    y = target_height - height
    resized = source.resize((width, height), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", BANNER_SIZE, (*hex_to_rgb(str(config["canvasColor"])), 255))
    canvas.alpha_composite(resized, (x, y))
    return canvas.convert("RGB")


def compose_immersive(source: Image.Image, config: dict[str, object]) -> Image.Image:
    flattened = flatten_rgba(source, str(config.get("canvasColor", "#ffffff"))).convert("RGB")
    return ImageOps.fit(
        flattened,
        IMMERSIVE_SIZE,
        method=Image.Resampling.LANCZOS,
        centering=(float(config.get("focusX", 0.5)), float(config.get("focusY", 0.5))),
    ).convert("RGB")


def compose_variant(source: Image.Image, config: dict[str, object]) -> Image.Image:
    if config["composition"] == "banner":
        return compose_banner(source, config)
    if config["composition"] == "immersive":
        return compose_immersive(source, config)
    raise ValueError(f"Unknown composition: {config['composition']!r}")


def build_theme(config: dict[str, object]) -> dict[str, object]:
    return {
        "schemaVersion": 1,
        "id": config["slug"],
        "name": config["name"],
        "brandSubtitle": config["brandSubtitle"],
        "tagline": config["tagline"],
        "projectPrefix": "选择项目 · ",
        "projectLabel": '◉  选择项目',
        "statusText": config["statusText"],
        "quote": config["quote"],
        "image": "background.jpg",
        "appearance": config["appearance"],
        "art": {
            "focusX": config["focusX"],
            "focusY": config["focusY"],
            "safeArea": config["safeArea"],
            "taskMode": config["taskMode"],
        },
        "colors": config["palette"],
    }


def main() -> None:
    if not SOURCE.exists():
        raise SystemExit(f"Source image not found: {SOURCE}")

    OUTPUT_ROOT.mkdir(parents=True, exist_ok=True)
    with Image.open(SOURCE) as opened:
        opened.load()
        if SOURCE_EXPECTED_SIZE is not None and opened.size != SOURCE_EXPECTED_SIZE:
            raise SystemExit(f"Unexpected source size: {opened.size}; expected {SOURCE_EXPECTED_SIZE}")
        source = opened.convert("RGBA")

        for config in VARIANTS:
            theme_dir = OUTPUT_ROOT / config["slug"]
            theme_dir.mkdir(parents=True, exist_ok=True)
            image = compose_variant(source, config)
            theme = build_theme(config)
            image_path = theme_dir / "background.jpg"
            json_path = theme_dir / "theme.json"
            image.save(image_path, quality=94, subsampling=0, optimize=True)
            json_path.write_text(json.dumps(theme, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
            print(f"wrote {image_path}")
            print(f"wrote {json_path}")


if __name__ == "__main__":
    main()
