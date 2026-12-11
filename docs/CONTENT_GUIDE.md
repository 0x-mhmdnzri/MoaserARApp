# Content guide

All tour content lives in data files. Changing content needs no code change.

| File | Purpose |
|---|---|
| `assets/tour/tour.json` | Nodes, hotspots, artworks (schema: `docs/tour.schema.json`) |
| `assets/tour/assets_manifest.json` | One license record per asset |
| `assets/tour/panoramas/` | Bundled images |

A remote tour can replace the bundled one at build time:
`flutter build apk --dart-define=TOUR_URL=https://example.org/tour.json`.
The app caches it on disk and falls back to the bundled tour when offline or when the remote file is corrupt.

## 1. Sourcing panoramas (in priority order)

1. **Your own capture** inside the museum, with written permission from TMOCA. Best quality and clear rights.
2. **Official TMOCA material**, only if their terms allow reuse. Keep the permission text or link.
3. **Wikimedia Commons** or other CC0 / CC-BY / CC-BY-SA sources. Copy author, license and source URL exactly from the file page.
4. **Never** download or scrape Google Maps / Street View / Arts & Culture imagery. Link out only.

Artworks are often still under copyright, even when the photo of the room is free. Hide artwork images until rights are confirmed (see §5).

## 2. Capture and format

- Equirectangular, **exactly 2:1**. Recommended **4096×2048** (max 8192×4096; large images can fail on older GPUs).
- WebP (quality ~78), sRGB, no EXIF/GPS. Target ≤ 1.5 MB per panorama.
- Horizon level. Yaw 0 = image centre column = north (map up), so the compass is right. Phone captures are rotated that way by `tools/prep_panorama.py` (§6).
- No 360° image for a spot? Use `"panorama_type": "flat_photo"` with any aspect ratio. It is shown with pan/zoom, and hotspots use the same coordinates.

## 3. Naming

`f<floor>_p<NN>.webp`, lower case, ASCII: `f1_p01.webp`, `f2_p03.webp`. Node `id` uses the same stem.

## 4. Adding a node

1. Put the image in `assets/tour/panoramas/` (or host it and use an `https://` URI).
2. Add a node to `tour.json`:
   - `panorama_uri`: `asset:assets/tour/panoramas/<file>` or `https://…`.
   - `minimap_position`: 0..1 on the floor plan, x to the right, y down. Map "up" = yaw 0.
   - Hotspots: `yaw` −180..180 (positive = to the right), `pitch` −90..90 (positive = up). For arrows on the floor use pitch −10 to −20.
   - Link back: add a hotspot in the target node too.
3. Add a manifest record (§5).
4. Run `dart run tools/validate_content.dart` and fix every ERROR.

To find yaw/pitch for a spot: open the image, take pixel (x, y) of the target, then
`yaw = x / width * 360 − 180` and `pitch = 90 − y / height * 180`.

## 5. Registering licenses

Each asset needs one record in `assets_manifest.json`:

```json
{
  "id": "pano_f1_p01",
  "path": "assets/tour/panoramas/f1_p01.webp",
  "source_url": "https://commons.wikimedia.org/wiki/File:…",
  "license": "CC-BY-SA-4.0",
  "author": "…",
  "attribution_text": "Photo: … / Wikimedia Commons / CC BY-SA 4.0",
  "retrieved_at": "2026-12-10"
}
```

- `path` for bundled files, `source_url` = the remote URL for hosted files.
- `license` must be one of: `CC0`, `PD`, `CC-BY-3.0`, `CC-BY-4.0`, `CC-BY-SA-3.0`, `CC-BY-SA-4.0`, `OFL-1.1`. Anything else is never shown in the app.
- An artwork shows its image only when its `license_id` points to a record with an open license **and** `image_uri` is set. Otherwise the app shows a placeholder and the artwork belongs in `docs/LICENSE_TODO.md`.
- Never write museum facts, artist names or dates you have not verified from an official source. Use `TODO`.

## 6. Preparing your own captures

1. Put the raw phone captures in `assets/tour/panoramas/real/`. That folder is git-ignored and not bundled (Flutter asset folders are not recursive).
2. Convert each one, in walking order:
   `python tools/prep_panorama.py assets/tour/panoramas/real/IMG_0001.JPG assets/tour/panoramas/f2_p01.webp`
   It resizes to 4096×2048, drops all metadata (GPS included) and rolls the image so its centre faces north. It also hides the stitching debris straight down under a soft blurred floor cap, levels the tones (lifting dark captures) and sharpens lightly. Stitching breaks higher up (walls, people cut in half) cannot be fixed here: re-capture those spots, turning the phone around its lens rather than around your body. It prints the camera heading: the direction you pointed the phone when the capture started.
3. Indoor GPS is off by hundreds of metres, so do not use it for `minimap_position`. Floor 1 used the heading of each capture as the direction to the next point and laid the points out from that. Check the arrows on a device and fix `yaw` by eye (§4 formula) where they are off.
