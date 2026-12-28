import 'package:flutter/material.dart';

import '../core/design_system/design_system.dart';
import 'preview_layout.dart';

/// Theme extensions these components need: none.
const previewExtensions = <ThemeExtension<dynamic>>[];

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
                for (final variant in DsButtonVariant.values)
                  DsButton(
                    label: variant.name,
                    variant: variant,
                    loading: loading,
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
                DsButton(label: 'With icon', icon: Icons.add, onPressed: () {}),
                const DsButton(label: 'Disabled', onPressed: null),
                const DsButton(
                  label: 'Disabled gradient',
                  variant: DsButtonVariant.gradient,
                  onPressed: null,
                ),
                DsButton(
                  label: 'រក្សាទុកការកំណត់ | Save all of these settings',
                  onPressed: () {},
                ),
                DsIconButton(
                  icon: Icons.favorite_border,
                  tooltip: 'Favorite',
                  onPressed: () {},
                ),
                const DsIconButton(
                  icon: Icons.favorite_border,
                  tooltip: 'Favorite (disabled)',
                ),
              ],
            ),
          ],
        ),
        PreviewSection(
          title: 'Quantity',
          children: [
            DsQuantityStepper(
              value: quantity,
              max: 5,
              onChanged: (value) => setState(() => quantity = value),
            ),
          ],
        ),
        PreviewSection(
          title: 'Dialog',
          children: [
            DsButton(
              label: 'Open dialog',
              variant: DsButtonVariant.outlined,
              onPressed: () => showDsConfirmation(
                context,
                title: 'Continue?',
                message: 'Preview dialog',
              ),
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
  @override
  Widget build(BuildContext context) => PreviewPage(
    children: [
      Form(
        key: form,
        child: PreviewSection(
          title: 'Validation',
          children: [
            DsTextField(
              label: 'ឈ្មោះ | Name',
              prefixIcon: Icons.person_outline,
              validator: (value) => (value ?? '').trim().isEmpty
                  ? 'សូមបញ្ចូលឈ្មោះ | Enter a name'
                  : null,
            ),
            DsButton(
              label: 'Validate',
              onPressed: () =>
                  setState(() => valid = form.currentState!.validate()),
            ),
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
          DsTextField(
            label: 'With hint',
            hint: 'name@example.com',
            keyboardType: TextInputType.emailAddress,
          ),
          DsTextField(label: 'Password', obscureText: true),
          DsTextField(
            label: 'Server error',
            errorText: 'អ៊ីមែលនេះមានគណនីរួចហើយ | This email is already in use',
          ),
          DsTextField(label: 'Multiple lines', maxLines: 3),
          DsTextField(label: 'Disabled', enabled: false),
        ],
      ),
    ],
  );
}
