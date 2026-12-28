import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_demo/main.dart';
import 'package:flutter_ui_demo/features/catalog/model/catalog_model.dart';
import 'package:flutter_ui_demo/features/catalog/repository/catalog_repository.dart';
import 'package:flutter_ui_demo/features/catalog/viewmodel/catalog_view_model_cubit.dart';
import 'package:flutter_ui_demo/features/catalog/viewmodel/catalog_view_model_state.dart';
import 'package:flutter_ui_demo/localization/english.dart';
import 'package:flutter_ui_demo/localization/khmer.dart';
import 'package:flutter_ui_demo/localization/language.dart';

class ControlledRepository implements CatalogRepository {
  final requests = <Completer<List<CatalogItem>>>[];

  @override
  Future<List<CatalogItem>> fetch() {
    final completer = Completer<List<CatalogItem>>();
    requests.add(completer);
    return completer.future;
  }
}

class ErrorRecordingCubit extends CatalogViewModelCubit {
  ErrorRecordingCubit(super.repository);
  final errors = <Object>[];

  @override
  void onError(Object error, StackTrace stackTrace) {
    errors.add(error);
    super.onError(error, stackTrace);
  }
}

/// Fixed frames: a pending refresh spins forever, so it never settles.
Future<void> pumpRefresh(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  test('Cubit guards duplicate load and supports retry', () async {
    final repo = ControlledRepository();
    final cubit = CatalogViewModelCubit(repo);
    final first = cubit.load();
    await cubit.load();
    expect(repo.requests.length, 1);
    expect(cubit.state.status, CatalogStatus.loading);
    repo.requests.first.completeError(StateError('fixture error'));
    await first;
    expect(cubit.state.status, CatalogStatus.failure);
    final second = cubit.load();
    repo.requests.last.complete(const []);
    await second;
    expect(cubit.state.status, CatalogStatus.success);
    expect(cubit.state.items, isEmpty);
    await cubit.close();
  });

  test('Cubit reports load errors for logging', () async {
    final repo = ControlledRepository();
    final cubit = ErrorRecordingCubit(repo);
    final load = cubit.load();
    final error = StateError('fixture error');
    repo.requests.single.completeError(error);
    await load;
    expect(cubit.errors, [error]);
    expect(cubit.state.status, CatalogStatus.failure);
    await cubit.close();
  });

  testWidgets('loading, error, retry and empty', (tester) async {
    final repo = ControlledRepository();
    await tester.pumpWidget(DemoApp(repository: repo));
    expect(find.text('Loading catalog'), findsOneWidget);
    repo.requests.first.completeError(StateError('fixture error'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load catalog'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(repo.requests.length, 2);
    repo.requests.last.complete(const []);
    await tester.pumpAndSettle();
    expect(find.text('Catalog is empty'), findsOneWidget);
    expect(find.text('No items found'), findsNothing);
  });

  testWidgets('responsive catalog and search', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(320, 700));
    await tester.pumpWidget(const DemoApp());
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('catalog_item_notebook')), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('catalog_search')),
      'zzzz',
    );
    await tester.pumpAndSettle();
    expect(find.text('No items found'), findsOneWidget);
    expect(find.text('Catalog is empty'), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('catalog_search')), '');
    for (final width in [600.0, 840.0, 1024.0]) {
      await tester.binding.setSurfaceSize(Size(width, 800));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('large text and semantics preserve screen access', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    await tester.binding.setSurfaceSize(const Size(320, 800));
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const DemoApp());
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Search catalog'), findsWidgets);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('empty catalog can be refreshed', (tester) async {
    final repo = ControlledRepository();
    await tester.pumpWidget(DemoApp(repository: repo));
    repo.requests.first.complete(const []);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Refresh'));
    await pumpRefresh(tester);
    expect(repo.requests.length, 2);
    expect(find.byType(RefreshProgressIndicator), findsOneWidget);
    repo.requests.last.complete(const [CatalogItem('a', 'Lamp', 'LED')]);
    await tester.pumpAndSettle();
    expect(find.text('Lamp'), findsOneWidget);
  });

  testWidgets('refresh keeps content through loading and failure', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    // Tall, because the test font's wide glyphs wrap Khmer onto many lines.
    await tester.binding.setSurfaceSize(const Size(320, 2000));
    final repo = ControlledRepository();
    await tester.pumpWidget(
      DemoApp(repository: repo, locale: const Locale('km', 'KH')),
    );
    repo.requests.first.complete(const [CatalogItem('a', 'Lamp', 'LED')]);
    await tester.pumpAndSettle();
    final banner = find.text(trKM['catalog_refresh_failed']!);

    await tester.fling(find.text('Lamp'), const Offset(0, 900), 1000);
    await pumpRefresh(tester);
    expect(repo.requests.length, 2);
    expect(find.text('Lamp'), findsOneWidget);
    repo.requests.last.completeError(StateError('fixture error'));
    await tester.pumpAndSettle();
    expect(find.text('Lamp'), findsOneWidget);
    expect(banner, findsOneWidget);

    await tester.tap(find.text(trKM['retry']!));
    await pumpRefresh(tester);
    expect(repo.requests.length, 3);
    expect(find.byType(RefreshProgressIndicator), findsOneWidget);
    expect(find.text('Lamp'), findsOneWidget);
    repo.requests.last.complete(const [CatalogItem('b', 'Clock', 'Quartz')]);
    await tester.pumpAndSettle();
    expect(find.text('Clock'), findsOneWidget);
    expect(find.text('Lamp'), findsNothing);
    expect(banner, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search announces the count and can be cleared', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const DemoApp());
    await tester.pumpAndSettle();
    expect(find.byTooltip('Clear search'), findsNothing);
    await tester.enterText(find.byType(TextField), 'pen');
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('1 item found')),
      isSemantics(label: '1 item found', isLiveRegion: true),
    );
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('catalog_item_notebook')), findsOneWidget);
    expect(find.text('1 item found'), findsNothing);
    semantics.dispose();
  });

  testWidgets('search matches names and descriptions', (tester) async {
    await tester.pumpWidget(const DemoApp());
    await tester.pumpAndSettle();
    for (final query in ['notebook', 'HARDCOVER']) {
      await tester.enterText(find.byType(TextField), query);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('catalog_item_notebook')),
        findsOneWidget,
      );
      expect(find.byType(Card), findsOneWidget);
    }
  });

  testWidgets('status title is its own centered heading', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const DemoApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    final title = find.text('No items found');
    expect(
      tester.getSemantics(title),
      isSemantics(label: 'No items found', isHeader: true, isLiveRegion: true),
    );
    expect(tester.widget<Text>(title).textAlign, TextAlign.center);
    semantics.dispose();
  });

  testWidgets('status panels of different heights do not jump', (tester) async {
    final repo = ControlledRepository();
    await tester.pumpWidget(DemoApp(repository: repo));
    repo.requests.first.completeError(StateError('fixture error'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    expect(find.text('Could not load catalog'), findsOneWidget);
    final during = tester.getTopLeft(find.text('Loading catalog')).dy;
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Could not load catalog'), findsNothing);
    expect(tester.getTopLeft(find.text('Loading catalog')).dy, during);
  });

  testWidgets('dragging closes the keyboard in landscape', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(844, 390);
    tester.view.viewInsets = const FakeViewPadding(bottom: 210);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const DemoApp());
    await tester.pumpAndSettle();
    await tester.showKeyboard(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.dragFrom(const Offset(400, 150), const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    expect(find.text('No items found').hitTestable(), findsOneWidget);
  });

  testWidgets('wide grid is lazy, even and scrolls from the margin', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(1376, 1032));
    final repo = ControlledRepository();
    await tester.pumpWidget(DemoApp(repository: repo));
    repo.requests.first.complete([
      for (var i = 0; i < 200; i++)
        CatalogItem('$i', 'Item $i', i.isEven ? 'Short' : 'Long text ' * 12),
    ]);
    await tester.pumpAndSettle();
    expect(find.byType(Card).evaluate().length, lessThan(60));
    final first = find.byKey(const ValueKey('catalog_item_0'));
    final second = find.byKey(const ValueKey('catalog_item_1'));
    expect(tester.getSize(first).height, tester.getSize(second).height);
    final before = tester.getTopLeft(first).dy;
    await tester.dragFrom(const Offset(40, 700), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(first).dy, lessThan(before));
  });

  test('every language has the same keys', () {
    for (final entry in Language.keys.entries) {
      expect(entry.value.keys.toSet(), trEN.keys.toSet(), reason: entry.key);
    }
  });

  testWidgets('Khmer strings fit narrow and large-text layouts', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    await tester.binding.setSurfaceSize(const Size(320, 800));
    await tester.pumpWidget(const DemoApp(locale: Locale('km', 'KH')));
    await tester.pumpAndSettle();
    expect(find.text(trKM['catalog_heading']!), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text(trKM['catalog_no_results']!), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
