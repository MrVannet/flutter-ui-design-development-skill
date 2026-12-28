# Responsive and adaptive UI
Use LayoutBuilder for local width, not device models or orientation alone. Default compact <600, medium 600–839, expanded >=840 logical px (`DsBreakpoints`). If the app already has breakpoints, keep them. Choose breakpoints to fit actual content, including translations.
- Compact: single-column scroll with reachable actions; medium: two columns when room permits, and a NavigationRail instead of a bottom bar from 600 px if the app has top-level destinations; expanded: constrained width, more columns, keep the rail.
- Compact is not always one column: image-led cards usually suit two columns on a phone, down to about 136 px each. Scale the minimum tile width with the text so large text falls back to one column. Keep text-led cards in one column.
- Fixed heights are fine for artwork, not for the text below it. Let the tallest card in a row set the height and align prices or actions at the bottom.
- Prefer Wrap/Flexible/Expanded with bounded constraints. Avoid Expanded in unconstrained scroll axes and fixed heights for dynamic text.
- SafeArea handles system intrusions; keep keyboard insets with scaffold resize and scrolling. Validate with keyboard visible.
- Keep state when layout changes: state above branches, stable keys by domain ID, avoid unnecessary provider recreation.
- Use builder-based lists/slivers for large datasets, not a Wrap of hundreds of children. The demo's catalog grid builds rows lazily with equal card heights.
- Center wide content (about 1120 px) with padding inside the scroll view, not a width limit around it, so the side margins still scroll. The demo's `ResponsiveBody` does this; `DsContentWidth` suits content that does not scroll.
- For foldables inspect `MediaQuery.displayFeatures` and keep content off the hinge; breakpoints alone do not handle it.
- Test width 320, 390, 600, 840, 1440; landscape and split-screen; text scale 1 and 2+; RTL and Khmer where relevant. Use actual local constraints when embedded.

## Example: keyboard-safe form
This uses plain Material widgets. In an app with `Tapform*` or `App*` fields, use those with the same layout.

Avoid a fixed-height `Column` with a `Spacer` before the button: it overflows when the keyboard opens or text is large. Scroll the form and let the Scaffold resize (its default).
```dart
class ProfileForm extends StatefulWidget {
  const ProfileForm({super.key, required this.onSubmit, this.busy = false});
  final ValueChanged<String> onSubmit;
  final bool busy;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.busy || !_formKey.currentState!.validate()) return;
    widget.onSubmit(_name.text.trim());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Replace literals with the project's localized strings.
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'Name'),
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    validator: (value) => (value ?? '').trim().isEmpty
                        ? 'Enter your name'
                        : null,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: widget.busy ? null : _submit,
                    child: Text(widget.busy ? 'Saving' : 'Save'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
```

## Navigation that keeps page state
Avoid returning two different trees per width: the page loses scroll position and form input on rotation. `DsNavigation` uses a bottom bar below 600 px and a rail from 600 px, and keeps the body in one keyed slot. In an app without the design system, copy that pattern from `assets/design_system/base/lib/core/design_system/components/navigation/ds_navigation.dart`.

With go_router, pass the existing `StatefulNavigationShell` as `body` and its `currentIndex` and `goBranch` as the selection; don't add a second navigator. The rail in `DsNavigation` scrolls when its items do not fit, such as with large text in landscape. If you build your own rail, handle that case.
