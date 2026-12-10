# ADR 001: Panorama renderer

**Status:** accepted, 2026-12-10

## Context

The tour needs: drag to look, pinch zoom, gyroscope, hotspots pinned to yaw/pitch, fast node switching, and Android API 24+. APK budget is 40 MB. Options:

1. `panorama_viewer` (pub.dev): native Flutter sphere mesh over `flutter_cube`.
2. WebView + Pannellum or Marzipano.

## Decision

Use `panorama_viewer` **3.0.0** (published 2026-10-15, requires Flutter ≥ 3.47, Android supported).

- Pure Flutter rendering: no WebView, no JS bridge, no extra native engine. Smallest size cost (≈ `flutter_cube` + `dchs_motion_sensors`).
- Hotspots are real Flutter widgets: same accessibility, RTL and theming as the rest of the app.
- Takes any `ImageProvider`, so disk caching via `cached_network_image` works unchanged.
- Built-in `SensorControl.orientation` for the gyroscope and a `PanoramaController` for zoom buttons.

`flat_photo` nodes do not use the sphere: they use `InteractiveViewer` with the same hotspot coordinates (`lib/presentation/viewer/node_view.dart`).

## Consequences

- Texture size is bounded by the device GPU. Keep panoramas ≤ 4096×2048 (see `docs/CONTENT_GUIDE.md`).
- Only equirectangular input is supported; no cube maps or multires tiles. If the tour needs 8K+ panoramas, revisit with Marzipano (tiled multires) in a WebView.
- Fallback trigger: if `panorama_viewer` stops being maintained or breaks on a Flutter upgrade, switch `NodeView._sphere` to a WebView + Pannellum implementation. Callers stay unchanged.
