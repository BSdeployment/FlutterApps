import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'execution/execution_engine.dart';
import 'l10n/app_localizations.dart';
import 'notifications/platform_activity_notifications.dart';
import 'ui/design.dart';
import 'ui/workspace_shell.dart';
import 'workspace/local_store.dart';
import 'workspace/private_directory.dart';
import 'workspace/workspace.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MainApp(persistent: true));
}

class MainApp extends StatefulWidget {
  const MainApp({super.key, this.clock, this.persistent = false});

  final ExecutionClock? clock;
  final bool persistent;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  LocalStore? _store;
  Workspace? _workspace;
  late final ExecutionClock _clock;
  late Future<Workspace> _opening;
  int _notificationOpenCount = 0;

  @override
  void initState() {
    super.initState();
    final anchor = DateTime.now().toUtc();
    final elapsed = Stopwatch()..start();
    _clock = widget.clock ?? () => anchor.add(elapsed.elapsed);
    _opening = _open();
  }

  Future<Workspace> _open() async {
    if (widget.persistent) _store ??= LocalStore(await openStorageFile());
    final workspace = _workspace ??= Workspace(
      clock: _clock,
      store: _store,
      notifications: widget.persistent
          ? PlatformActivityNotifications.create(
              onOpenExecution: _openExecutionFromNotification,
              clock: _clock,
            )
          : null,
    );
    await workspace.load();
    return workspace;
  }

  void _openExecutionFromNotification() {
    if (mounted) setState(() => _notificationOpenCount++);
  }

  @override
  void dispose() {
    _workspace?.dispose();
    unawaited(_store?.close());
    super.dispose();
  }

  ThemeData _theme(Brightness brightness) {
    final colors = ColorScheme.fromSeed(
      seedColor: const Color(0xFF58ADFF),
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );
    final theme = ThemeData(colorScheme: colors);
    return theme.copyWith(
      scaffoldBackgroundColor: colors.surface,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainerLow,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(13)),
      ),
      cardTheme: CardThemeData(
        color: colors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),
      textTheme: theme.textTheme.copyWith(
        headlineMedium: theme.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        headlineSmall: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        titleLarge: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        indicatorColor: colors.secondaryContainer,
      ),
    );
  }

  Widget _app(WorkspacePreferences preferences, Widget page) => MaterialApp(
    debugShowCheckedModeBanner: false,
    onGenerateTitle: (context) => context.strings.appName,
    locale: preferences.language.isEmpty ? null : Locale(preferences.language),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    themeMode: switch (preferences.appearance) {
      Appearance.system => ThemeMode.system,
      Appearance.light => ThemeMode.light,
      Appearance.dark => ThemeMode.dark,
    },
    home: page,
  );

  @override
  Widget build(BuildContext context) => FutureBuilder<Workspace>(
    future: _opening,
    builder: (context, opening) {
      final workspace = opening.data;
      if (workspace != null && !opening.hasError) {
        return ListenableBuilder(
          listenable: workspace,
          builder: (context, _) => _app(
            workspace.snapshot.preferences,
            WorkspaceShell(
              workspace: workspace,
              notificationOpenCount: _notificationOpenCount,
            ),
          ),
        );
      }
      return _app(
        const WorkspacePreferences(),
        Builder(
          builder: (context) {
            final strings = context.strings;
            return Scaffold(
              body: SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: opening.hasError
                        ? EmptyWorkspace(
                            icon: Icons.storage_rounded,
                            title: strings.storageIssue,
                            action: FilledButton(
                              onPressed: () =>
                                  setState(() => _opening = _open()),
                              child: Text(strings.tryAgain),
                            ),
                          )
                        : CircularProgressIndicator(
                            semanticsLabel: strings.loading,
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    },
  );
}
