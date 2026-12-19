import 'package:material_ui/material_ui.dart';

import '../execution/execution_engine.dart';
import '../workspace/workspace.dart';
import 'design.dart';
import 'editors.dart';
<<<<<<< HEAD
import 'workspace_theme.dart';
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e

class ExecutionPage extends StatefulWidget {
  const ExecutionPage({
    super.key,
    required this.workspace,
<<<<<<< HEAD
    required this.activityQueueKey,
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
    required this.focus,
    required this.onFocus,
    required this.onHome,
  });

  final Workspace workspace;
<<<<<<< HEAD
  final Key activityQueueKey;
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
  final bool focus;
  final ValueChanged<bool> onFocus;
  final VoidCallback onHome;

  @override
  State<ExecutionPage> createState() => _ExecutionPageState();
}

class _ExecutionPageState extends State<ExecutionPage> {
  String? _selected;

  Future<void> _run(bool Function(ExecutionEngine) command) async {
<<<<<<< HEAD
    if (!mounted) return;
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
    final success = await widget.workspace.execute(command);
    if (!success && mounted && !widget.workspace.failed) {
      _message(context.strings.actionUnavailable);
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

<<<<<<< HEAD
  Widget _deleteActivity(ExecutionSession session, PlannedActivity activity) =>
      DeleteItemButton(
        name: activity.name,
        warning: context.strings.deleteActivityWarning,
        onConfirmed: () =>
            _run((engine) => engine.deleteActivity(session.id, activity.id)),
      );

=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
  Future<void> _pauseBlock() async {
    final mode = await pickPause(context, block: true);
    if (mode != null && mounted) {
      await _run((engine) => engine.pauseSession(mode));
    }
  }

  Future<void> _pauseActivity(String id) async {
    final mode = await pickPause(context);
    if (mode != null && mounted) {
      await _run((engine) => engine.pauseActivity(id, mode));
    }
  }

  Future<void> _extend([String? id]) async {
    final extra = await pickExtension(context, block: id == null);
    if (extra != null && mounted) {
      await _run(
        (engine) => id == null
            ? engine.extendSession(extra)
            : engine.extendActivity(id, extra),
      );
    }
  }

  Future<void> _finish(
    PlannedActivity activity,
    ActivityResult initial, {
    bool expired = false,
  }) async {
    final decision = await pickOutcome(
      context,
      activity: activity,
      initial: initial,
      advance: expired,
    );
    if (decision == null || !mounted) return;
    await _run(
      (engine) => engine.finishActivity(
        activity.id,
        decision.result,
        notes: decision.note,
        advance: decision.advance,
      ),
    );
  }

  Future<void> _editUpcoming(ExecutionSession session) async {
    final updated = await editUpcoming(
      context,
      session.futureActivities.toList(),
<<<<<<< HEAD
      notifications: widget.workspace.notifications,
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
    );
    if (updated != null && mounted) {
      await _run((engine) => engine.updateFutureActivities(updated));
    }
  }

  Future<void> _close(ExecutionSession session) async {
    final strings = context.strings;
    if (session.hasUnfinishedRun || session.hasPendingActivity) {
      _message(strings.resolveBeforeClose);
      return;
    }
    final outcome = session.nextActivity == null
        ? null
        : await showDialog<ActivityResult>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(strings.remainTitle),
              content: Text(strings.deferHint),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(strings.cancel),
                ),
                OutlinedButton(
                  onPressed: () =>
                      Navigator.pop(context, ActivityResult.deferred),
                  child: Text(strings.deferRemaining),
                ),
                FilledButton(
                  onPressed: () =>
                      Navigator.pop(context, ActivityResult.notDone),
                  child: Text(strings.markRemaining),
                ),
              ],
            ),
          );
    if (!mounted || (session.nextActivity != null && outcome == null)) return;
    final closed = await widget.workspace.execute(
      (engine) => engine.closeSession(unfinishedResult: outcome),
    );
    if (!mounted) return;
    if (closed) {
      _message(strings.cleared);
      widget.onHome();
    } else if (!widget.workspace.failed) {
      _message(strings.actionUnavailable);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.workspace.snapshot.active;
    final strings = context.strings;
    if (session == null) {
      return EmptyWorkspace(
        icon: Icons.play_circle_outline,
        title: strings.noExecution,
        description: strings.noExecutionHint,
<<<<<<< HEAD
        artwork: WorkspaceArtwork.execution,
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
        action: FilledButton(
          onPressed: widget.onHome,
          child: Text(strings.viewHome),
        ),
      );
    }

    final now = widget.workspace.clock();
    final active = session.livePlan.activities
        .where((activity) => session.runs[activity.id]?.isUnfinished ?? false)
        .toList();
    final selected =
        active.where((activity) => activity.id == _selected).firstOrNull ??
        active.firstOrNull;
    final pending = session.livePlan.activities
        .where((activity) => session.runs[activity.id]?.isPending ?? false)
        .toList();
<<<<<<< HEAD
    final next = session.nextActivity;
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
    final visual = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (selected != null)
          _timer(session, selected, session.runs[selected.id]!, now)
        else if (!session.hasPendingDecision)
          EmptyWorkspace(
            icon: Icons.timelapse_outlined,
<<<<<<< HEAD
            title: next?.name ?? strings.noNextActivity,
            description: next == null
                ? strings.noRunningDone
                : strings.noRunning,
            action: next == null || (!session.canStartActivity && !widget.focus)
                ? null
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (session.canStartActivity)
                        FilledButton.icon(
                          onPressed: () =>
                              _run((engine) => engine.startActivity(next.id)),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: Text(strings.startNow),
                        ),
                      if (widget.focus) _deleteActivity(session, next),
                    ],
=======
            title: session.nextActivity?.name ?? strings.noNextActivity,
            description: session.nextActivity == null
                ? strings.noRunningDone
                : strings.noRunning,
            action: session.nextActivity == null || !session.canStartActivity
                ? null
                : FilledButton.icon(
                    onPressed: () => _run(
                      (engine) =>
                          engine.startActivity(session.nextActivity!.id),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(strings.startNow),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
                  ),
          ),
        if (active.length > 1) ...[
          const SizedBox(height: 12),
          for (final activity in active)
            if (activity != selected)
<<<<<<< HEAD
              _secondaryTimer(
                session,
                activity,
                session.runs[activity.id]!,
                now,
              ),
=======
              _secondaryTimer(activity, session.runs[activity.id]!, now),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
        ],
        if (pending.isNotEmpty || session.budgetExpiredAt != null) ...[
          const SizedBox(height: 16),
          _decisions(session, pending),
        ],
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _overview(session, now),
        const SizedBox(height: 16),
        if (widget.focus)
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: visual,
            ),
          )
        else
          LayoutBuilder(
            builder: (context, size) {
              if (size.maxWidth >= 820) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: visual),
                    const SizedBox(width: 16),
                    Expanded(flex: 2, child: _queue(session)),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [visual, const SizedBox(height: 16), _queue(session)],
              );
            },
          ),
      ],
    );
  }

  Widget _overview(ExecutionSession session, DateTime now) {
    final strings = context.strings;
    final resolved = session.runs.values
        .where((run) => run.result != null)
        .length;
    final total = session.livePlan.activities.length;
    final budget = session.budget;
    final elapsed = session.elapsedAt(now);
    final difference = budget == null ? elapsed : budget - elapsed;
    final time = difference.isNegative ? Duration.zero : difference;
    return SurfaceCard(
<<<<<<< HEAD
      gradient: WorkspaceStyle.header(context.colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: SectionHeading(
                  title: session.livePlan.name,
                  subtitle: session.isPaused ? strings.paused : null,
                  icon: Icons.play_circle_outline_rounded,
                ),
              ),
              WorkspaceArtwork.execution.image(58),
              DeleteItemButton(
                name: session.livePlan.name,
                warning: strings.deleteActiveBlockWarning,
                onConfirmed: () =>
                    _run((engine) => engine.deleteSession(session.id)),
              ),
            ],
=======
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            title: session.livePlan.name,
            subtitle: session.isPaused ? strings.paused : null,
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
<<<<<<< HEAD
              WorkspaceStatus(
                icon: Icons.layers_outlined,
                label: strings.blockProgress(resolved, total),
              ),
              WorkspaceStatus(
                icon: Icons.timer_outlined,
=======
              _Status(label: strings.blockProgress(resolved, total)),
              _Status(
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
                label:
                    '${budget == null ? strings.blockElapsed : strings.blockRemaining}  ${timerText(context, time, roundUp: budget != null)}',
              ),
            ],
          ),
          if (total > 0) ...[
            const SizedBox(height: 12),
<<<<<<< HEAD
            Semantics(
              label: strings.blockProgress(resolved, total),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: ColoredBox(
                  color: context.colors.surfaceContainerHighest,
                  child: SizedBox(
                    width: double.infinity,
                    height: 9,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: LayoutBuilder(
                        builder: (context, size) => AnimatedContainer(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : WorkspaceStyle.motion,
                          width: size.maxWidth * resolved / total,
                          height: 9,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            gradient: LinearGradient(
                              colors: [
                                WorkspaceStyle.success(context.colors),
                                context.colors.primary,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
=======
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(
                value: resolved / total,
                semanticsLabel: strings.blockProgress(resolved, total),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                icon: Icon(
                  session.isPaused
                      ? Icons.play_arrow_rounded
                      : Icons.pause_rounded,
                ),
                onPressed: session.isPaused
                    ? () => _run((engine) => engine.resumeSession())
                    : _pauseBlock,
                label: Text(
                  session.isPaused ? strings.resumeBlock : strings.pauseBlock,
                ),
              ),
              OutlinedButton.icon(
                icon: Icon(
                  widget.focus ? Icons.fullscreen_exit : Icons.fullscreen,
                ),
                onPressed: () => widget.onFocus(!widget.focus),
                label: Text(widget.focus ? strings.exitFocus : strings.focus),
              ),
              TextButton(
                onPressed: () => _close(session),
                child: Text(strings.closeBlock),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _timer(
    ExecutionSession session,
    PlannedActivity activity,
    ActivityRun run,
    DateTime now,
  ) {
    final strings = context.strings;
    final colors = context.colors;
    final budget = run.budget;
    final elapsed = run.elapsedAt(now);
    final time = budget == null ? elapsed : run.remainingAt(now);
    final progress = budget == null
        ? 1.0
        : (time.inMicroseconds / budget.inMicroseconds).clamp(0.0, 1.0);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
<<<<<<< HEAD
            child: WorkspaceStatus(
              label: run.isPaused ? strings.paused : strings.runningStatus,
              icon: run.isPaused ? Icons.pause_rounded : Icons.timer_outlined,
              color: run.isPaused ? null : WorkspaceStyle.success(colors),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const SizedBox(width: 48),
              Expanded(
                child: Text(
                  activity.name,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              _deleteActivity(session, activity),
            ],
=======
            child: _Status(
              label: run.isPaused ? strings.paused : strings.runningStatus,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            activity.name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
          ),
          const SizedBox(height: 18),
          Center(
            child: LayoutBuilder(
              builder: (context, size) {
                final diameter = size.maxWidth.clamp(0.0, 244.0);
                return SizedBox.square(
                  dimension: diameter,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
<<<<<<< HEAD
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: WorkspaceStyle.header(colors),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
                      ExcludeSemantics(
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 6,
                          backgroundColor: colors.surfaceContainerHighest,
                          color: run.isPaused ? colors.outline : colors.primary,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(25),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                timerText(
                                  context,
                                  time,
                                  roundUp: budget != null,
                                ),
                                style: Theme.of(context).textTheme.displayMedium
                                    ?.copyWith(
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                      color: colors.primary,
<<<<<<< HEAD
                                      fontWeight: FontWeight.w700,
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
                                    ),
                              ),
                            ),
                            const SizedBox(height: 5),
<<<<<<< HEAD
                            Flexible(
                              child: Text(
                                budget == null
                                    ? strings.elapsed
                                    : strings.timeRemaining,
                                textAlign: TextAlign.center,
                              ),
=======
                            Text(
                              budget == null
                                  ? strings.elapsed
                                  : strings.timeRemaining,
                              textAlign: TextAlign.center,
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: session.isPaused
                    ? null
                    : run.isPaused
                    ? () => _run((engine) => engine.resumeActivity(activity.id))
                    : () => _pauseActivity(activity.id),
                icon: Icon(
                  run.isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                ),
                label: Text(run.isPaused ? strings.resume : strings.pause),
              ),
              if (budget != null)
                OutlinedButton(
                  onPressed: () => _extend(activity.id),
                  child: Text(strings.extend),
                ),
              TextButton(
                onPressed: () => _finish(activity, ActivityResult.completed),
                child: Text(strings.complete),
              ),
              TextButton(
                onPressed: () => _finish(activity, ActivityResult.notDone),
                child: Text(strings.stop),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _secondaryTimer(
<<<<<<< HEAD
    ExecutionSession session,
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
    PlannedActivity activity,
    ActivityRun run,
    DateTime now,
  ) {
    final strings = context.strings;
    final remaining = run.budget != null;
    final time = remaining ? run.remainingAt(now) : run.elapsedAt(now);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SurfaceCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          title: Text(activity.name),
          subtitle: Text(run.isPaused ? strings.paused : strings.runningStatus),
<<<<<<< HEAD
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(timerText(context, time, roundUp: remaining)),
              _deleteActivity(session, activity),
            ],
          ),
=======
          trailing: Text(timerText(context, time, roundUp: remaining)),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
          leading: const Icon(Icons.timer_outlined),
          onTap: () => setState(() => _selected = activity.id),
        ),
      ),
    );
  }

  Widget _decisions(ExecutionSession session, List<PlannedActivity> pending) {
    final strings = context.strings;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
<<<<<<< HEAD
          Row(
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: SectionHeading(
                    title: strings.decisions,
                    icon: Icons.notifications_outlined,
                  ),
                ),
              ),
              WorkspaceArtwork.decision.image(56),
            ],
=======
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              strings.decisions,
              style: Theme.of(context).textTheme.titleLarge,
            ),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
          ),
          const SizedBox(height: 8),
          if (session.budgetExpiredAt != null) ...[
            Text(
              strings.blockExpired,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(strings.blockExpiredHint),
            const SizedBox(height: 6),
            OutlinedButton(
              onPressed: _extend,
              child: Text(strings.extendBlock),
            ),
          ],
          for (final activity in pending) ...[
<<<<<<< HEAD
            Divider(
              color: WorkspaceStyle.waiting(context.colors)
                  .withValues(alpha: .30),
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(strings.expired),
                    ],
                  ),
                ),
                _deleteActivity(session, activity),
              ],
            ),
=======
            const Divider(),
            Text(activity.name, style: Theme.of(context).textTheme.titleMedium),
            Text(strings.expired),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
<<<<<<< HEAD
                PrimaryWorkspaceAction(
=======
                FilledButton(
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
                  onPressed: () => _finish(
                    activity,
                    ActivityResult.completed,
                    expired: true,
                  ),
<<<<<<< HEAD
                  icon: Icons.check_circle_outline_rounded,
                  label: strings.outcome,
=======
                  child: Text(strings.outcome),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
                ),
                OutlinedButton(
                  onPressed: () => _extend(activity.id),
                  child: Text(strings.extend),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Text(
            strings.pendingHint,
            style: TextStyle(color: context.colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _queue(ExecutionSession session) {
    final strings = context.strings;
    final next = session.nextActivity;
    return SurfaceCard(
<<<<<<< HEAD
      key: widget.activityQueueKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            title: strings.activityQueue,
            icon: Icons.format_list_bulleted_rounded,
          ),
=======
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(title: strings.activityQueue),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
          const SizedBox(height: 8),
          if (next != null)
            Text(
              '${strings.nextActivity} · ${next.name}',
              style: TextStyle(color: context.colors.primary),
            ),
          if (session.livePlan.activities.isEmpty)
            Text(strings.activityCount(0)),
          for (final activity in session.livePlan.activities)
            _queueRow(session, activity),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _editUpcoming(session),
            icon: const Icon(Icons.edit_outlined),
            label: Text(strings.editQueue),
          ),
        ],
      ),
    );
  }

  Widget _queueRow(ExecutionSession session, PlannedActivity activity) {
    final strings = context.strings;
    final run = session.runs[activity.id];
    final label = switch (run) {
      null =>
        activity.startMode == StartMode.automatic
            ? strings.autoStart
            : strings.manualStart,
      ActivityRun(result: final result?) => resultLabel(strings, result),
      ActivityRun(isPending: true) => strings.waitingStatus,
      ActivityRun(isPaused: true) => strings.paused,
      _ => strings.runningStatus,
    };
<<<<<<< HEAD
    final statusColor = switch (run) {
      ActivityRun(isPending: true) => WorkspaceStyle.waiting(context.colors),
      ActivityRun(isRunning: true) => WorkspaceStyle.success(context.colors),
      _ => null,
    };
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Material(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(WorkspaceStyle.controlRadius),
        child: ListTile(
          contentPadding: const EdgeInsetsDirectional.fromSTEB(10, 4, 2, 4),
          title: Text(activity.name),
          subtitle: Align(
            alignment: AlignmentDirectional.centerStart,
            child: WorkspaceStatus(label: label, color: statusColor),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (run == null)
                TextButton(
                  onPressed: session.canStartActivity
                      ? () =>
                            _run((engine) => engine.startActivity(activity.id))
                      : null,
                  child: Text(strings.startActivity),
                )
              else if (run.isUnfinished)
                IconButton(
                  onPressed: () => setState(() => _selected = activity.id),
                  tooltip: strings.focusActivity,
                  icon: const Icon(Icons.center_focus_weak),
                ),
              _deleteActivity(session, activity),
            ],
          ),
        ),
      ),
    );
  }
}
=======
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(activity.name),
      subtitle: Text(label),
      trailing: run == null
          ? TextButton(
              onPressed: session.canStartActivity
                  ? () => _run((engine) => engine.startActivity(activity.id))
                  : null,
              child: Text(strings.startActivity),
            )
          : run.isUnfinished
          ? IconButton(
              onPressed: () => setState(() => _selected = activity.id),
              tooltip: strings.focusActivity,
              icon: const Icon(Icons.center_focus_weak),
            )
          : null,
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: context.colors.secondaryContainer,
      shape: const StadiumBorder(),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: context.colors.onSecondaryContainer),
      ),
    ),
  );
}
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
