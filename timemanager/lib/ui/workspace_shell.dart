import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../execution/execution_engine.dart';
import '../l10n/app_localizations.dart';
import '../workspace/local_store.dart';
import '../workspace/workspace.dart';
<<<<<<< HEAD
import 'about_page.dart';
import 'design.dart';
import 'editors.dart';
import 'execution_page.dart';
import 'workspace_theme.dart';
=======
import 'design.dart';
import 'editors.dart';
import 'execution_page.dart';
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e

String destinationLabel(
  AppLocalizations strings,
  WorkspaceDestination destination,
) => switch (destination) {
  WorkspaceDestination.home => strings.homeNav,
  WorkspaceDestination.execution => strings.runNav,
  WorkspaceDestination.history => strings.historyNav,
  WorkspaceDestination.settings => strings.settingsNav,
};

const _destinationIcons = [
<<<<<<< HEAD
  Icons.home_outlined,
=======
  Icons.space_dashboard_outlined,
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
  Icons.timer_outlined,
  Icons.history_rounded,
  Icons.tune_rounded,
];

class WorkspaceShell extends StatefulWidget {
<<<<<<< HEAD
  const WorkspaceShell({
    super.key,
    required this.workspace,
    this.notificationOpenCount = 0,
  });
  final Workspace workspace;
  final int notificationOpenCount;
=======
  const WorkspaceShell({super.key, required this.workspace});
  final Workspace workspace;
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e

  @override
  State<WorkspaceShell> createState() => _WorkspaceShellState();
}

class _WorkspaceShellState extends State<WorkspaceShell> {
<<<<<<< HEAD
  late WorkspaceDestination _destination = widget.notificationOpenCount == 0
      ? widget.workspace.snapshot.preferences.openTo
      : WorkspaceDestination.execution;
  final _activityQueueKey = GlobalKey();
=======
  late WorkspaceDestination _destination =
      widget.workspace.snapshot.preferences.openTo;
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
  late final Timer _ticker;
  late final AppLifecycleListener _lifecycle;
  bool _focus = false;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
<<<<<<< HEAD
    if (widget.notificationOpenCount > 0) _revealActivityQueue();
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
    _ticker = Timer.periodic(
      const Duration(milliseconds: 300),
      (_) => _pulse(),
    );
    _lifecycle = AppLifecycleListener(
<<<<<<< HEAD
      onResume: _resume,
=======
      onResume: _pulse,
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
      onExitRequested: () async {
        await widget.workspace.settled;
        return AppExitResponse.exit;
      },
    );
  }

  @override
<<<<<<< HEAD
  void didUpdateWidget(WorkspaceShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.notificationOpenCount != oldWidget.notificationOpenCount) {
      _destination = WorkspaceDestination.execution;
      _focus = false;
      _revealActivityQueue();
    }
  }

  void _revealActivityQueue() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final queue = _activityQueueKey.currentContext;
      if (queue != null && mounted) {
        unawaited(Scrollable.ensureVisible(queue));
      }
    });
  }

  @override
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
  void dispose() {
    _lifecycle.dispose();
    _ticker.cancel();
    super.dispose();
  }

  Future<void> _pulse() async {
    final workspace = widget.workspace;
    if (_refreshing || workspace.failed || workspace.snapshot.active == null) {
      return;
    }
    _refreshing = true;
    await workspace.reconcile();
    _refreshing = false;
    if (mounted && _destination == WorkspaceDestination.execution) {
      setState(() {});
    }
  }

<<<<<<< HEAD
  Future<void> _resume() async {
    await _pulse();
    if (mounted) await widget.workspace.refreshNotifications();
  }

=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
  void _go(WorkspaceDestination destination) {
    setState(() {
      _destination = destination;
      _focus = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final workspace = widget.workspace;
    return LayoutBuilder(
      builder: (context, viewport) {
        final desktop = viewport.maxWidth >= 880;
        final focus = _focus && workspace.snapshot.active != null;
        return Scaffold(
          appBar: desktop || focus
              ? null
              : AppBar(
<<<<<<< HEAD
                  flexibleSpace: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: WorkspaceStyle.header(context.colors),
                    ),
                  ),
                  leading: Icon(
                    _destinationIcons[_destination.index],
=======
                  leading: Icon(
                    Icons.timelapse_rounded,
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
                    color: context.colors.primary,
                  ),
                  title: Text(destinationLabel(strings, _destination)),
                ),
          bottomNavigationBar: desktop || focus
              ? null
              : NavigationBar(
<<<<<<< HEAD
                  labelBehavior:
                      viewport.maxWidth < 360 ||
                          MediaQuery.textScalerOf(context).scale(14) > 19
                      ? NavigationDestinationLabelBehavior.onlyShowSelected
                      : NavigationDestinationLabelBehavior.alwaysShow,
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
                  selectedIndex: _destination.index,
                  onDestinationSelected: (index) =>
                      _go(WorkspaceDestination.values[index]),
                  destinations: [
                    for (final destination in WorkspaceDestination.values)
                      NavigationDestination(
                        icon: Icon(_destinationIcons[destination.index]),
                        label: destinationLabel(strings, destination),
                      ),
                  ],
                ),
<<<<<<< HEAD
          body: WorkspaceBackdrop(
            child: SafeArea(
              child: Row(
                children: [
                  if (desktop && !focus) _sidebar(),
                  Expanded(
                    child: Column(
                      children: [
                        if (workspace.failed)
                          MaterialBanner(
                            content: Text(strings.storageIssue),
                            actions: [
                              TextButton(
                                onPressed: () async {
                                  try {
                                    await workspace.load();
                                  } catch (_) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(strings.storageIssue),
                                      ),
                                    );
                                  }
                                },
                                child: Text(strings.tryAgain),
                              ),
                            ],
                          ),
                        if (workspace.notificationIssue)
                          MaterialBanner(
                            content: Text(strings.activityAlertUnavailable),
                            actions: [
                              TextButton(
                                onPressed: () async {
                                  await workspace.notifications
                                      ?.requestPermission();
                                  await workspace.refreshNotifications();
                                },
                                child: Text(strings.tryAgain),
                              ),
                            ],
                          ),
                        Expanded(
                          child: SingleChildScrollView(
                            key: ValueKey(_destination),
                            padding: EdgeInsets.all(desktop ? 30 : 16),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 1160,
                                ),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: _body(),
                                ),
=======
          body: SafeArea(
            child: Row(
              children: [
                if (desktop && !focus) _sidebar(),
                Expanded(
                  child: Column(
                    children: [
                      if (workspace.failed)
                        MaterialBanner(
                          content: Text(strings.storageIssue),
                          actions: [
                            TextButton(
                              onPressed: () async {
                                try {
                                  await workspace.load();
                                } catch (_) {
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(strings.storageIssue),
                                    ),
                                  );
                                }
                              },
                              child: Text(strings.tryAgain),
                            ),
                          ],
                        ),
                      Expanded(
                        child: SingleChildScrollView(
                          key: ValueKey(_destination),
                          padding: EdgeInsets.all(desktop ? 30 : 16),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1160),
                              child: SizedBox(
                                width: double.infinity,
                                child: _body(),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
                              ),
                            ),
                          ),
                        ),
<<<<<<< HEAD
                      ],
                    ),
                  ),
                ],
              ),
=======
                      ),
                    ],
                  ),
                ),
              ],
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
            ),
          ),
        );
      },
    );
  }

  Widget _sidebar() {
    final strings = context.strings;
    final theme = Theme.of(context);
    final colors = context.colors;
    return SizedBox(
      width: 220,
      child: DecoratedBox(
        decoration: BoxDecoration(
<<<<<<< HEAD
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colors.surfaceContainerLowest,
              colors.surfaceContainerHigh,
            ],
          ),
=======
          color: colors.surfaceContainerLow,
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
          border: BorderDirectional(
            end: BorderSide(color: colors.outlineVariant),
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 25),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Icon(
                          Icons.timelapse_rounded,
                          size: 21,
                          color: colors.onPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        strings.appName,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              for (final destination in WorkspaceDestination.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Material(
                    type: MaterialType.transparency,
                    child: ListTile(
                      selected: _destination == destination,
<<<<<<< HEAD
                      selectedTileColor: colors.primaryContainer,
                      selectedColor: colors.onPrimaryContainer,
=======
                      selectedTileColor: colors.secondaryContainer,
                      selectedColor: colors.onSecondaryContainer,
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      leading: Icon(_destinationIcons[destination.index]),
                      title: Text(destinationLabel(strings, destination)),
                      onTap: () => _go(destination),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body() => switch (_destination) {
    WorkspaceDestination.home => _home(),
    WorkspaceDestination.execution => ExecutionPage(
      workspace: widget.workspace,
<<<<<<< HEAD
      activityQueueKey: _activityQueueKey,
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
      focus: _focus,
      onFocus: (focus) => setState(() => _focus = focus),
      onHome: () => _go(WorkspaceDestination.home),
    ),
    WorkspaceDestination.history => _history(),
    WorkspaceDestination.settings => _settings(),
  };

  Future<void> _saveBlock([BlockPlan? plan]) async {
<<<<<<< HEAD
    final draft = await editBlock(
      context,
      plan: plan,
      notifications: widget.workspace.notifications,
    );
=======
    final draft = await editBlock(context, plan: plan);
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
    if (draft != null && mounted) await widget.workspace.savePlan(draft);
  }

  Future<void> _quickStart() async {
<<<<<<< HEAD
    final activity = await editActivity(
      context,
      quick: true,
      notifications: widget.workspace.notifications,
    );
=======
    final activity = await editActivity(context, quick: true);
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
    if (activity != null && mounted) {
      await _start(
        BlockPlan(
          id: newLocalId(),
          name: activity.name,
          activities: [activity],
        ),
      );
    }
  }

  Future<void> _start(BlockPlan plan) async {
    final workspace = widget.workspace;
    final strings = context.strings;
    if (await workspace.execute((engine) => engine.startSession(plan))) {
      if (mounted) _go(WorkspaceDestination.execution);
      return;
    }
    if (!mounted || workspace.failed) return;
    if (workspace.snapshot.active == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.actionUnavailable)));
      return;
    }
    final review = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.activeConflict),
        content: Text(strings.activeConflictHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.viewExecution),
          ),
        ],
      ),
    );
    if (mounted && review == true) _go(WorkspaceDestination.execution);
  }

  Widget _home() {
    final strings = context.strings;
    final colors = context.colors;
    final type = Theme.of(context).textTheme;
    final workspace = widget.workspace;
    final date = DateFormat.yMMMMEEEEd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(workspace.clock().toLocal());
    final plans = workspace.snapshot.plans.values;
    final active = workspace.snapshot.active;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
<<<<<<< HEAD
        SurfaceCard(
          gradient: WorkspaceStyle.header(colors),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, size) {
                  final intro = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WorkspaceStatus(
                        label: date,
                        icon: Icons.calendar_today_outlined,
                      ),
                      const SizedBox(height: 12),
                      Semantics(
                        header: true,
                        child: Text(
                          strings.homeTitle,
                          style: type.headlineMedium,
                        ),
                      ),
                      const SizedBox(height: 9),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: AlignmentDirectional.centerStart,
                            end: AlignmentDirectional.centerEnd,
                            colors: [
                              colors.primary,
                              colors.primary.withValues(alpha: 0),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: const SizedBox(width: 58, height: 4),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        strings.homeSubtitle,
                        style: type.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  );
                  final art = WorkspaceArtwork.planner.image(
                    (size.maxWidth * .32).clamp(76.0, 190.0),
                  );
                  if (size.maxWidth < 300 ||
                      MediaQuery.textScalerOf(context).scale(16) > 22) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: art,
                        ),
                        intro,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: intro),
                      const SizedBox(width: 12),
                      art,
                    ],
                  );
                },
              ),
              const SizedBox(height: WorkspaceStyle.gap),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  PrimaryWorkspaceAction(
                    onPressed: _saveBlock,
                    icon: Icons.add_rounded,
                    label: strings.newBlock,
                  ),
                  OutlinedButton.icon(
                    onPressed: _quickStart,
                    icon: const Icon(Icons.timer_outlined),
                    label: Text(strings.quickTimer),
                  ),
                ],
              ),
            ],
=======
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: type.labelLarge?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  strings.homeTitle,
                  style: type.headlineMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  strings.homeSubtitle,
                  style: type.bodyMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: _saveBlock,
                      icon: const Icon(Icons.add_rounded),
                      label: Text(strings.newBlock),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.onPrimaryContainer,
                      ),
                      onPressed: _quickStart,
                      icon: const Icon(Icons.timer_outlined),
                      label: Text(strings.quickTimer),
                    ),
                  ],
                ),
              ],
            ),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
          ),
        ),
        if (active != null) ...[
          const SizedBox(height: 18),
          SurfaceCard(
<<<<<<< HEAD
            gradient: WorkspaceStyle.header(colors),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SectionHeading(
                        title: active.livePlan.name,
                        icon: Icons.play_circle_outline_rounded,
                      ),
                    ),
                    DeleteItemButton(
                      name: active.livePlan.name,
                      warning: strings.deleteActiveBlockWarning,
                      onConfirmed: () => workspace.execute(
                        (engine) => engine.deleteSession(active.id),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                WorkspaceStatus(
                  label: active.hasPendingDecision
                      ? strings.waitingStatus
                      : strings.runNav,
                  icon: active.hasPendingDecision
                      ? Icons.notifications_active_outlined
                      : Icons.play_arrow_rounded,
                  color: active.hasPendingDecision
                      ? WorkspaceStyle.waiting(colors)
                      : WorkspaceStyle.success(colors),
                ),
                const SizedBox(height: 10),
                FilledButton.tonalIcon(
                  onPressed: () => _go(WorkspaceDestination.execution),
                  icon: const Icon(Icons.play_arrow_rounded),
=======
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeading(
                  title: active.livePlan.name,
                  subtitle: active.hasPendingDecision
                      ? strings.waitingStatus
                      : strings.runNav,
                ),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: () => _go(WorkspaceDestination.execution),
                  icon: const Icon(Icons.arrow_forward_rounded),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
                  label: Text(strings.viewExecution),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 26),
<<<<<<< HEAD
        SectionHeading(
          title: strings.savedBlocks,
          icon: Icons.calendar_month_outlined,
        ),
=======
        SectionHeading(title: strings.savedBlocks),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
        const SizedBox(height: 12),
        if (plans.isEmpty)
          EmptyWorkspace(
            icon: Icons.view_agenda_outlined,
            title: strings.noSavedBlocks,
            description: strings.noBlocks,
<<<<<<< HEAD
            artwork: WorkspaceArtwork.planner,
          ),
        if (plans.isNotEmpty)
          LayoutBuilder(
            builder: (context, size) {
              final columnWidth = size.maxWidth >= 830
                  ? (size.maxWidth - WorkspaceStyle.gap) / 2
                  : size.maxWidth;
              return Wrap(
                spacing: WorkspaceStyle.gap,
                runSpacing: 12,
                children: [
                  for (final plan in plans)
                    SizedBox(
                      key: ValueKey(plan.id),
                      width: columnWidth,
                      child: _planRow(plan),
                    ),
                ],
              );
            },
=======
          ),
        for (final plan in plans)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _planRow(plan),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
          ),
      ],
    );
  }

  Widget _planRow(BlockPlan plan) {
    final strings = context.strings;
<<<<<<< HEAD
    final workspace = widget.workspace;
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
<<<<<<< HEAD
          Row(
            children: [
              Expanded(
                child: SectionHeading(
                  title: plan.name,
                  icon: Icons.view_agenda_outlined,
                  subtitle: plan.activities.isEmpty
                      ? strings.activityCount(0)
                      : null,
                ),
              ),
              DeleteItemButton(
                name: plan.name,
                warning: strings.deletePlanWarning,
                onConfirmed: () => workspace.deleteFromPlan(plan.id),
              ),
            ],
=======
          SectionHeading(
            title: plan.name,
            subtitle: strings.activityCount(plan.activities.length),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: () => _start(plan),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(strings.startBlock),
              ),
              TextButton.icon(
                onPressed: () => _saveBlock(plan),
                icon: const Icon(Icons.edit_outlined),
                label: Text(strings.edit),
              ),
            ],
          ),
<<<<<<< HEAD
          if (plan.activities.isNotEmpty)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(strings.activityCount(plan.activities.length)),
              children: [
                for (final activity in plan.activities)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(activity.name),
                    trailing: DeleteItemButton(
                      name: activity.name,
                      warning: strings.deletePlannedActivityWarning,
                      onConfirmed: () => workspace.deleteFromPlan(
                        plan.id,
                        activityId: activity.id,
                      ),
                    ),
                  ),
              ],
            ),
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
        ],
      ),
    );
  }

  Widget _history() {
    final strings = context.strings;
<<<<<<< HEAD
    final workspace = widget.workspace;
    final history = workspace.snapshot.history.reversed;
=======
    final history = widget.workspace.snapshot.history.reversed;
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
    final dateFormat = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_jm();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
<<<<<<< HEAD
        SectionHeading(
          title: strings.historyTitle,
          icon: Icons.history_rounded,
        ),
=======
        SectionHeading(title: strings.historyTitle),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
        const SizedBox(height: 16),
        if (history.isEmpty)
          EmptyWorkspace(
            icon: Icons.history_rounded,
            title: strings.historyEmpty,
<<<<<<< HEAD
            artwork: WorkspaceArtwork.decision,
          ),
        for (final session in history)
          Padding(
            key: ValueKey(session.id),
=======
          ),
        for (final session in history)
          Padding(
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
            padding: const EdgeInsets.only(bottom: 12),
            child: SurfaceCard(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              child: ExpansionTile(
<<<<<<< HEAD
                leading: const IconBadge(icon: Icons.history_rounded),
                title: Row(
                  children: [
                    Expanded(child: Text(session.originalPlan.name)),
                    DeleteItemButton(
                      name: session.originalPlan.name,
                      warning: strings.deleteHistoryBlockWarning,
                      onConfirmed: () => workspace.execute(
                        (engine) => engine.deleteSession(session.id),
                      ),
                    ),
                  ],
                ),
=======
                title: Text(session.originalPlan.name),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
                subtitle: Text(
                  strings.historyTime(
                    dateFormat.format(session.startedAt.toLocal()),
                  ),
                ),
                children: [
                  for (final activity in session.livePlan.activities)
                    if (session.runs[activity.id] case ActivityRun(
                      result: final result?,
                      notes: final note,
                    ))
                      ListTile(
                        title: Text(activity.name),
                        subtitle: Text(
                          note == null
                              ? resultLabel(strings, result)
                              : '${resultLabel(strings, result)}\n$note',
                        ),
<<<<<<< HEAD
                        trailing: DeleteItemButton(
                          name: activity.name,
                          warning: strings.deleteActivityWarning,
                          onConfirmed: () => workspace.execute(
                            (engine) =>
                                engine.deleteActivity(session.id, activity.id),
                          ),
                        ),
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
                      ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: OutlinedButton.icon(
                        onPressed: () => _start(session.originalPlan),
                        icon: const Icon(Icons.replay_rounded),
                        label: Text(strings.replay),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _settings() {
    final strings = context.strings;
    final workspace = widget.workspace;
    final prefs = workspace.snapshot.preferences;
    final appearanceLabels = [strings.system, strings.light, strings.dark];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
<<<<<<< HEAD
        SectionHeading(title: strings.settingsNav, icon: Icons.tune_rounded),
=======
        SectionHeading(title: strings.settingsNav),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
        const SizedBox(height: 16),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeading(
                title: strings.theme,
                subtitle: strings.appearanceHint,
<<<<<<< HEAD
                icon: Icons.palette_outlined,
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<Appearance>(
                key: ValueKey(prefs.appearance),
                isExpanded: true,
                initialValue: prefs.appearance,
                items: Appearance.values
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(appearanceLabels[value.index]),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    workspace.savePreferences(
                      WorkspacePreferences(
                        language: prefs.language,
                        appearance: value,
                        openTo: prefs.openTo,
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 24),
              SectionHeading(
                title: strings.language,
                subtitle: strings.languageHint,
<<<<<<< HEAD
                icon: Icons.language_rounded,
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                key: ValueKey(prefs.language),
                initialValue: prefs.language,
                isExpanded: true,
                items: [
                  DropdownMenuItem(value: '', child: Text(strings.system)),
                  DropdownMenuItem(value: 'en', child: Text(strings.english)),
                  DropdownMenuItem(value: 'he', child: Text(strings.hebrew)),
                ],
                onChanged: (value) {
                  if (value != null) {
                    workspace.savePreferences(
                      WorkspacePreferences(
                        language: value,
                        appearance: prefs.appearance,
                        openTo: prefs.openTo,
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 24),
              SectionHeading(
                title: strings.startupView,
                subtitle: strings.startupHint,
<<<<<<< HEAD
                icon: Icons.open_in_new_rounded,
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<WorkspaceDestination>(
                key: ValueKey(prefs.openTo),
                initialValue: prefs.openTo,
                isExpanded: true,
                items: [
                  for (final destination in WorkspaceDestination.values)
                    DropdownMenuItem(
                      value: destination,
                      child: Text(destinationLabel(strings, destination)),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    workspace.savePreferences(
                      WorkspacePreferences(
                        language: prefs.language,
                        appearance: prefs.appearance,
                        openTo: value,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
<<<<<<< HEAD
        const SizedBox(height: WorkspaceStyle.gap),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeading(title: strings.aboutSection),
              const SizedBox(height: WorkspaceStyle.small),
              ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: Text(strings.aboutTitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(builder: (_) => const AboutPage()),
                ),
              ),
            ],
          ),
        ),
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
      ],
    );
  }
}
