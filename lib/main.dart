import 'package:material_ui/material_ui.dart';

import 'execution/execution_engine.dart';
import 'l10n/app_localizations.dart';
import 'planner_page.dart';

void main() => runApp(const MainApp());

class MainApp extends StatefulWidget {
  const MainApp({super.key, this.clock});

  final ExecutionClock? clock;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale;

  ThemeData _theme(Brightness brightness) {
    final colors = ColorScheme.fromSeed(
      seedColor: const Color(0xFF58ADFF),
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      locale: _locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: _themeMode,
      home: PlannerPage(
        clock: widget.clock,
        themeMode: _themeMode,
        languageCode: _locale?.languageCode ?? '',
        onThemeChanged: (mode) => setState(() => _themeMode = mode),
        onLanguageChanged: (code) {
          setState(() => _locale = code.isEmpty ? null : Locale(code));
        },
      ),
    );
  }
}
