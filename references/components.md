# Components
Create a widget when semantics or behavior repeat, not for every wrapper. Keep existing `core/widgets` contracts.

## One button and field family per app
Pick once, in this order, and never mix families on new work:
1. The app has its own `AppButton`/`AppInputText`: keep them and their API. They may use `Tapform*` or `Ds*` inside; ask before changing how they look.
2. `tapform_widget_components` is installed, or the user approves adding it: `Tapform*` ([guide](tapform-components.md)).
3. Otherwise: `DsButton`, `DsTextField` from the `builtin` set. To switch later, see [moving to `tapform`](migration.md#move-from-builtin-to-tapform).

If the optional flutter-project-structure skill is in use, its `AppButton` and `AppInputText` are case 1. That `AppButton` has a fixed 48 px height and that `AppInputText` shows a hint without a persistent label, so check large text and labelling.

## Shared components
| Component | Use |
|---|---|
| `DsCard` | Grouped content. With `onTap` the whole card is one button, so put no other buttons inside. |
| `DsFeedback` | Info, success, warning and error messages: icon, text and color. Pass a translated `kindLabel`. |
| `showDsConfirmation` | Confirm dialog. Pass translated `cancel` and `confirm`. |
| `DsNavigation` | Bottom bar or rail; keeps page state. |
| `DsResponsive`, `DsContentWidth` | Layout by local width. |
| `DsGlassSurface` | Decorative, opaque unless `allowBlur: true`. |
| `DsMotion`, `DsAdaptiveSwitch` | Durations that respect reduced motion; platform switch. |
| `DsButton`, `DsIconButton`, `DsQuantityStepper`, `DsTextField`, `DsGlassButton` | `builtin` set only. |

The demo's `StatusPanel` (loading, empty, error, retry), `MotionSwitcher` and `ResponsiveBody` are examples to adapt, not part of the installed design system.

## Rules
- `onPressed: null` means disabled. While loading, block repeat presses in the widget and in the ViewModel.
- The caller disposes controllers and focus nodes it passes in. Never put network calls or BLoC dependencies in a shared component.
- Prefer native controls to gesture-only ones; keep focus, keyboard and press feedback.
- Fields need a persistent label, not only a hint. Passwords need an accessible show/hide action; `DsTextField(obscureText: true)` has one, so pass translated `showLabel` and `hideLabel`. Set `textInputAction` and `onSubmitted` so the keyboard moves through the form, and pass server errors as `errorText`.
- Image-led cards (products, places, media): picture above the text, with most of the visual weight. Text-led cards (orders, messages, settings) read better as compact rows. Show what people compare, such as price and availability, on the card. See [columns](responsive.md) for phones.
- Use stable keys from domain IDs; avoid index keys for lists that change.
- Prefer composition to one widget with dozens of flags. Document public parameters and disabled behavior.
- Add every new shared component to `lib/design_system_preview/` in its main states, including long Khmer labels, and give it a test.
