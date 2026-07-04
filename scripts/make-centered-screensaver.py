import argparse
from pathlib import Path

from PIL import Image, ImageFilter, ImageOps


def build(input_path: Path, output_path: Path, width: int, height: int) -> None:
    img = Image.open(input_path).convert("L")
    w, h = img.size
    pixels = img.load()
    mask = Image.new("L", img.size, 0)
    mask_pixels = mask.load()

    for y in range(40, h - 40):
        for x in range(40, w - 40):
            if pixels[x, y] < 120:
                mask_pixels[x, y] = 255

    mask = mask.filter(ImageFilter.MedianFilter(3))
    bbox = mask.getbbox()
    if not bbox:
        raise SystemExit("No dark artwork detected.")

    pad = 24
    left = max(bbox[0] - pad, 0)
    top = max(bbox[1] - pad, 0)
    right = min(bbox[2] + pad, w)
    bottom = min(bbox[3] + pad, h)

    art_mask = mask.crop((left, top, right, bottom))
    art = Image.new("RGBA", art_mask.size, (0, 0, 0, 0))
    art.putalpha(art_mask.point(lambda p: 255 if p > 0 else 0))

    target_w = int(width * 0.60)
    target_h = max(1, round(art.height * (target_w / art.width)))
    art = art.resize((target_w, target_h), Image.Resampling.LANCZOS)

    canvas = Image.new("RGBA", (width, height), (245, 245, 245, 255))
    pos = ((width - target_w) // 2, (height - target_h) // 2)
    canvas.alpha_composite(art, pos)

    output_path.parent.mkdir(parents=True, exist_ok=True)
    flat = ImageOps.posterize(canvas.convert("L"), 4)
    flat.save(output_path)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("input", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--width", type=int, default=600)
    parser.add_argument("--height", type=int, default=800)
    args = parser.parse_args()
    build(args.input, args.output, args.width, args.height)


if __name__ == "__main__":
    main()

