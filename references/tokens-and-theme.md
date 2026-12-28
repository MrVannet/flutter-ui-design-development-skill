# Tokens and theme

## Roles
- Color: `ColorScheme` roles in pairs (`primary`/`onPrimary`, `surface`/`onSurface`, `error`/`onError`). `DsStatusColors` adds success and warning containers.
- Typography: `TextTheme` ([typography](typography.md)).
- Spacing, shape, motion: `DsTokens.of(context)`: `spaceXs` 4, `spaceS` 8, `spaceM` 16, `spaceL` 24, `spaceXl` 32, `radius` 12, `radiusLarge` 20, `motionFast` 150 ms, `motionStandard` 250 ms.

Raw values belong in theme creation, not in feature widgets. When adding a token, update the constructor, defaults, `copyWith` and `lerp` together.

## Install
```dart
import 'core/design_system/design_system.dart';

const brandSeed = Color(0xFF2563EB); // The replaceable default.

MaterialApp buildApp(Widget home) => MaterialApp(
      theme: AppTheme.light(seed: brandSeed),
      darkTheme: AppTheme.dark(seed: brandSeed),
      themeMode: ThemeMode.system, // Keep the app's own setting if it has one.
      home: home,
    );
```
- With the Tapform set, also pass `extensions: [dsTapformTheme()]`. Use the same `DsTokens` in both.
- Pass the app's own theme extensions through `extensions` too.
- If the app's theme must stay, add `DsTokens` and `DsStatusColors` to its existing `extensions` list instead of using `AppTheme`. `DsTokens.of` falls back to defaults when the extension is missing.
- `AppTheme` lets field errors and helper text use five lines; Flutter's default cuts them after one. `Tapform*` fields ignore this ([limits](tapform-components.md#limits-in-001)). In an app that keeps its own theme, suggest `errorMaxLines` in its `inputDecorationTheme`.
- **Never change the global theme for a request about one screen.**

## Color
- A seed color is a starting point, not a substitute for approved brand colors. Set exact brand colors with `ColorScheme.copyWith` and recheck contrast.
- Verify 4.5:1 for ordinary text and 3:1 for large text and meaningful graphics, in light and dark, including disabled, selected, error and focused states. Never assume white text on a brand gradient.
- Show status with an icon and text, not color alone.

## Material 3 use
- One filled button for the main action; outlined, tonal or text for the rest. Icon-only actions need a tooltip.
- Cards are for meaningful groups. Avoid deep nesting, random elevation and redundant badges.
- Check dialogs, overlays and nested `Theme` overrides in dark mode.
- Newer Flutter versions (seen on 3.50) mark `package:flutter/material.dart` as deprecated in favor of `package:material_ui/material_ui.dart`. The templates use the former. Follow the app's SDK, and migrate only when asked.
