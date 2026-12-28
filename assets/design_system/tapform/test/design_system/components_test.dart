// The template cannot know the host package name, so it imports lib relatively.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/design_system/design_system.dart';
import '../../lib/design_system_preview.dart';

Widget host(Widget child, {ThemeData? theme}) => MaterialApp(
  theme: theme ?? AppTheme.light(extensions: [dsTapformTheme()]),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('keyboard stays open in a field with an error', (tester) async {
    final form = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(extensions: [dsTapformTheme()]),
        home: Scaffold(
          body: Form(
            key: form,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: const TapformTextField(label: 'Name', isRequired: true),
          ),
        ),
      ),
    );
    form.currentState!.validate();
    await tester.pumpAndSettle();
    final input = tester.state(find.byType(EditableText));
    await tester.tap(find.byType(EditableText));
    // Typing and clearing validates again while the keyboard is open.
    await tester.enterText(find.byType(EditableText), 'a');
    await tester.enterText(find.byType(EditableText), '');
    form.currentState!.validate();
    for (var frame = 0; frame < 60; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(tester.state(find.byType(EditableText)), same(input));
    expect(tester.testTextInput.isVisible, isTrue);
  });
  testWidgets('Next leaves a password field with an explicit focus node', (
    tester,
  ) async {
    final next = FocusNode();
    addTearDown(next.dispose);
    await tester.pumpWidget(
      host(
        Column(
          children: [
            TapformTextField(
              type: TapformTextFieldType.password,
              label: 'Password',
              textInputAction: TextInputAction.next,
              onEditingComplete: next.requestFocus,
            ),
            TapformTextField(label: 'Confirm', focusNode: next),
          ],
        ),
      ),
    );
    await tester.tap(find.byType(EditableText).first);
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(next.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
  });
  testWidgets('long error message is not cut off', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    const message = 'អ៊ីមែលនេះមានគណនីរួចហើយ Try another';
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 288,
          child: TapformTextField(
            label: 'Email',
            errorText: message,
            errorMaxLines: 5,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final text = tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(message), matching: find.byType(RichText)),
    );
    expect(text.didExceedMaxLines, isFalse);
  });
  testWidgets('button follows the theme in light and dark', (tester) async {
    for (final theme in [
      AppTheme.light(extensions: [dsTapformTheme()]),
      AppTheme.dark(extensions: [dsTapformTheme()]),
    ]) {
      await tester.pumpWidget(
        host(
          TapformButton.primary(label: 'Save', onPressed: () {}),
          theme: theme,
        ),
      );
      await tester.pumpAndSettle();
      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(TapformButton),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(material.color, theme.colorScheme.primary);
      expect(
        (material.shape! as RoundedRectangleBorder).borderRadius,
        BorderRadius.circular(const DsTokens().radius),
      );
    }
  });
  testWidgets('field corners follow the tokens', (tester) async {
    const tokens = DsTokens(radius: 3);
    await tester.pumpWidget(
      host(
        const TapformTextField(label: 'Name'),
        theme: AppTheme.light(
          tokens: tokens,
          extensions: [dsTapformTheme(tokens: tokens)],
        ),
      ),
    );
    final context = tester.element(find.byType(TapformTextField));
    expect(
      TapformComponentsTheme.of(context).textField!.style!.borderRadius,
      BorderRadius.circular(3),
    );
    final borders = tester
        .widgetList<InputDecorator>(find.byType(InputDecorator))
        .map((d) => d.decoration.enabledBorder ?? d.decoration.border)
        .whereType<OutlineInputBorder>();
    expect(borders, isNotEmpty);
    expect(borders.first.borderRadius, BorderRadius.circular(3));
  });
  testWidgets('async action blocks a second press', (tester) async {
    final pending = Completer<void>();
    var calls = 0;
    await tester.pumpWidget(
      host(
        TapformButton.primary(
          label: 'Save',
          onPressed: () {
            calls++;
            return pending.future;
          },
        ),
      ),
    );
    await tester.tap(find.byType(TapformButton));
    await tester.pump();
    await tester.tap(find.byType(TapformButton));
    await tester.pump(const Duration(milliseconds: 300));
    expect(calls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.complete();
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
  testWidgets('Khmer label and message fit 300 px at 2x text', (tester) async {
    await tester.pumpWidget(
      host(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: SizedBox(
            width: 300,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const TapformTextField(
                  label: 'អាសយដ្ឋានអ៊ីមែល',
                  errorText: 'សូមបញ្ចូលអាសយដ្ឋានអ៊ីមែល',
                ),
                TapformButton.primary(
                  label: 'សូមស្វាគមន៍',
                  isFullWidth: true,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('សូមស្វាគមន៍'), findsOneWidget);
  });
  testWidgets('loading switch puts every variant in its loading state', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 3000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const DesignSystemPreview());
    await tester.tap(find.byType(DsAdaptiveSwitch));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.byType(CircularProgressIndicator),
      findsNWidgets(TapformButtonVariant.values.length),
    );
  });
}
