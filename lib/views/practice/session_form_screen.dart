import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../controllers/drill_controller.dart';
import '../../controllers/session_controller.dart';
import '../../models/drill.dart';
import '../../models/practice_session.dart';
import '../../models/skill.dart';
import '../../utils/date_util.dart';
import '../../utils/validators.dart';
import '../../widgets/form_widgets.dart';
import '../../widgets/rating_selector.dart';

/// Add a new practice session, or edit / delete an existing one.
class SessionFormScreen extends StatefulWidget {
  const SessionFormScreen({super.key, this.session, this.initialDrill});

  final PracticeSession? session; // null = new session
  final Drill? initialDrill; // when opened from a drill page

  @override
  State<SessionFormScreen> createState() => _SessionFormScreenState();
}

class _SessionFormScreenState extends State<SessionFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _minutes;
  late final TextEditingController _notes;
  late DateTime _date;
  late Skill _skill;
  String? _drillId;
  late int _rating;
  bool _ratingMissing = false;

  bool get _isEdit => widget.session != null;
  static const _quickMinutes = [15, 30, 45, 60, 90];

  @override
  void initState() {
    super.initState();
    final s = widget.session;
    final drill = widget.initialDrill;
    _date = s?.sessionDate ?? DateUtil.today();
    _skill = s?.skill ?? drill?.skill ?? Skill.serve;
    _drillId = s?.drillId ?? drill?.id;
    _rating = s?.rating ?? 0;
    _minutes = TextEditingController(text: '${s?.durationMins ?? drill?.durationMins ?? 30}');
    _notes = TextEditingController(text: s?.notes ?? '');
  }

  @override
  void dispose() {
    _minutes.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(DateUtil.today().year - 2),
      lastDate: DateUtil.today(), // future dates cannot be chosen
      helpText: 'When did you practise?',
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    final formOk = _form.currentState!.validate();
    setState(() => _ratingMissing = _rating == 0);
    if (!formOk || _rating == 0) return;

    final sessions = context.read<SessionController>();
    final drill = context.read<DrillController>().byId(_drillId);
    final minutes = int.parse(_minutes.text.trim());

    if (_isEdit) {
      sessions.update(widget.session!,
          skill: _skill, drill: drill, date: _date, minutes: minutes, rating: _rating, notes: _notes.text);
    } else {
      sessions.add(skill: _skill, drill: drill, date: _date, minutes: minutes, rating: _rating, notes: _notes.text);
    }
    Navigator.of(context).pop(_isEdit ? 'Session updated' : 'Session saved');
  }

  Future<void> _delete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this session?'),
        content: const Text('This removes it from your practice log.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    context.read<SessionController>().delete(widget.session!);
    Navigator.of(context).pop('Session deleted');
  }

  @override
  Widget build(BuildContext context) {
    final drills = context.watch<DrillController>().forSkill(_skill);
    final text = Theme.of(context).textTheme;
    // Keep the chosen drill only if it trains the chosen skill.
    if (_drillId != null && !drills.any((d) => d.id == _drillId)) _drillId = null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit session' : 'Log practice'),
        actions: [
          if (_isEdit)
            IconButton(tooltip: 'Delete session', icon: const Icon(Icons.delete_outline), onPressed: _delete),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text('Skill', style: text.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in Skill.values)
                    ChoiceChip(
                      label: Text(s.label),
                      avatar: Icon(s.icon, size: 18, color: _skill == s ? null : s.color),
                      selected: _skill == s,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _skill = s),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String?>(
                key: ValueKey(_skill), // rebuild the list when the skill changes
                initialValue: _drillId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Drill (optional)', prefixIcon: Icon(Icons.menu_book_outlined)),
                items: [
                  const DropdownMenuItem<String?>(value: null, child: Text('No specific drill')),
                  for (final d in drills)
                    DropdownMenuItem<String?>(
                      value: d.id,
                      child: Text('${d.title} · ${d.level.label}', overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (id) => setState(() => _drillId = id),
              ),
              const SizedBox(height: 16),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Date', prefixIcon: Icon(Icons.event_outlined)),
                  child: Text(DateUtil.friendly(_date)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _minutes,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                decoration: const InputDecoration(
                  labelText: 'Duration (minutes)',
                  prefixIcon: Icon(Icons.timer_outlined),
                  helperText: 'Between 5 and 300 minutes',
                ),
                validator: Validators.intRange('duration', 5, 300),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final m in _quickMinutes)
                    ChoiceChip(
                      label: Text('$m min'),
                      selected: _minutes.text.trim() == '$m',
                      onSelected: (_) => setState(() => _minutes.text = '$m'),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text('How did it go?', style: text.titleSmall),
              const SizedBox(height: 8),
              Center(
                child: RatingSelector(
                  value: _rating,
                  onChanged: (v) => setState(() {
                    _rating = v;
                    _ratingMissing = false;
                  }),
                ),
              ),
              if (_ratingMissing)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('Please rate your session',
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error)),
                ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _notes,
                maxLength: 500,
                maxLines: 4,
                minLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'What went well? What will you work on next time?',
                  alignLabelWithHint: true,
                ),
                validator: Validators.text('notes', max: 500, required: false),
              ),
              const SizedBox(height: 12),
              LoadingButton(label: _isEdit ? 'Save changes' : 'Save session', icon: Icons.check, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
