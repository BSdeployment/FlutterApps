import 'package:material_ui/material_ui.dart';

abstract final class WorkspaceStyle {
  static const small = 8.0;
  static const gap = 16.0;
  static const padding = 20.0;
  static const radius = 24.0;
  static const controlRadius = 16.0;
  static const motion = Duration(milliseconds: 180);

  static const blueInk = Color(0xFF10254D);
  static const blue = Color(0xFF0759BD);
  static const deepBlue = Color(0xFF063B85);
  static const sky = Color(0xFF60AEF5);
  static const jade = Color(0xFF087F68);

  static Color success(ColorScheme colors) =>
      colors.brightness == Brightness.light ? jade : const Color(0xFF72DCC0);

  static Color waiting(ColorScheme colors) =>
      colors.brightness == Brightness.light
      ? const Color(0xFF85500D)
      : const Color(0xFFFFCB84);

  static LinearGradient header(ColorScheme colors) => LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [colors.surfaceContainerLowest, colors.surfaceContainerHigh],
  );

  static const action = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [Color(0xFF086BC9), deepBlue],
  );
}

ThemeData workspaceTheme(Brightness brightness) {
  final isLight = brightness == Brightness.light;
  final colors =
      ColorScheme.fromSeed(
        seedColor: WorkspaceStyle.blue,
        brightness: brightness,
      ).copyWith(
        primary: isLight ? WorkspaceStyle.blue : const Color(0xFF9BCBFF),
        onPrimary: isLight ? Colors.white : const Color(0xFF10294A),
        primaryContainer: isLight
            ? const Color(0xFFD6E9FD)
            : const Color(0xFF213D60),
        onPrimaryContainer: isLight
            ? WorkspaceStyle.blueInk
            : const Color(0xFFE0EEFF),
        secondaryContainer: isLight
            ? const Color(0xFFD9EAFC)
            : const Color(0xFF253F5C),
        onSecondaryContainer: isLight
            ? WorkspaceStyle.deepBlue
            : const Color(0xFFD3E7FF),
        surface: isLight ? const Color(0xFFEFF6FC) : const Color(0xFF101B2C),
        surfaceContainerLowest: isLight
            ? Colors.white
            : const Color(0xFF182539),
        surfaceContainerLow: isLight
            ? const Color(0xFFF5F9FE)
            : const Color(0xFF1C2B40),
        surfaceContainer: isLight
            ? const Color(0xFFEAF3FC)
            : const Color(0xFF21334B),
        surfaceContainerHigh: isLight
            ? const Color(0xFFE3F0FE)
            : const Color(0xFF253952),
        surfaceContainerHighest: isLight
            ? const Color(0xFFD5E5F5)
            : const Color(0xFF344A64),
        onSurface: isLight ? WorkspaceStyle.blueInk : const Color(0xFFEAF3FF),
        onSurfaceVariant: isLight
            ? const Color(0xFF536B85)
            : const Color(0xFFB5C7DE),
        outline: isLight ? const Color(0xFF637F9D) : const Color(0xFF90A8C3),
        outlineVariant: isLight
            ? const Color(0xFFC4DAEF)
            : const Color(0xFF3C526D),
      );
  final theme = ThemeData(colorScheme: colors);
  final controlBorderRadius = BorderRadius.circular(
    WorkspaceStyle.controlRadius,
  );
  final roundControl = RoundedRectangleBorder(
    borderRadius: controlBorderRadius,
  );
  final actionShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(WorkspaceStyle.radius),
  );
  final text = theme.textTheme;
  return theme.copyWith(
    scaffoldBackgroundColor: colors.surface,
    textTheme: text.copyWith(
      headlineMedium: text.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
      ),
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: colors.surfaceContainerHigh,
      foregroundColor: colors.onSurface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleTextStyle: text.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLowest,
      shadowColor: const Color(0xFF0B4377)
          .withValues(alpha: isLight ? 0.23 : 0.36),
      elevation: isLight ? 3 : 1,
      surfaceTintColor: Colors.transparent,
      shape: actionShape.copyWith(
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shape: actionShape.copyWith(
        side: BorderSide(color: colors.outlineVariant),
      ),
      titleTextStyle: text.headlineSmall?.copyWith(
        color: colors.onSurface,
        fontWeight: FontWeight.w700,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerLow,
      border: OutlineInputBorder(borderRadius: controlBorderRadius),
      enabledBorder: OutlineInputBorder(
        borderRadius: controlBorderRadius,
        borderSide: BorderSide(color: colors.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: controlBorderRadius,
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: actionShape,
        minimumSize: const Size(48, 46),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: actionShape,
        minimumSize: const Size(48, 46),
        side: BorderSide(color: colors.outline),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: actionShape,
        minimumSize: const Size(48, 44),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surfaceContainerLow,
      indicatorColor: colors.primaryContainer,
      elevation: 1,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return text.labelMedium?.copyWith(
          color: selected ? colors.onPrimaryContainer : colors.onSurfaceVariant,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        );
      }),
    ),
    listTileTheme: ListTileThemeData(shape: roundControl),
    dividerTheme: DividerThemeData(color: colors.outlineVariant),
    popupMenuTheme: PopupMenuThemeData(
      color: colors.surfaceContainerLowest,
      shape: roundControl,
    ),
  );
}
