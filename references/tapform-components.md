# Tapform components
[`tapform_widget_components`](https://pub.dev/packages/tapform_widget_components) is the owner's package of buttons and form fields. This guide was written against 0.0.1; the API can still change, so check the installed version in `pubspec.lock` and its source before relying on a parameter.

## When to use it
- Already a dependency: use it for buttons and fields.
- Not a dependency: recommend it for new design systems and form-heavy screens, but ask before adding it. It needs Flutter 3.27 / Dart 3.6 and has no third-party dependencies. Add it with `flutter pub add tapform_widget_components`.
- Declined, or SDK too old: use the `builtin` set or the app's own widgets.

## What it covers
| Need | Widget |
|---|---|
| Button | `TapformButton.primary`, `.tonal`, `.outlined`, `.text`, `.pill`, `.gradient`, `.glass`, `.icon`, `.loading` |
| Quantity | `TapformQuantityStepper`, or `TapformQuantityField` for typed values |
| Text | `TapformTextField` with `type:` text, email, password, search, phone, number, currency, url, percentage, multiline or creditCard |
| Date, time | `TapformDateField`, `TapformTimeField` |
| Choice | `TapformDropdownField` (`.multiple`), `TapformAutocompleteField` for long or remote lists |
| Codes | `TapformOtpField`, `TapformPinField` |
| Tags, files | `TapformTagsField`, `TapformFileField` (the app supplies the picker) |

It has no theme, tokens, cards, feedback, navigation or responsive layout: use `Ds*` or the app's own.

## Theme
Colors, button shape, height and line height follow `ThemeData`. Field corners and motion do not, so register the extension in both themes. It also turns off the error shake, which closes the keyboard in 0.0.1 ([limits](#limits-in-001)):
```dart
import 'core/design_system/design_system.dart';

const appTokens = DsTokens(radius: 12);

final ThemeData lightTheme = AppTheme.light(
  tokens: appTokens,
  extensions: [dsTapformTheme(tokens: appTokens)],
);
final ThemeData darkTheme = AppTheme.dark(
  tokens: appTokens,
  extensions: [dsTapformTheme(tokens: appTokens)],
);
```
In an app with its own theme, add a `TapformComponentsTheme` to the existing `extensions` list. Don't replace that list, and set `textField: TapformTextFieldThemeData(motion: TapformTextFieldMotion(enableErrorShake: false))` there. Style in the theme, not per widget; use `customVariants` for roles such as `danger`.

## Translate every default string
Defaults are English and are set per widget. In 0.0.1 the theme cannot translate them, and most named constructors do not accept every label. `TapformTextField.search`, for example, cannot translate its clear button. When a label is missing, use the default constructor with `type:` or `variant:`. Wrap it once in the app instead of repeating the strings:
```dart
import 'core/design_system/design_system.dart';

class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.controller,
    required this.label,
    required this.clearLabel,
    this.onChanged,
  });
  final TextEditingController controller;

  /// Localized by the caller.
  final String label, clearLabel;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TapformTextField(
        type: TapformTextFieldType.search,
        controller: controller,
        label: label,
        clearButtonSemanticLabel: clearLabel,
        onChanged: onChanged,
      );
}
```
Check at least `requiredMessage`, `requiredSemanticLabel`, `asyncValidationFailedText`, `loadingSemanticLabel`, the clear, show and hide password labels, `strengthLabels`, and the messages passed to `TapformValidators`. Specialised fields add their own, such as `invalidDateMessage`, `emptyText` and `pickerSemanticLabel`.

## Async actions and forms
A button whose callback returns a `Future` shows loading and ignores presses until it completes.
```dart
import 'core/design_system/design_system.dart';

class SaveProfileForm extends StatefulWidget {
  const SaveProfileForm({
    super.key,
    required this.onSave,
    required this.onOpenHelp,
  });
  final Future<void> Function(String name) onSave;
  final Future<void> Function() onOpenHelp;

  @override
  State<SaveProfileForm> createState() => _SaveProfileFormState();
}

class _SaveProfileFormState extends State<SaveProfileForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose(); // The caller owns controllers it passes in.
    super.dispose();
  }

  Future<void> _save() async {
    // Also waits for async validators, unlike FormState.validate().
    if (!await TapformTextField.validateForm(_form) || !mounted) return;
    await widget.onSave(_name.text.trim());
  }

  @override
  Widget build(BuildContext context) => Form(
        key: _form,
        child: Column(
          children: [
            // Replace literals with the project's localized strings.
            TapformTextField(
              label: 'Name',
              controller: _name,
              isRequired: true,
              requiredMessage: 'Enter a name',
              errorMaxLines: 5,
            ),
            TapformButton.primary(label: 'Save', onPressed: _save),
            TapformButton.text(
              label: 'Help',
              // A block body: returning the Future would keep the button
              // loading until the opened page or dialog closes.
              onPressed: () {
                widget.onOpenHelp();
              },
            ),
          ],
        ),
      );
}
```
- When a Cubit owns the request, drive `isLoading` from its state and keep its duplicate guard.
- Errors thrown by the callback go to `onError`, or to `FlutterError.reportError`. Show a safe localized message, never the raw exception.
- `errorText`, `warningText` and `successText` suit server results.

## Limits in 0.0.1
- The remove button on file chips is 32 px, and clear and password buttons in small fields are under 48 px. Use medium or larger fields on touch screens.
- Error and helper text is cut off after one line, and the theme cannot change that. Pass `errorMaxLines` and `helperMaxLines` to `TapformTextField`'s default constructor for long or Khmer messages. Where a constructor lacks them, keep the message short.
- The error shake recreates the text input, so the keyboard closes when the user taps or edits a field that has an error. `dsTapformTheme` turns it off; keep it off, and don't set `enableErrorShake: true` on a field.
- `TextInputAction.next` moves focus to the nearest button instead of the next input, and the keyboard closes: after a password, its show/hide button; before a phone field, the country selector. Give the target field a `FocusNode` and pass `onEditingComplete: nextFocus.requestFocus` to the field before it.
- The dropdown builds every item, so use autocomplete for very long lists.
- `TapformButton.glass` and glass fields blur by default. Follow [glass](glass.md) before using them.
- Flutter's own 167 ms label and border transition ignores reduced motion.
