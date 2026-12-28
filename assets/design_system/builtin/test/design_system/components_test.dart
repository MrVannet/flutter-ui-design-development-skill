// The template cannot know the host package name, so it imports lib relatively.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/design_system/design_system.dart';
import '../../lib/design_system_preview.dart';

Widget host(Widget child) => MaterialApp(
  theme: AppTheme.light(),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('long error message is not cut off', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    const message = 'អ៊ីមែលនេះមានគណនីរួចហើយ Try another';
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 288,
          child: DsTextField(label: 'Email', errorText: message),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final text = tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(message), matching: find.byType(RichText)),
    );
    expect(text.didExceedMaxLines, isFalse);
  });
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
  testWidgets('password can be shown and hidden', (tester) async {
    bool obscured() =>
        tester.widget<EditableText>(find.byType(EditableText)).obscureText;
    await tester.pumpWidget(
      host(const DsTextField(label: 'Password', obscureText: true)),
    );
    expect(obscured(), isTrue);
    expect(
      tester.getSize(find.byType(IconButton)).shortestSide,
      greaterThanOrEqualTo(48),
    );
    await tester.tap(find.byTooltip('Show text'));
    await tester.pump();
    expect(obscured(), isFalse);
    await tester.tap(find.byTooltip('Hide text'));
    await tester.pump();
    expect(obscured(), isTrue);
  });
  testWidgets('Next on a password goes to the next field', (tester) async {
    bool focused(int index) => tester
        .widget<EditableText>(find.byType(EditableText).at(index))
        .focusNode
        .hasFocus;
    await tester.pumpWidget(
      host(
        const Column(
          children: [
            DsTextField(
              label: 'Password',
              obscureText: true,
              textInputAction: TextInputAction.next,
            ),
            DsTextField(label: 'Confirm'),
          ],
        ),
      ),
    );
    await tester.tap(find.byType(EditableText).first);
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(focused(1), isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
    // Tab still reaches the show button.
    await tester.tap(find.byType(EditableText).first);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focused(0) || focused(1), isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(find.byTooltip('Hide text'), findsOneWidget);
  });
  testWidgets('stepper fits a narrow card with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    for (final width in [100.0, 136.0, 160.0]) {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: width,
            child: DsQuantityStepper(value: 12, onChanged: (_) {}),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    }
  });
  testWidgets('keyboard action, submit and formatters reach the field', (
    tester,
  ) async {
    String? submitted;
    await tester.pumpWidget(
      host(
        DsTextField(
          label: 'Code',
          textInputAction: TextInputAction.send,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onSubmitted: (value) => submitted = value,
        ),
      ),
    );
    await tester.enterText(find.byType(DsTextField), 'a1b2');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    expect(submitted, '12');
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).textInputAction,
      TextInputAction.send,
    );
  });
  testWidgets('validator error is shown before a server error', (tester) async {
    final key = GlobalKey<FormState>();
    await tester.pumpWidget(
      host(
        Form(
          key: key,
          child: DsTextField(
            label: 'Email',
            errorText: 'Already in use',
            validator: (value) => (value ?? '').isEmpty ? 'Required' : null,
          ),
        ),
      ),
    );
    expect(find.text('Already in use'), findsOneWidget);
    expect(key.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsOneWidget);
    expect(find.text('Already in use'), findsNothing);
    await tester.enterText(find.byType(DsTextField), 'a@example.com');
    expect(key.currentState!.validate(), isTrue);
  });
  testWidgets('stepper announces what its value means', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        DsQuantityStepper(value: 3, valueLabel: 'Tickets', onChanged: (_) {}),
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Tickets')),
      isSemantics(label: 'Tickets', value: '3', isLiveRegion: true),
    );
    handle.dispose();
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
