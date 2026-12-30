import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart' hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_localizations/syncfusion_localizations.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/database/city_database_helper.dart';
import '../../../core/database/fortress_database_helper.dart';
import '../../../core/database/gems_database_helper.dart';
import '../../../core/database/mushaf_database_helper.dart';
import '../../../core/database/names_of_database_helper.dart';
import '../../../core/database/service/database_gate.dart';
import '../../../core/database/sfq_database_helper.dart';
import '../../../core/database/tafseer_database_helper.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../state/main_settings_state.dart';
import 'home_page.dart';

class RootPage extends StatelessWidget {
  const RootPage({super.key});

  @override
  Widget build(BuildContext context) {
    final (mode, color) = context.select<MainSettingsState, (ThemeMode, Color)>(
      (s) => (
        s.themeMode,
        s.themeColor,
      ),
    );
    final appTheme = AppTheme(seedColor: color);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppStrings.appName,
      themeMode: mode,
      theme: appTheme.lightTheme,
      darkTheme: appTheme.darkTheme,
      onGenerateRoute: AppRoutes.onRouteGenerator,
      locale: const Locale('ru'),
      supportedLocales: const [Locale('ru')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        SfGlobalLocalizations.delegate,
      ],
      builder: (context, child) => ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: SafeArea(
          top: false,
          left: false,
          right: false,
          bottom: false,
          maintainBottomViewPadding: Platform.isAndroid,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
      home: DatabaseGate(
        databases: [
          MushafDatabaseHelper.instance,
          FortressDatabaseHelper.instance,
          CityDatabaseHelper.instance,
          SFQDatabaseHelper.instance,
          NamesOfDatabaseHelper.instance,
          GemsDatabaseHelper.instance,
          TafseerDatabaseHelper.instance,
        ],
        child: const HomePage(),
      ),
    );
  }
}
