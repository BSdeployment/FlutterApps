<<<<<<< HEAD
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:material_ui/material_ui.dart';

import '../execution/execution_engine.dart';
<<<<<<< HEAD
import '../notifications/activity_notifications.dart';
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
import 'design.dart';

var _serial = 0;
String newLocalId() => '${DateTime.now().microsecondsSinceEpoch}-${_serial++}';

String? _nameError(BuildContext context, String? value) =>
    value == null || value.trim().isEmpty ? context.strings.nameRequired : null;

String? _minutesError(
  BuildContext context,
  String? value, {
  bool optional = false,
}) {
  if (optional && (value ?? '').isEmpty) return null;
  final minutes = int.tryParse(value ?? '');
  return minutes == null || minutes < 1 || minutes > 1440
      ? context.strings.invalidMinutes
      : null;
}

Duration? _duration(TextEditingController controller) {
  final minutes = int.tryParse(controller.text);
  return minutes == null ? null : Duration(minutes: minutes);
}

Widget _minutesInput(
  BuildContext context,
  TextEditingController controller,
  String label, {
  bool optional = false,
}) => TextFormField(
  controller: controller,
  decoration: InputDecoration(labelText: label),
  keyboardType: TextInputType.number,
  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
  validator: (value) => _minutesError(context, value, optional: optional),
);

<<<<<<< HEAD
Future<BlockPlan?> editBlock(
  BuildContext context, {
  BlockPlan? plan,
  ActivityNotificationPort? notifications,
}) => showDialog<BlockPlan>(
  context: context,
  builder: (_) => _BlockEditor(plan: plan, notifications: notifications),
);

Future<List<PlannedActivity>?> editUpcoming(
  BuildContext context,
  List<PlannedActivity> activities, {
  ActivityNotificationPort? notifications,
}) => showDialog<List<PlannedActivity>>(
  context: context,
  builder: (_) =>
      _BlockEditor(upcoming: activities, notifications: notifications),
=======
Future<BlockPlan?> editBlock(BuildContext context, {BlockPlan? plan}) =>
    showDialog<BlockPlan>(
      context: context,
      builder: (_) => _BlockEditor(plan: plan),
    );

Future<List<PlannedActivity>?> editUpcoming(
  BuildContext context,
  List<PlannedActivity> activities,
) => showDialog<List<PlannedActivity>>(
  context: context,
  builder: (_) => _BlockEditor(upcoming: activities),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
);

Future<PlannedActivity?> editActivity(
  BuildContext context, {
  PlannedActivity? activity,
  bool quick = false,
<<<<<<< HEAD
  ActivityNotificationPort? notifications,
}) => showDialog<PlannedActivity>(
  context: context,
  builder: (_) => _ActivityEditor(
    activity: activity,
    quick: quick,
    notifications: notifications,
  ),
=======
}) => showDialog<PlannedActivity>(
  context: context,
  builder: (_) => _ActivityEditor(activity: activity, quick: quick),
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
);

enum _RowAction { edit, earlier, later, remove }

class _BlockEditor extends StatefulWidget {
<<<<<<< HEAD
  const _BlockEditor({this.plan, this.upcoming, this.notifications});

  final BlockPlan? plan;
  final List<PlannedActivity>? upcoming;
  final ActivityNotificationPort? notifications;
=======
  const _BlockEditor({this.plan, this.upcoming});

  final BlockPlan? plan;
  final List<PlannedActivity>? upcoming;
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e

  @override
  State<_BlockEditor> createState() => _BlockEditorState();
}

class _BlockEditorState extends State<_BlockEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.plan?.name);
  late final _budget = TextEditingController(
    text: widget.plan?.budget?.inMinutes.toString(),
  );
  late final _activities = [...?widget.upcoming, ...?widget.plan?.activities];

  @override
  void dispose() {
    _name.dispose();
    _budget.dispose();
    super.dispose();
  }

  Future<void> _add() async {
<<<<<<< HEAD
    final activity = await editActivity(
      context,
      notifications: widget.notifications,
    );
=======
    final activity = await editActivity(context);
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
    if (mounted && activity != null) setState(() => _activities.add(activity));
  }

  Future<void> _handle(int index, _RowAction action) async {
    switch (action) {
      case _RowAction.edit:
        final edited = await editActivity(
          context,
          activity: _activities[index],
<<<<<<< HEAD
          notifications: widget.notifications,
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
        );
        if (mounted && edited != null) {
          setState(() => _activities[index] = edited);
        }
      case _RowAction.earlier:
        setState(
          () => _activities.insert(index - 1, _activities.removeAt(index)),
        );
      case _RowAction.later:
        setState(
          () => _activities.insert(index + 1, _activities.removeAt(index)),
        );
      case _RowAction.remove:
        setState(() => _activities.removeAt(index));
    }
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    if (widget.upcoming != null) {
      Navigator.pop(context, List<PlannedActivity>.unmodifiable(_activities));
      return;
    }
    Navigator.pop(
      context,
      BlockPlan(
        id: widget.plan?.id ?? newLocalId(),
        name: _name.text.trim(),
        budget: _duration(_budget),
        activities: _activities,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final future = widget.upcoming != null;
    return AlertDialog(
<<<<<<< HEAD
      title: SectionHeading(
        icon: future
            ? Icons.format_list_bulleted_rounded
            : Icons.calendar_month_outlined,
        title: future
=======
      title: Text(
        future
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
            ? strings.editQueue
            : widget.plan == null
            ? strings.newBlock
            : strings.editBlock,
      ),
      scrollable: true,
      content: SizedBox(
        width: 530,
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!future) ...[
                TextFormField(
                  controller: _name,
                  autofocus: widget.plan == null,
                  decoration: InputDecoration(labelText: strings.blockName),
                  validator: (value) => _nameError(context, value),
                ),
                const SizedBox(height: 12),
                _minutesInput(
                  context,
                  _budget,
                  strings.budgetMinutes,
                  optional: true,
                ),
                const SizedBox(height: 20),
              ],
<<<<<<< HEAD
              SectionHeading(
                title: strings.activitySection,
                icon: Icons.checklist_rounded,
=======
              Text(
                strings.activitySection,
                style: Theme.of(context).textTheme.titleMedium,
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
              ),
              const SizedBox(height: 8),
              if (_activities.isEmpty) Text(strings.activityCount(0)),
              for (final (index, activity) in _activities.indexed)
                ListTile(
                  contentPadding: EdgeInsets.zero,
<<<<<<< HEAD
                  leading: IconBadge(
                    icon: activity.duration == null
=======
                  leading: Icon(
                    activity.duration == null
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
                        ? Icons.timelapse_outlined
                        : Icons.timer_outlined,
                  ),
                  title: Text(activity.name),
                  subtitle: Text(
                    activity.duration == null
                        ? strings.openTimer
                        : strings.durationInMinutes(
                            activity.duration!.inMinutes,
                          ),
                  ),
                  trailing: PopupMenuButton<_RowAction>(
                    tooltip: strings.activityOptions,
                    onSelected: (action) => _handle(index, action),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: _RowAction.edit,
                        child: Text(strings.edit),
                      ),
                      if (index > 0)
                        PopupMenuItem(
                          value: _RowAction.earlier,
                          child: Text(strings.moveUp),
                        ),
                      if (index + 1 < _activities.length)
                        PopupMenuItem(
                          value: _RowAction.later,
                          child: Text(strings.moveDown),
                        ),
                      PopupMenuItem(
                        value: _RowAction.remove,
                        child: Text(strings.remove),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  onPressed: _add,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(strings.addActivity),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(strings.save)),
      ],
    );
  }
}

class _ActivityEditor extends StatefulWidget {
<<<<<<< HEAD
  const _ActivityEditor({
    this.activity,
    required this.quick,
    this.notifications,
  });
  final PlannedActivity? activity;
  final bool quick;
  final ActivityNotificationPort? notifications;
=======
  const _ActivityEditor({this.activity, required this.quick});
  final PlannedActivity? activity;
  final bool quick;
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e

  @override
  State<_ActivityEditor> createState() => _ActivityEditorState();
}

class _ActivityEditorState extends State<_ActivityEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.activity?.name);
  late final _minutes = TextEditingController(
    text: widget.activity?.duration?.inMinutes.toString(),
  );
  late bool _open =
      widget.activity != null && widget.activity!.duration == null;
  late bool _automatic =
      widget.quick || widget.activity?.startMode == StartMode.automatic;
<<<<<<< HEAD
  late bool _notifyAtEnd = widget.activity?.notifyAtEnd ?? false;
  bool _notificationDenied = false;

  Future<void> _toggleAlert(bool enabled) async {
    setState(() => _notifyAtEnd = enabled);
    if (!enabled || widget.notifications == null) return;
    final allowed = await widget.notifications!.requestPermission();
    if (mounted) setState(() => _notificationDenied = !allowed);
  }
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e

  @override
  void dispose() {
    _name.dispose();
    _minutes.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      PlannedActivity(
        id: widget.activity?.id ?? newLocalId(),
        name: _name.text.trim(),
        duration: _open ? null : _duration(_minutes),
        startMode: _automatic ? StartMode.automatic : StartMode.manual,
<<<<<<< HEAD
        notifyAtEnd: _notifyAtEnd,
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
<<<<<<< HEAD
    final alertSupported =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.windows);
    return AlertDialog(
      title: SectionHeading(
        icon: widget.quick ? Icons.timer_outlined : Icons.checklist_rounded,
        title: widget.quick
=======
    return AlertDialog(
      title: Text(
        widget.quick
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
            ? strings.timerSetup
            : widget.activity == null
            ? strings.addActivity
            : strings.editActivity,
      ),
      scrollable: true,
      content: SizedBox(
        width: 410,
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                autofocus: true,
                decoration: InputDecoration(labelText: strings.activityName),
                validator: (value) => _nameError(context, value),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<bool>(
                initialValue: _open,
                isExpanded: true,
                items: [
                  DropdownMenuItem(
                    value: false,
                    child: Text(strings.fixedTimer),
                  ),
                  DropdownMenuItem(value: true, child: Text(strings.openTimer)),
                ],
                onChanged: (value) => setState(() => _open = value!),
              ),
              if (!_open) ...[
                const SizedBox(height: 14),
                _minutesInput(context, _minutes, strings.minutes),
<<<<<<< HEAD
                if (alertSupported) ...[
                  const SizedBox(height: 14),
                  SurfaceCard(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.activityAlert),
                      subtitle: _notifyAtEnd && _notificationDenied
                          ? Text(strings.activityAlertPermissions)
                          : null,
                      value: _notifyAtEnd,
                      onChanged: (value) => _toggleAlert(value == true),
                    ),
                  ),
                ],
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
              ],
              if (!widget.quick) ...[
                const SizedBox(height: 12),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(strings.autoStart),
                  subtitle: Text(strings.futureHelp),
                  value: _automatic,
                  onChanged: (value) => setState(() => _automatic = value),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancel),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(widget.quick ? strings.startActivity : strings.save),
        ),
      ],
    );
  }
}

Future<PauseMode?> pickPause(BuildContext context, {bool block = false}) {
  final strings = context.strings;
  return showDialog<PauseMode>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(block ? strings.pauseBlock : strings.pause),
      content: block ? Text(strings.pauseBlockHint) : null,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancel),
        ),
        OutlinedButton(
          onPressed: () => Navigator.pop(context, PauseMode.continuing),
          child: Text(strings.continueClock),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, PauseMode.frozen),
          child: Text(strings.freezeClock),
        ),
      ],
    ),
  );
}

Future<Duration?> pickExtension(BuildContext context, {bool block = false}) =>
    showDialog<Duration>(
      context: context,
      builder: (_) => _ExtensionDialog(block: block),
    );

class _ExtensionDialog extends StatefulWidget {
  const _ExtensionDialog({required this.block});
  final bool block;

  @override
  State<_ExtensionDialog> createState() => _ExtensionDialogState();
}

class _ExtensionDialogState extends State<_ExtensionDialog> {
  final _minutes = TextEditingController();
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _minutes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return AlertDialog(
      title: Text(widget.block ? strings.extendBlock : strings.extend),
      scrollable: true,
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _minutesInput(context, _minutes, strings.extraMinutes),
            if (!widget.block) ...[
              const SizedBox(height: 12),
              Text(strings.extendHint),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (_form.currentState!.validate()) {
              Navigator.pop(context, _duration(_minutes));
            }
          },
          child: Text(strings.extend),
        ),
      ],
    );
  }
}

typedef ActivityDecision = ({ActivityResult result, String note, bool advance});

Future<ActivityDecision?> pickOutcome(
  BuildContext context, {
  required PlannedActivity activity,
  required ActivityResult initial,
  required bool advance,
}) => showDialog<ActivityDecision>(
  context: context,
  builder: (_) =>
      _OutcomeDialog(activity: activity, initial: initial, advance: advance),
);

class _OutcomeDialog extends StatefulWidget {
  const _OutcomeDialog({
    required this.activity,
    required this.initial,
    required this.advance,
  });
  final PlannedActivity activity;
  final ActivityResult initial;
  final bool advance;

  @override
  State<_OutcomeDialog> createState() => _OutcomeDialogState();
}

class _OutcomeDialogState extends State<_OutcomeDialog> {
  final _notes = TextEditingController();
  late var _outcome = widget.initial;
  late var _advance = widget.advance;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return AlertDialog(
      title: Text(strings.finishTitle),
      scrollable: true,
      content: SizedBox(
        width: 410,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.activity.name,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<ActivityResult>(
              decoration: InputDecoration(labelText: strings.outcome),
              initialValue: _outcome,
              isExpanded: true,
              items: [
                for (final result in [
                  ActivityResult.completed,
                  ActivityResult.notDone,
                ])
                  DropdownMenuItem(
                    value: result,
                    child: Text(resultLabel(strings, result)),
                  ),
              ],
              onChanged: (value) => _outcome = value!,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _notes,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: strings.notes,
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(strings.advance),
              value: _advance,
              onChanged: (value) => setState(() => _advance = value ?? false),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, (
            result: _outcome,
            note: _notes.text,
            advance: _advance,
          )),
          child: Text(strings.save),
        ),
      ],
    );
  }
}
