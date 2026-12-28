import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/design_system/design_system.dart';
import 'features/catalog/repository/catalog_repository.dart';
import 'features/catalog/view/catalog_screen.dart';
import 'features/catalog/viewmodel/catalog_view_model_cubit.dart';
import 'localization/language.dart';

void main() => runApp(const DemoApp());

class DemoApp extends StatelessWidget {
  const DemoApp({super.key, this.repository, this.locale});
  final CatalogRepository? repository;

  /// Null follows the device language.
  final Locale? locale;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Flutter UI Demo',
    debugShowCheckedModeBanner: false,
    locale: locale,
    supportedLocales: Language.supportedLocales,
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: AppTheme.light(extensions: [dsTapformTheme()]),
    darkTheme: AppTheme.dark(extensions: [dsTapformTheme()]),
    home: BlocProvider(
      create: (_) =>
          CatalogViewModelCubit(repository ?? DemoCatalogRepository())..load(),
      child: const CatalogScreen(),
    ),
  );
}
