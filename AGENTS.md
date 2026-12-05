# Знайка — обязательные правила разработки

## STRICT VISUAL ASSET RULE
- Never introduce flat Material or Cupertino icons (Icon, Icons.*, CupertinoIcons.*) in product UI.
- Prefer real, large PNG illustrations registered in znayka_flutter/lib/core/app_assets.dart, or interactive GLB models for 3D content.
- Navigation illustrations must be at least 42×42 logical pixels. Subject/game illustrations should normally be 75–120 logical pixels where layout permits.
- For actions without a dedicated illustration, use the shared glossy Pixar3DButton from znayka_flutter/lib/core/widgets/pixar_3d_button.dart; do not replace icons with emoji or tiny glyphs.
- Do not invent asset paths. Verify every referenced file exists in znayka_flutter/assets/images/ or assets/models/ and keep pubspec.yaml declarations valid.
- Preserve accessibility: provide semantic labels, button roles, and touch targets of at least 42×42.
- Do not use an image asset as a substitute for an interactive control: preserve its action, focus/tap behavior, loading/error states, and tests.

## Migration and verification
- When changing a screen, replace its flat icons in the same change and update widget tests accordingly.
- Search all Dart files under znayka_flutter/lib/ for Icon(, Icons., CupertinoIcons, and IconData before declaring the migration complete.
- Run flutter analyze and the complete Flutter test suite. Build Android Debug and Release APKs after checks pass.
- Work only on the active feature branch unless explicitly instructed otherwise. Never push directly to main or merge an unrelated pull request.
