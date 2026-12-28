// The template cannot know the host package name, so it imports lib relatively.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/design_system/design_system.dart';
import '../../lib/design_system_preview.dart';

Widget host(Widget child) => MaterialApp(
  theme: AppTheme.light(),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('button callback and loading guard', (tester) async {
    var count = 0;
    await tester.pumpWidget(
      host(DsButton(label: 'Save', onPressed: () => count++)),
    );
    await tester.tap(find.text('Save'));
    expect(count, 1);
    await tester.pumpWidget(
      host(DsButton(label: 'Save', loading: true, onPressed: () => count++)),
    );
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(count, 1);
  });
  testWidgets('stepper respects its bounds', (tester) async {
    int? next;
    await tester.pumpWidget(
      host(DsQuantityStepper(value: 0, max: 1, onChanged: (v) => next = v)),
    );
    expect(
      tester.widget<IconButton>(find.byType(IconButton).first).onPressed,
      isNull,
    );
    await tester.tap(find.byTooltip('Increase'));
    expect(next, 1);
  });
  testWidgets('Khmer label and large text build without overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: const SizedBox(
            width: 300,
            child: DsButton(label: 'សូមស្វាគមន៍', onPressed: null),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('សូមស្វាគមន៍'), findsOneWidget);
  });
  testWidgets('text field preserves caller validation', (tester) async {
    final key = GlobalKey<FormState>();
    await tester.pumpWidget(
      host(
        Form(
          key: key,
          child: DsTextField(
            label: 'Name',
            validator: (value) => (value ?? '').isEmpty ? 'Required' : null,
          ),
        ),
      ),
    );
    expect(key.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Required'), findsOneWidget);
  });
  testWidgets('loading button still announces its action', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(DsButton(label: 'Save', loading: true, onPressed: () {})),
    );
    expect(
      tester.getSemantics(find.byType(FilledButton)).label,
      'Save, Loading',
    );
    handle.dispose();
  });
  testWidgets('loading switch puts every variant in its loading state', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 3000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const DesignSystemPreview());
    await tester.tap(find.byType(DsAdaptiveSwitch));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.byType(CircularProgressIndicator),
      findsNWidgets(DsButtonVariant.values.length),
    );
  });
}
