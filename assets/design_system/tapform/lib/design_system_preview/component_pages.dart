import 'package:flutter/material.dart';

import '../core/design_system/design_system.dart';
import 'preview_layout.dart';

/// Theme extensions these components need.
final previewExtensions = <ThemeExtension<dynamic>>[dsTapformTheme()];

class ActionsPage extends StatefulWidget {
  const ActionsPage({super.key});
  @override
  State<ActionsPage> createState() => _ActionsPageState();
}

class _ActionsPageState extends State<ActionsPage> {
  int quantity = 1;
  bool loading = false;
  @override
  Widget build(BuildContext context) {
    final tokens = DsTokens.of(context);
    return PreviewPage(
      children: [
        PreviewSection(
          title: 'Buttons',
          children: [
            Row(
              children: [
                const Expanded(child: Text('Show loading state')),
                DsAdaptiveSwitch(
                  value: loading,
                  onChanged: (value) => setState(() => loading = value),
                ),
              ],
            ),
            Wrap(
              spacing: tokens.spaceS,
              runSpacing: tokens.spaceS,
              children: [
                for (final variant in TapformButtonVariant.values)
                  TapformButton(
                    label: variant.name,
                    variant: variant,
                    isLoading: loading,
                    onPressed: () {},
                  ),
              ],
            ),
          ],
        ),
        PreviewSection(
          title: 'Icon, disabled and long labels',
          children: [
            Wrap(
              spacing: tokens.spaceS,
              runSpacing: tokens.spaceS,
              children: [
                TapformButton.primary(
                  label: 'With icon',
                  leadingIcon: const Icon(Icons.add),
                  onPressed: () {},
                ),
                const TapformButton.primary(label: 'Disabled', onPressed: null),
                TapformButton.tonal(
                  label: 'រក្សាទុកការកំណត់ | Save all of these settings',
                  onPressed: () {},
                ),
                TapformButton.icon(
                  icon: const Icon(Icons.favorite_border),
                  semanticLabel: 'Favorite',
                  tooltip: 'Favorite',
                  onPressed: () {},
                ),
              ],
            ),
          ],
        ),
        PreviewSection(
          title: 'Quantity',
          children: [
            TapformQuantityStepper(
              value: quantity,
              max: 5,
              onChanged: (value) => setState(() => quantity = value),
            ),
          ],
        ),
        PreviewSection(
          title: 'Dialog',
          children: [
            TapformButton.outlined(
              label: 'Open dialog',
              // A block body, so the button does not wait for the dialog.
              onPressed: () {
                showDsConfirmation(
                  context,
                  title: 'Continue?',
                  message: 'Preview dialog',
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}

class FormsPage extends StatefulWidget {
  const FormsPage({super.key});
  @override
  State<FormsPage> createState() => _FormsPageState();
}

class _FormsPageState extends State<FormsPage> {
  final form = GlobalKey<FormState>();
  bool valid = false;

  Future<void> _validate() async {
    final result = await TapformTextField.validateForm(form);
    if (mounted) setState(() => valid = result);
  }

  @override
  Widget build(BuildContext context) => PreviewPage(
    children: [
      Form(
        key: form,
        child: PreviewSection(
          title: 'Validation',
          children: [
            TapformTextField(
              label: 'ឈ្មោះ | Name',
              prefixIcon: const Icon(Icons.person_outline),
              isRequired: true,
              requiredMessage: 'សូមបញ្ចូលឈ្មោះ | Enter a name',
            ),
            TapformButton.primary(label: 'Validate', onPressed: _validate),
            DsMotion.fade(
              context,
              visible: valid,
              child: const DsFeedback(
                message: 'The form is valid',
                kind: DsFeedbackKind.success,
              ),
            ),
          ],
        ),
      ),
      const PreviewSection(
        title: 'Field states',
        children: [
          TapformTextField.email(label: 'Email', hintText: 'name@example.com'),
          TapformTextField.password(label: 'Password'),
          TapformTextField(label: 'Warning', warningText: 'Check this value'),
          TapformTextField(label: 'Disabled', enabled: false),
        ],
      ),
      PreviewSection(
        title: 'Specialised fields',
        children: [
          const TapformTextField.phone(
            label: 'Phone',
            phoneOptions: TapformPhoneOptions(
              initialCountry: TapformCountry.cambodia,
            ),
          ),
          const TapformTextField.currency(
            label: 'Price',
            currencyOptions: TapformCurrencyOptions.khr,
          ),
          const TapformDateField(label: 'Date'),
          TapformDropdownField<String>(
            label: 'Province',
            items: const [
              TapformDropdownItem(value: 'pp', label: 'ភ្នំពេញ | Phnom Penh'),
              TapformDropdownItem(value: 'sr', label: 'សៀមរាប | Siem Reap'),
            ],
            onChanged: (_) {},
          ),
          const TapformOtpField(label: 'Verification code', length: 4),
        ],
      ),
    ],
  );
}
