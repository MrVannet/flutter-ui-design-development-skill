# Migration

Replace hardcoded values in small slices. [Audit](audit.md) uses the same inventory but changes nothing.

## Inventory

Run from the app root. The commands only read files.

```bash
scan() { grep -rnE --include='*.dart' --exclude='*.g.dart' --exclude='*.freezed.dart' --exclude-dir=design_system "$1" lib; }
scan 'Color\(0x|Color\.from(ARGB|RGBO)\(|(^|[^[:alnum:]_])Colors\.'   # colors
scan 'fontSize:|fontFamily:|TextStyle\('                                # typography
scan 'EdgeInsets(Directional)?\.[a-zA-Z]+\([^)]*[0-9]|SizedBox(\.square)?\((width|height|dimension): *[0-9]' # spacing
scan 'BorderRadius(Directional)?\.circular\( *[0-9]|Radius\.circular\( *[0-9]'         # shape
scan 'Duration\((milliseconds|seconds):'                                # motion
scan 'ThemeData\(|ThemeExtension<|(^|[^[:alnum:]_])Theme\('             # existing themes
```

Matches are candidates, not defects. The scan is line-based, so it misses values split over several lines or held in constants. Read each match in context. Usually leave alone:

- `Colors.transparent`, brand or chart colors with a documented reason, and colors that come from data.
- Theme definitions, which is where raw values belong.
- Durations for timeouts, debounce or polling. Only animation durations map to motion tokens.
- One-off dimensions such as image sizes.

Also list shared widgets, including those in local packages, that duplicate a `Ds*` or `Tapform*` component.

## Migrate

1. Record a baseline: run `flutter analyze` and `flutter test`, and note failures that already exist. Take screenshots of the affected screens if possible.
2. Agree on the mapping before replacing anything. Reuse existing tokens first; add one only when several places share the same meaning.

   | Found | Replace with |
   |---|---|
   | Brand or surface color | The `ColorScheme` role with the same purpose |
   | Success or warning color | `DsStatusColors.of(context)` |
   | Font size or weight | The nearest `TextTheme` role |
   | Padding, gap or radius on the scale | `DsTokens.of(context)` |
   | Value off the scale | Ask before rounding it: this changes the layout |
   | Animation duration | `DsMotion.duration(context)` |

3. Install the foundation without changing screens. Connect `AppTheme`, or add `DsTokens` and `DsStatusColors` to the existing `ThemeData.extensions` if the app's theme must stay. Replacing the theme changes every screen, so treat it as its own slice.
4. Migrate one screen or one shared widget at a time. Match by meaning, not by equal hex value. Remove `const` where a value now depends on `context`.

   ```dart
   // Before
   Container(
     padding: const EdgeInsets.all(16),
     color: const Color(0xFFFFFFFF),
     child: const Text('Total', style: TextStyle(fontSize: 16)),
   )

   // After
   Container(
     padding: EdgeInsets.all(DsTokens.of(context).spaceM),
     color: Theme.of(context).colorScheme.surface,
     child: Text('Total', style: Theme.of(context).textTheme.bodyLarge),
   )
   ```

5. For a duplicated widget such as `AppButton`, keep its public API and use the app's chosen component inside: `Tapform*` or `Ds*` ([choosing](components.md#one-button-and-field-family-per-app)). Remove the wrapper only after all callers have moved and the user agrees.
6. After each slice, run analysis and tests, compare with the baseline, and check light, dark, 2x text and Khmer. Fix or revert before starting the next slice.
7. Rerun the inventory. Report counts before and after, intentional exceptions, visual changes and what remains.

## Move from `builtin` to `tapform`

Adding the package later makes the generator pick `tapform` and stop on three conflicts: `design_system.dart`, `design_system_preview/component_pages.dart` and `test/design_system/components_test.dart`. It writes nothing. With the user's approval:

1. Commit the current state, then run `flutter pub add tapform_widget_components`.
2. Dry-run with `--components tapform`. If other files conflict, they were edited or reformatted. Don't remove them: copy the `tapform` files in by hand from `assets/design_system/tapform` instead of doing step 3.
3. Note any custom edits in the three files, delete only those three, run the generator with `--apply`, and put the custom edits back.
4. Until every screen has moved, add these exports to `design_system.dart`:
   `export 'components/buttons/ds_button.dart';` and `export 'components/inputs/ds_text_field.dart';`
5. Add `dsTapformTheme()` to `extensions` in both themes, with the same `DsTokens`.
6. Replace `DsButton`, `DsIconButton`, `DsQuantityStepper`, `DsGlassButton` and `DsTextField` one screen at a time, using the [Tapform guide](tapform-components.md). Pass every translated label again: parameter names differ.
7. When a search finds no more uses, remove the two exports and the two files, then run analysis and tests.

`validate_skill.py --project` checks that the installed design-system files still resolve their relative imports. It does not replace analysis and tests.
