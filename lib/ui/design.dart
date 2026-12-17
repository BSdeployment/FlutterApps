import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../execution/execution_engine.dart';
import '../l10n/app_localizations.dart';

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
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Card.outlined(
    margin: EdgeInsets.zero,
    child: Padding(padding: padding, child: child),
  );
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(title, style: text.headlineSmall)),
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

class EmptyWorkspace extends StatelessWidget {
  const EmptyWorkspace({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? description;
  final Widget? action;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.all(28),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 28, color: context.colors.primary),
        const SizedBox(height: 14),
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        if (description case final value?) ...[
          const SizedBox(height: 6),
          Text(value),
        ],
        if (action case final widget?) ...[const SizedBox(height: 14), widget],
      ],
    ),
  );
}
