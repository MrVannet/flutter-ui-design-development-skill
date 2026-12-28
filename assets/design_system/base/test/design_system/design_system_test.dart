// The template cannot know the host package name, so it imports lib relatively.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/design_system/design_system.dart';

Widget host(Widget child) => MaterialApp(
  theme: AppTheme.light(),
  home: Scaffold(body: Center(child: child)),
);

class _Counter extends StatefulWidget {
  const _Counter();
  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int count = 0;
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => setState(() => count++),
    child: Text('count $count'),
  );
}

class _HostExtension extends ThemeExtension<_HostExtension> {
  const _HostExtension();
  @override
  _HostExtension copyWith() => this;
  @override
  _HostExtension lerp(_HostExtension? other, double t) => this;
}

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
}

void main() {
  test('tokens interpolate and themes contain extension', () {
    const a = DsTokens();
    final b = a.copyWith(spaceM: 32);
    expect(a.lerp(b, .5).spaceM, 24);
    expect(AppTheme.light().extension<DsTokens>(), isNotNull);
    expect(AppTheme.dark().brightness, Brightness.dark);
  });
  test('layout boundaries', () {
    expect(DsBreakpoints.classify(599), DsSize.compact);
    expect(DsBreakpoints.classify(600), DsSize.medium);
    expect(DsBreakpoints.classify(840), DsSize.expanded);
  });
  testWidgets('glass fallback has no blur', (tester) async {
    await tester.pumpWidget(
      host(const DsGlassSurface(allowBlur: false, child: Text('Glass'))),
    );
    expect(find.byType(BackdropFilter), findsNothing);
  });
  testWidgets('responsive switches with local constraints', (tester) async {
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 300,
          child: DsResponsive(
            compact: Text('compact'),
            expanded: Text('expanded'),
          ),
        ),
      ),
    );
    expect(find.text('compact'), findsOneWidget);
  });
  testWidgets('reduced motion has zero duration', (tester) async {
    await tester.pumpWidget(
      host(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (context) {
              expect(DsMotion.duration(context), Duration.zero);
              return const Text('Accessible');
            },
          ),
        ),
      ),
    );
    expect(find.text('Accessible'), findsOneWidget);
  });
  testWidgets('navigation keeps body state across breakpoints', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(500, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: DsNavigation(
          destinations: const [
            DsDestination(label: 'Home', icon: Icons.home),
            DsDestination(label: 'More', icon: Icons.menu),
          ],
          selectedIndex: 0,
          onSelected: (_) {},
          body: const _Counter(),
        ),
      ),
    );
    await tester.tap(find.text('count 0'));
    await tester.pump();
    expect(find.byType(NavigationBar), findsOneWidget);
    tester.view.physicalSize = const Size(700, 800);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('count 1'), findsOneWidget);
    tester.view.physicalSize = const Size(500, 800);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('count 1'), findsOneWidget);
  });
  testWidgets('rail scrolls with large text in landscape', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(740, 360);
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    var selected = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: DsNavigation(
          destinations: [
            for (var i = 0; i < 5; i++)
              DsDestination(label: 'Item $i', icon: Icons.home),
          ],
          selectedIndex: selected,
          onSelected: (value) => selected = value,
          body: const SizedBox(),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(NavigationRail)).height,
      greaterThan(360),
    );
    await tester.ensureVisible(find.text('Item 4'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Item 4'));
    expect(selected, 4);
  });
  testWidgets('long confirmation scrolls and keeps its buttons', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 480);
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(host(const SizedBox()));
    final result = showDsConfirmation(
      tester.element(find.byType(SizedBox).first),
      title: 'Delete this address?',
      message: 'A long explanation. ' * 20,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(await result, isTrue);
  });
  test('every text role has room for Khmer marks', () {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      final t = theme.textTheme;
      for (final style in [
        t.displayLarge,
        t.displayMedium,
        t.displaySmall,
        t.headlineLarge,
        t.headlineMedium,
        t.headlineSmall,
        t.titleLarge,
        t.titleMedium,
        t.titleSmall,
        t.bodyLarge,
        t.bodyMedium,
        t.bodySmall,
        t.labelLarge,
        t.labelMedium,
        t.labelSmall,
      ]) {
        expect(style?.height, 1.4);
      }
    }
  });
  testWidgets('feedback kinds have distinct, readable colors', (tester) async {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      final backgrounds = <Color?>{};
      for (final kind in DsFeedbackKind.values) {
        await tester.pumpWidget(
          Theme(
            data: theme,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: DsFeedback(message: 'Message', kind: kind),
            ),
          ),
        );
        final box =
            tester.widget<Container>(find.byType(Container)).decoration!
                as BoxDecoration;
        final foreground = tester
            .widget<Text>(find.text('Message'))
            .style!
            .color!;
        expect(contrast(box.color!, foreground), greaterThanOrEqualTo(4.5));
        backgrounds.add(box.color);
      }
      expect(backgrounds, hasLength(DsFeedbackKind.values.length));
    }
  });
  testWidgets('feedback announces its kind with the message', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(const DsFeedback(message: 'Saved', kind: DsFeedbackKind.success)),
    );
    expect(
      tester.getSemantics(find.byType(DsFeedback)).label,
      'Success\nSaved',
    );
    await tester.pumpWidget(
      host(
        const DsFeedback(
          message: 'Saved',
          kind: DsFeedbackKind.success,
          kindLabel: 'ជោគជ័យ',
        ),
      ),
    );
    expect(tester.getSemantics(find.byType(DsFeedback)).label, 'ជោគជ័យ\nSaved');
    handle.dispose();
  });
  test('theme keeps host extensions next to its own', () {
    final theme = AppTheme.dark(extensions: [const _HostExtension()]);
    expect(theme.extension<_HostExtension>(), isNotNull);
    expect(theme.extension<DsTokens>(), isNotNull);
    expect(theme.extension<DsStatusColors>(), isNotNull);
  });
  testWidgets('tappable card is announced as one button', (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      host(DsCard(onTap: () => taps++, child: const Text('Order 1'))),
    );
    final data = tester.getSemantics(find.text('Order 1')).getSemanticsData();
    expect(data.label, 'Order 1');
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    expect(
      find.ancestor(
        of: find.byType(Card),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.button == true,
        ),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Order 1'));
    expect(taps, 1);
    handle.dispose();
  });
  testWidgets('glass is opaque by default and keeps ink visible', (
    tester,
  ) async {
    for (final blur in [null, true]) {
      final tile = ListTile(title: const Text('Item'), onTap: () {});
      await tester.pumpWidget(
        host(
          blur == null
              ? DsGlassSurface(child: tile)
              : DsGlassSurface(allowBlur: blur, child: tile),
        ),
      );
      expect(
        find.byType(BackdropFilter),
        blur == null ? findsNothing : findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(DsGlassSurface),
          matching: find.byWidgetPredicate(
            (w) => w is Material && w.type == MaterialType.transparency,
          ),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });
}
