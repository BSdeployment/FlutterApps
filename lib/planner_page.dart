import 'dart:async';

import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'execution/execution_engine.dart';
import 'l10n/app_localizations.dart';

class PlannerPage extends StatefulWidget {
  const PlannerPage({
    super.key,
    this.clock,
    required this.themeMode,
    required this.languageCode,
    required this.onThemeChanged,
    required this.onLanguageChanged,
  });

  final ExecutionClock? clock;
  final ThemeMode themeMode;
  final String languageCode;
  final ValueChanged<ThemeMode> onThemeChanged;
  final ValueChanged<String> onLanguageChanged;

  @override
  State<PlannerPage> createState() => _PlannerPageState();
}

class _PlannerPageState extends State<PlannerPage> {
  final _blockForm = GlobalKey<FormState>();
  final _activityForm = GlobalKey<FormState>();
  final _blockNameInput = TextEditingController();
  final _activityNameInput = TextEditingController();
  final _minutesInput = TextEditingController();
  final _activities = <PlannedActivity>[];
  late final ExecutionClock _clock;
  late final ExecutionEngine _engine;
  Timer? _ticker;
  String? _blockName;

  AppLocalizations get _strings => AppLocalizations.of(context);
  ExecutionSession? get _session => _engine.activeSession;

  @override
  void initState() {
    super.initState();
    final wallStart = DateTime.now().toUtc();
    final elapsed = Stopwatch()..start();
    _clock = widget.clock ?? () => wallStart.add(elapsed.elapsed);
    _engine = ExecutionEngine(clock: _clock);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _blockNameInput.dispose();
    _activityNameInput.dispose();
    _minutesInput.dispose();
    super.dispose();
  }

  void _updateExecution(VoidCallback change) {
    setState(change);
    if (_session?.hasRunningActivity ?? false) {
      _ticker ??= Timer.periodic(const Duration(milliseconds: 200), (_) {
        _updateExecution(_engine.refresh);
      });
    } else {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  String? _validateName(String? value) =>
      value == null || value.trim().isEmpty ? _strings.nameRequired : null;

  void _createBlock() {
    if (!_blockForm.currentState!.validate()) return;
    setState(() => _blockName = _blockNameInput.text.trim());
  }

  void _addActivity() {
    if (!_activityForm.currentState!.validate()) return;
    setState(() {
      _activities.add(
        PlannedActivity(
          id: '${_activities.length + 1}',
          name: _activityNameInput.text.trim(),
          duration: Duration(minutes: int.parse(_minutesInput.text)),
        ),
      );
      _activityNameInput.clear();
      _minutesInput.clear();
    });
  }

  void _startBlock() => _updateExecution(() {
    _engine.startSession(BlockPlan(name: _blockName!, activities: _activities));
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.timelapse_rounded, color: colors.primary),
            const SizedBox(width: 10),
            Flexible(child: Text(_strings.appName)),
          ],
        ),
        actions: [
          PopupMenuButton<ThemeMode>(
            icon: const Icon(Icons.contrast_rounded),
            tooltip: _strings.theme,
            initialValue: widget.themeMode,
            onSelected: widget.onThemeChanged,
            itemBuilder: (_) => [
              PopupMenuItem(
                value: ThemeMode.system,
                child: Text(_strings.system),
              ),
              PopupMenuItem(
                value: ThemeMode.light,
                child: Text(_strings.light),
              ),
              PopupMenuItem(value: ThemeMode.dark, child: Text(_strings.dark)),
            ],
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.language_rounded),
            tooltip: _strings.language,
            initialValue: widget.languageCode,
            onSelected: widget.onLanguageChanged,
            itemBuilder: (_) => [
              PopupMenuItem(value: '', child: Text(_strings.system)),
              PopupMenuItem(value: 'en', child: Text(_strings.english)),
              PopupMenuItem(value: 'he', child: Text(_strings.hebrew)),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 860;
            final padding = wide ? 32.0 : 16.0;
            return SingleChildScrollView(
              padding: EdgeInsets.all(padding),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1140),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _header(wide),
                      const SizedBox(height: 20),
                      if (wide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _planPanel()),
                            const SizedBox(width: 20),
                            Expanded(child: _executionPanel()),
                          ],
                        )
                      else ...[
                        _planPanel(),
                        const SizedBox(height: 16),
                        _executionPanel(),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _header(bool wide) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Padding(
        padding: EdgeInsets.all(wide ? 32 : 24),
        child: IconTheme.merge(
          data: IconThemeData(color: colors.onPrimaryContainer),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: colors.onPrimaryContainer),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _strings.today,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _blockName ?? _strings.welcomeTitle,
                  style:
                      (wide
                              ? theme.textTheme.displaySmall
                              : theme.textTheme.headlineMedium)
                          ?.copyWith(
                            color: colors.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                ),
                if (_blockName == null) ...[
                  const SizedBox(height: 8),
                  Text(_strings.welcomeBody),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _planPanel() {
    final session = _session;
    return _Panel(
      icon: Icons.view_agenda_outlined,
      title: _strings.planTitle,
      children: [
        if (_blockName == null)
          Form(
            key: _blockForm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _blockNameInput,
                  decoration: InputDecoration(labelText: _strings.blockName),
                  validator: _validateName,
                  onFieldSubmitted: (_) => _createBlock(),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _createBlock,
                  child: Text(_strings.createBlock),
                ),
              ],
            ),
          )
        else ...[
          for (final activity
              in session?.originalPlan.activities ?? _activities)
            _activityTile(activity, session),
          if (session == null) ...[
            _activityFormFields(),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _startBlock,
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(_strings.startBlock),
            ),
          ],
        ],
      ],
    );
  }

  Widget _activityFormFields() => Form(
    key: _activityForm,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final name = TextFormField(
          controller: _activityNameInput,
          decoration: InputDecoration(labelText: _strings.activityName),
          textInputAction: TextInputAction.next,
          validator: _validateName,
        );
        final minutes = TextFormField(
          controller: _minutesInput,
          decoration: InputDecoration(labelText: _strings.minutes),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (value) {
            final minutes = int.tryParse(value ?? '');
            return minutes == null || minutes < 1 || minutes > 1440
                ? _strings.invalidMinutes
                : null;
          },
          onFieldSubmitted: (_) => _addActivity(),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (constraints.maxWidth >= 360)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: name),
                  const SizedBox(width: 12),
                  SizedBox(width: 144, child: minutes),
                ],
              )
            else ...[
              name,
              const SizedBox(height: 12),
              minutes,
            ],
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _addActivity,
              icon: const Icon(Icons.add_rounded),
              label: Text(_strings.addActivity),
            ),
          ],
        );
      },
    ),
  );

  Widget _activityTile(PlannedActivity activity, ExecutionSession? session) {
    final run = session?.runs[activity.id];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        tileColor: Theme.of(context).colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(activity.name),
        subtitle: Text(
          _strings.durationInMinutes(activity.duration!.inMinutes),
        ),
        trailing: session != null && run == null
            ? TextButton(
                onPressed: session.hasPendingDecision
                    ? null
                    : () => _updateExecution(
                        () => _engine.startActivity(activity.id),
                      ),
                child: Text(_strings.startActivity),
              )
            : null,
      ),
    );
  }

  Widget _executionPanel() {
    final session = _session;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    if (session == null) {
      return _Panel(
        icon: Icons.timer_outlined,
        title: _strings.executionTitle,
        children: [
          Text(_strings.readyTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(_strings.readyBody),
        ],
      );
    }
    final now = _clock();
    return _Panel(
      icon: Icons.timer_outlined,
      title: _strings.executionTitle,
      children: [
        if (session.hasPendingDecision) ...[
          Text(
            _strings.pendingHint,
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
        ],
        for (final activity in session.originalPlan.activities)
          if (session.runs[activity.id] case final run?)
            _executionTile(activity, run, now),
        Text(_strings.nextActivity, style: theme.textTheme.labelLarge),
        const SizedBox(height: 4),
        Text(session.nextActivity?.name ?? _strings.noNextActivity),
        if (!session.hasRunningActivity &&
            !session.hasPendingDecision &&
            session.nextActivity == null) ...[
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => _updateExecution(_engine.closeSession),
            child: Text(_strings.closeBlock),
          ),
        ],
      ],
    );
  }

  Widget _executionTile(
    PlannedActivity activity,
    ActivityRun run,
    DateTime now,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final result = run.result;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: run.isPending
              ? colors.tertiaryContainer
              : colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(activity.name, style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            if (run.isRunning) ...[
              Text(_strings.timeRemaining),
              Text(
                _formatRemaining(run.remainingAt(now)),
                style: theme.textTheme.displaySmall?.copyWith(
                  color: colors.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ] else if (result != null)
              Text(
                result == ActivityResult.completed
                    ? _strings.completed
                    : _strings.notDone,
              )
            else ...[
              Text(_strings.expired),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed: () =>
                        _resolve(activity.id, ActivityResult.completed),
                    child: Text(_strings.completed),
                  ),
                  OutlinedButton(
                    onPressed: () =>
                        _resolve(activity.id, ActivityResult.notDone),
                    child: Text(_strings.notDone),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _resolve(String id, ActivityResult result) =>
      _updateExecution(() => _engine.resolveActivity(id, result));

  String _formatRemaining(Duration remaining) {
    final seconds = (remaining.inMilliseconds + 999) ~/ 1000;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final digits = NumberFormat('00', locale);
    final minutesPart = digits.format(seconds ~/ 60 % 60);
    final secondsPart = digits.format(seconds % 60);
    if (seconds < 3600) return '$minutesPart:$secondsPart';
    return '${digits.format(seconds ~/ 3600)}:$minutesPart:$secondsPart';
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}
