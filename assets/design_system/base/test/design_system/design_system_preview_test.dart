// The template cannot know the host package name, so it imports lib relatively.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/design_system_preview.dart';

void main() {
  void resize(WidgetTester tester, double width, double height) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, height);
    addTearDown(tester.view.reset);
  }

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final width in [320.0, 700.0, 1440.0]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'every page fits: ${mode.name}, $width px, ${scale}x text',
          (tester) async {
            resize(tester, width, 8000);
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(tester.platformDispatcher.clearAllTestValues);
            await tester.pumpWidget(
              DesignSystemPreview(initialThemeMode: mode),
            );
            for (final (label, content) in [
              ('Actions', 'Quantity'),
              ('Forms', 'Field states'),
              ('Surfaces', 'Glass'),
            ]) {
              await tester.tap(find.text(label));
              await tester.pumpAndSettle();
              expect(find.text(content), findsOneWidget);
              expect(tester.takeException(), isNull);
            }
          },
        );
      }
    }
  }
  testWidgets('theme toggle switches brightness', (tester) async {
    await tester.pumpWidget(
      const DesignSystemPreview(initialThemeMode: ThemeMode.light),
    );
    await tester.tap(find.byTooltip('Use dark theme'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Use light theme'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('Design system'))).brightness,
      Brightness.dark,
    );
  });
  testWidgets('form shows its error, then fades in success', (tester) async {
    resize(tester, 800, 2000);
    await tester.pumpWidget(const DesignSystemPreview());
    await tester.tap(find.text('Forms'));
    await tester.pumpAndSettle();
    final success = find
        .ancestor(
          of: find.text('The form is valid'),
          matching: find.byType(AnimatedOpacity),
        )
        .first;
    await tester.tap(find.text('Validate'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter a name'), findsOneWidget);
    expect(tester.widget<AnimatedOpacity>(success).opacity, 0);
    await tester.enterText(find.byType(TextField).first, 'Dara');
    await tester.tap(find.text('Validate'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter a name'), findsNothing);
    expect(tester.widget<AnimatedOpacity>(success).opacity, 1);
  });
}
