# Converts a phone 360° capture (equirectangular JPEG with GPano XMP) into a
# bundle-ready panorama: 4096x2048 WebP, rolled so the image centre faces
# north (yaw 0 = map up), with all EXIF/GPS metadata dropped.
# Clean-up: the stitching debris straight down (tripod/feet area) is replaced
# by a soft blurred floor cap, tones are levelled and the image is sharpened.
# Needs Pillow + numpy. Run from repo root:
#   python tools/prep_panorama.py <raw.jpg> assets/tour/panoramas/<id>.webp
# Prints the camera heading; the original image centre now sits at that yaw.
import re
import sys

import numpy as np
from PIL import Image, ImageFilter, ImageOps

W, H = 4096, 2048
CAP_START, CAP_FULL = -58.0, -72.0  # pitch (deg) where the nadir cap fades in / is opaque
POLE_START, POLE_FULL = -74.0, -84.0  # pitch (deg) where the cap fades to one flat colour


def _wrap_blur_x(a, radius):
    """Box blur along x with wrap-around (equirect columns are circular)."""
    c = np.cumsum(np.concatenate([a[:, -radius:], a, a[:, :radius]], axis=1), axis=1)
    c = np.concatenate([np.zeros_like(c[:, :1]), c], axis=1)
    return (c[:, 2 * radius + 1 :] - c[:, : -2 * radius - 1]) / (2 * radius + 1)


def nadir_cap(im):
    """Hide the stitching debris near the nadir. Near the pole an x-blur in
    equirect space is a blur around the point straight down, so the cap reads
    as a smooth circle of floor colour."""
    a = np.asarray(im, dtype=np.float32)
    y0 = int((90 - CAP_START) / 180 * H)
    y1 = int((90 - CAP_FULL) / 180 * H)
    region = a[y0:]
    soft = _wrap_blur_x(_wrap_blur_x(region, W // 16), W // 16)
    # Vertical smoothing too, so exposure steps between stitched frames melt.
    soft = np.asarray(Image.fromarray(soft.clip(0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(24)), np.float32)
    t = np.clip((np.arange(y0, H) - y0) / max(1, y1 - y0), 0, 1)
    t = (t * t * (3 - 2 * t))[:, None, None]  # smoothstep
    a[y0:] = region * (1 - t) + soft * t
    # The last few degrees become one flat colour (the clean floor ring just
    # above the cap); otherwise the x-blur shows as radial streaks at the pole.
    ring = a[y0 - H // 60 : y0].reshape(-1, 3).mean(axis=0)
    y2, y3 = int((90 - POLE_START) / 180 * H), int((90 - POLE_FULL) / 180 * H)
    t2 = np.clip((np.arange(y2, H) - y2) / max(1, y3 - y2), 0, 1)
    t2 = (t2 * t2 * (3 - 2 * t2))[:, None, None]
    a[y2:] = a[y2:] * (1 - t2) + ring * t2
    return Image.fromarray(a.clip(0, 255).astype(np.uint8))


def tone(im):
    """Level each image the same way: clip 0.5% tails without shifting hue,
    then lift dark captures toward a mid-grey average."""
    im = ImageOps.autocontrast(im, cutoff=0.5, preserve_tone=True)
    mean = np.asarray(im.convert('L'), np.float32).mean() / 255
    if mean < 0.42:
        g = np.log(0.42) / np.log(max(mean, 0.05))  # gamma that moves the mean to 0.42
        lut = [round(255 * (i / 255) ** g) for i in range(256)]
        im = im.point(lut * 3)
    return im


def main(src, dst):
    xmp = open(src, 'rb').read(400000)
    m = re.search(rb'PoseHeadingDegrees[=>"]+([\d.]+)', xmp)
    # shortcut: no GPano heading means no rotation; set yaw by eye in that case.
    heading = float(m.group(1)) if m else 0.0
    im = Image.open(src).convert('RGB').resize((W, H), Image.LANCZOS)
    im = nadir_cap(tone(im)).filter(ImageFilter.UnsharpMask(radius=1.6, percent=55, threshold=3))
    shift = round(heading / 360 * W) % W
    out = Image.new('RGB', (W, H))
    out.paste(im.crop((W - shift, 0, W, H)), (0, 0))
    out.paste(im.crop((0, 0, W - shift, H)), (shift, 0))
    out.save(dst, 'WEBP', quality=80, method=6)  # no exif= argument: metadata is not copied
    print(f'{dst}: heading {heading}')


if __name__ == '__main__':
    main(*sys.argv[1:3])
