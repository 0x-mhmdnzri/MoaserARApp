# AGENT.md — MoaserARApp (Flutter)

Goals, in order: correct → safe → smallest app binary → fewest agent tokens. Skills live in `.agents/skills/`. Load a skill only when its row below matches the task; never preload.

## 1. Default mode (always on)

- Voice: `caveman` in chat. `ultracave` only if user asks. `megacave` never (user writes Persian; reply in user's language).
- Code: `ponytail` full. Smallest complete change. No feature, option, wrapper, abstraction or "for later" code not asked for.
- Persisted text (code, comments, commits, docs) = normal clear prose, not caveman.
- Every deliberate shortcut gets `// shortcut: <limit>, <when to upgrade>`.

## 2. Token budget rules

- Grep before read. Read line ranges, not whole files.
- Never read: `build/`, `.dart_tool/`, `ios/Pods/`, `android/.gradle/`, `pubspec.lock`, `*.g.dart`, `*.freezed.dart`, `*.mocks.dart`, `.agents/skills/**/data/`, binary assets.
- No status text between routine tool calls. One line per phase, one result line.
- Code in chat: changed lines + 1–2 lines context. Whole file only if new.
- Checks: run focused, trim output.
  - `flutter analyze lib/path/file.dart`
  - `flutter test test/path/file_test.dart -r compact 2>&1 | tail -20`
  - `dart format <touched files>` only.
- Never `flutter run`, emulator, or full `flutter test` unless asked or before release.
- Locate code: `caveman-explore` style answer (`path:START-END reason`). Delegation (only when user allows subagents): `cavecrew` — investigator to locate, builder for ≤2-file edit, reviewer for diff.
- Reuse still-valid results; do not re-run a passing check on unchanged code.
- Heavy memory/rule file grew? `caveman-compress` (`/caveman-compress <file>`; sends file text to the model provider). Measure with `caveman-stats`; act on sinks with `caveman-learn` (per-edit consent). Never claim unmeasured savings.

## 3. App-size rules (Flutter)

Dependencies — first option that works:
1. Dart/Flutter SDK (`dart:*`, `material`, `flutter_localizations`, `ValueNotifier`, `ChangeNotifier`, `InheritedWidget`, `setState`).
2. Package already in `pubspec.yaml`.
3. ≤50 lines own code.
4. New package: only if acceptance needs it. Check its transitive deps and native libs. State size delta in commit body.

Banned unless user approves: GetX, `google_fonts` (bundle one subset font asset instead), Lottie/Rive, Firebase suite "just in case", codegen stacks (`freezed`, `json_serializable`, `build_runner`) for few models — write `fromJson` by hand, large icon packs, `cupertino_icons` if unused.

Assets:
- Images WebP; vectors as `CustomPainter` or one icon font; no PNG@3x duplicates without need.
- Fonts: one family, subset to used glyphs (fa + en), ≤2 weights. RTL via SDK `Directionality`/`flutter_localizations`.
- Large optional content: download on demand, not in bundle.
- Heavy native plugins (AR, camera, ML): add only for acceptance; one plugin per job; measure before/after.

Build (release):
```
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols
flutter build apk --release --target-platform android-arm64 --analyze-size
```
- Android `release`: keep R8 minify on, add `isShrinkResources = true`; keep `proguard-rules.pro` minimal.
- Icon tree-shaking stays on (never `--no-tree-shake-icons`).
- Ship AAB to stores; split APKs for direct install. Never ship fat APK.
- Size regression > 5% vs last release: stop, report `--analyze-size` top contributors.

## 4. Task routing (skills)

| Task | Skill(s) |
|---|---|
| New feature / screen | `lean-build` + `ponytail`; UI part → row "UI" |
| Bug, cause unknown / flaky / slow | `investigate-first`, then `surgical-patch` |
| Bug, cause known | `surgical-patch` |
| Restructure, no behavior change | `safe-refactor` |
| Flutter/Dart/package upgrade, local DB or prefs schema, API version | `migration` (expand → migrate → verify; contract only when asked) |
| "Done?" / validation only | `verify-and-stop` |
| Review a diff | `ponytail-review` (full report) or `caveman-review` (one-line PR comments) |
| Whole-repo health | `ponytail-audit`; deferred shortcuts → `ponytail-debt` |
| Commit message | `caveman-commit` |
| Branch, PR, release, hotfix, undo | `senior-git-flow` |
| UI / UX | `ui-ux-pro-max` with `--stack flutter`; checklist §1–§9 before delivery |
| Colors, type, spacing tokens | `design-system` → map tokens to one `ThemeData` + `ThemeExtension`; no per-widget hardcoded colors |
| Brand voice, palette, assets | `brand` (`docs/brand-guidelines.md` = source of truth) |
| Visual principles, dark mode, a11y patterns | `ui-styling` (principles only; shadcn/Tailwind do not apply to Flutter) |
| App icon, logo, splash art | `design` (logo/icon); export minimal sizes |
| Store graphics (Play feature graphic, screenshots frame, promo) | `banner-design` |
| Pitch / demo deck | `slides` |
| App calls an LLM API via Caveman gateway | `caveman-setup` → `caveman-discover` → `caveman-evidence-review` → `caveman-optimize`; experiments `caveman-manage` (read-only). Skip all if no LLM calls |
| Help cards | `caveman-help`, `ponytail-help`, `ponytail-gain` (display only) |

UI search example (run from repo root; Windows: `python`):
```
python .agents/skills/ui-ux-pro-max/scripts/search.py "<product> <style>" --design-system -p "Moaser"
python .agents/skills/ui-ux-pro-max/scripts/search.py "<topic>" --stack flutter
```

## 5. Flutter code rules

- `const` constructors and widgets wherever possible.
- Lists > 50 items: `ListView.builder`. No work > 16 ms per frame on UI isolate; heavy work → `compute`/`Isolate.run`.
- State: `setState` → `ValueNotifier`/`ChangeNotifier` → package only if those fail a real need.
- Touch targets ≥ 48dp; `Semantics` label on icon-only buttons; respect `MediaQuery.textScaler` and reduced motion; safe areas.
- Never cut: input validation at trust boundaries, error handling that prevents data loss, security, accessibility, device calibration (AR/camera).
- New non-trivial logic (branch, parser, money, security) → one focused test. Trivial change → none.
- Comment only the "why" code cannot show.

## 6. Git

- `main` + short branches `type/short-desc`. Conventional Commits, subject ≤ 50 chars, imperative.
- `git add -p`, never blind `git add .`. `--force-with-lease`, never `--force`. No force-push on `main`.
- Each commit builds and passes analyze. Never commit secrets, `key.properties`, `*.jks`, `google-services.json` with secrets, `build/symbols/`.
- Tag releases `vX.Y.Z+build`; keep `build/symbols` per release (needed to de-obfuscate crashes) outside git.

## 7. Stop + report

Stop when acceptance passes. Final reply: result, commands run with pass/fail, then one line: skipped / not checked / risk. No recap, no offers.
