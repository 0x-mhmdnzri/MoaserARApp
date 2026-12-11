# Converts a phone 360° capture (equirectangular JPEG with GPano XMP) into a
# bundle-ready panorama: 4096x2048 WebP, rolled so the image centre faces
# north (yaw 0 = map up), with all EXIF/GPS metadata dropped.
# Needs Pillow. Run from repo root:
#   python tools/prep_panorama.py <raw.jpg> assets/tour/panoramas/<id>.webp
# Prints the camera heading; the original image centre now sits at that yaw.
import re
import sys

from PIL import Image

W, H = 4096, 2048


def main(src, dst):
    xmp = open(src, 'rb').read(400000)
    m = re.search(rb'PoseHeadingDegrees[=>"]+([\d.]+)', xmp)
    # shortcut: no GPano heading means no rotation; set yaw by eye in that case.
    heading = float(m.group(1)) if m else 0.0
    im = Image.open(src).convert('RGB').resize((W, H), Image.LANCZOS)
    shift = round(heading / 360 * W) % W
    out = Image.new('RGB', (W, H))
    out.paste(im.crop((W - shift, 0, W, H)), (0, 0))
    out.paste(im.crop((0, 0, W - shift, H)), (shift, 0))
    out.save(dst, 'WEBP', quality=78, method=6)  # no exif= argument: metadata is not copied
    print(f'{dst}: heading {heading}')


if __name__ == '__main__':
    main(*sys.argv[1:3])
