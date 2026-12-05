# Знайка — Copilot instructions

Apply the mandatory visual rules in the repository-root AGENTS.md to every change.

STRICT RULE: Never add flat 2D Material/Cupertino icons (Icon, Icons.*, CupertinoIcons.*) or tiny grey icon glyphs to the app UI. Use verified large PNG illustrations from znayka_flutter/lib/core/app_assets.dart (minimum 42×42 logical pixels; normally 75–120 for subject/game cards), interactive GLB models, or the shared glossy Pixar3DButton widget for actions without a dedicated image.

Before referencing an asset, verify that its file exists. Preserve semantics, tap targets, and behavior. After UI changes, search znayka_flutter/lib/ for remaining flat icon usage and run Flutter analysis and tests. Do not claim the migration is complete until every screen and relevant test has been checked.
