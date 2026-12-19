import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../execution/execution_engine.dart';
import '../l10n/app_localizations.dart';
<<<<<<< HEAD
import 'workspace_theme.dart';
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e

extension WorkspaceContext on BuildContext {
  AppLocalizations get strings => AppLocalizations.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
}

String timerText(
  BuildContext context,
  Duration duration, {
  bool roundUp = false,
}) {
  final digits = NumberFormat(
    '00',
    Localizations.localeOf(context).toLanguageTag(),
  );
  final extra = roundUp ? Duration.microsecondsPerSecond - 1 : 0;
  final seconds =
      (duration.inMicroseconds + extra) ~/ Duration.microsecondsPerSecond;
  final minutes = digits.format(seconds ~/ 60 % 60);
  final remainder = digits.format(seconds % 60);
  return seconds < 3600
      ? '$minutes:$remainder'
      : '${digits.format(seconds ~/ 3600)}:$minutes:$remainder';
}

String resultLabel(AppLocalizations strings, ActivityResult result) =>
    switch (result) {
      ActivityResult.completed => strings.completed,
      ActivityResult.notDone => strings.notDone,
      ActivityResult.deferred => strings.deferred,
    };

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
<<<<<<< HEAD
    this.padding = const EdgeInsets.all(WorkspaceStyle.padding),
    this.gradient,
=======
    this.padding = const EdgeInsets.all(20),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
<<<<<<< HEAD
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: DecoratedBox(
      decoration: BoxDecoration(gradient: gradient),
      child: Padding(padding: padding, child: child),
    ),
=======

  @override
  Widget build(BuildContext context) => Card.outlined(
    margin: EdgeInsets.zero,
    child: Padding(padding: padding, child: child),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
  );
}

class SectionHeading extends StatelessWidget {
<<<<<<< HEAD
  const SectionHeading({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
  });
  final String title;
  final String? subtitle;
  final IconData? icon;
=======
  const SectionHeading({super.key, required this.title, this.subtitle});
  final String title;
  final String? subtitle;
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
<<<<<<< HEAD
        Semantics(
          header: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (icon case final symbol?) ...[
                IconBadge(icon: symbol),
                const SizedBox(width: WorkspaceStyle.small),
              ],
              Expanded(child: Text(title, style: text.headlineSmall)),
            ],
          ),
        ),
=======
        Semantics(header: true, child: Text(title, style: text.headlineSmall)),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
        if (subtitle case final description?) ...[
          const SizedBox(height: 5),
          Text(
            description,
            style: text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

<<<<<<< HEAD
class IconBadge extends StatelessWidget {
  const IconBadge({super.key, required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.primaryContainer,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Padding(
      padding: const EdgeInsets.all(7),
      child: Icon(icon, size: 20, color: context.colors.onPrimaryContainer),
    ),
  );
}

enum WorkspaceArtwork {
  planner,
  execution,
  decision;

  Widget image(double width) => Image.asset(
    'assets/illustrations/$name.webp',
    width: width,
    height: width,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
}

class WorkspaceBackdrop extends StatelessWidget {
  const WorkspaceBackdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colors.surfaceContainerHigh,
            colors.surface,
            colors.surfaceContainer,
          ],
          stops: const [0, .50, 1],
        ),
      ),
      child: CustomPaint(painter: _BackdropPainter(colors), child: child),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter(this.colors);
  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final dark = colors.brightness == Brightness.dark;
    final blueWave = Path()
      ..moveTo(0, h - 46)
      ..cubicTo(w * .23, h - 140, w * .44, h + 26, w, h - 82)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    final jadeWave = Path()
      ..moveTo(0, h - 16)
      ..cubicTo(w * .35, h - 105, w * .69, h + 23, w, h - 44)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      blueWave,
      Paint()..color = WorkspaceStyle.sky.withValues(alpha: dark ? .10 : .18),
    );
    canvas.drawPath(
      jadeWave,
      Paint()
        ..color = WorkspaceStyle.success(colors)
            .withValues(alpha: dark ? .09 : .12),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BackdropPainter oldDelegate) =>
      oldDelegate.colors != colors;
}

class PrimaryWorkspaceAction extends StatelessWidget {
  const PrimaryWorkspaceAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: WorkspaceStyle.action,
      borderRadius: BorderRadius.circular(WorkspaceStyle.radius),
      boxShadow: [
        BoxShadow(
          color: WorkspaceStyle.deepBlue.withValues(alpha: .23),
          blurRadius: 12,
          offset: const Offset(0, 5),
        ),
      ],
    ),
    child: FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        overlayColor: Colors.white,
        shadowColor: Colors.transparent,
      ),
    ),
  );
}

class WorkspaceStatus extends StatelessWidget {
  const WorkspaceStatus({
    super.key,
    required this.label,
    this.icon,
    this.color,
  });
  final String label;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? context.colors.onSecondaryContainer;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: color == null
            ? context.colors.secondaryContainer
            : Color.alphaBlend(
                ink.withValues(alpha: .14),
                context.colors.surfaceContainerLowest,
              ),
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon case final symbol?) ...[
              Icon(symbol, size: 16, color: ink),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DeleteItemButton extends StatelessWidget {
  const DeleteItemButton({
    super.key,
    required this.name,
    required this.warning,
    required this.onConfirmed,
  });

  final String name;
  final String warning;
  final VoidCallback onConfirmed;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final title = strings.deleteItem(name);
    return IconButton(
      tooltip: title,
      icon: const Icon(Icons.delete_outline_rounded),
      onPressed: () async {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(warning),
            scrollable: true,
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(strings.cancel),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: context.colors.error,
                  foregroundColor: context.colors.onError,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: Text(strings.delete),
              ),
            ],
          ),
        );
        if (confirmed == true) onConfirmed();
      },
    );
  }
}

=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
class EmptyWorkspace extends StatelessWidget {
  const EmptyWorkspace({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.action,
<<<<<<< HEAD
    this.artwork,
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
  });

  final IconData icon;
  final String title;
  final String? description;
  final Widget? action;
<<<<<<< HEAD
  final WorkspaceArtwork? artwork;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.all(WorkspaceStyle.padding),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: SectionHeading(title: title, icon: icon),
            ),
            if (artwork case final asset?) asset.image(56),
          ],
        ),
=======

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.all(28),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 28, color: context.colors.primary),
        const SizedBox(height: 14),
        Text(title, style: Theme.of(context).textTheme.titleLarge),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
        if (description case final value?) ...[
          const SizedBox(height: 6),
          Text(value),
        ],
        if (action case final widget?) ...[const SizedBox(height: 14), widget],
      ],
    ),
  );
}
