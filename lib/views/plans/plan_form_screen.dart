import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/plan_controller.dart';
import '../../models/skill.dart';
import '../../models/training_plan.dart';
import '../../utils/date_util.dart';
import '../../utils/validators.dart';
import '../../widgets/responsive.dart';
import '../../widgets/skill_widgets.dart';

/// Create a new training plan, or edit the details of an existing one.
/// Pops with the plan id after saving.
class PlanFormScreen extends StatefulWidget {
  const PlanFormScreen({super.key, this.plan});

  final TrainingPlan? plan; // null = new plan

  @override
  State<PlanFormScreen> createState() => _PlanFormScreenState();
}

class _PlanFormScreenState extends State<PlanFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _notes;
  late Skill _focus;
  late DateTimeRange _range;
  String? _rangeError;

  bool get _isEdit => widget.plan != null;

  @override
  void initState() {
    super.initState();
    final p = widget.plan;
    final monday = DateUtil.weekStart(DateUtil.today());
    _title = TextEditingController(text: p?.title ?? '');
    _notes = TextEditingController(text: p?.notes ?? '');
    _focus = p?.focusSkill ?? Skill.serve;
    // A new plan covers this week, Monday to Sunday.
    _range = p == null
        ? DateTimeRange(start: monday, end: monday.add(const Duration(days: 6)))
        : DateTimeRange(start: p.startDate, end: p.endDate);
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickRange() async {
    final today = DateUtil.today();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 1, 12, 31),
      initialDateRange: _range,
      helpText: 'Plan runs from – to',
    );
    if (picked != null) {
      setState(() {
        _range = picked;
        _rangeError = null;
      });
    }
  }

  String? _validateRange() {
    final days = _range.end.difference(_range.start).inDays + 1;
    if (days > PlanController.maxWeeks * 7) return 'A plan can be up to ${PlanController.maxWeeks} weeks long.';
    // Only new plans must not end in the past; old plans can still be renamed.
    if (!_isEdit && _range.end.isBefore(DateUtil.today())) return 'The plan must not end in the past.';
    return null;
  }

  void _save() {
    final rangeError = _validateRange();
    setState(() => _rangeError = rangeError);
    if (!_form.currentState!.validate() || rangeError != null) return;

    final plans = context.read<PlanController>();
    if (_isEdit) {
      plans.update(widget.plan!,
          title: _title.text, focusSkill: _focus, start: _range.start, end: _range.end, notes: _notes.text);
      Navigator.of(context).pop(widget.plan!.id);
    } else {
      final id = plans.add(
          title: _title.text, focusSkill: _focus, start: _range.start, end: _range.end, notes: _notes.text);
      Navigator.of(context).pop(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final days = _range.end.difference(_range.start).inDays + 1;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit plan' : 'New plan')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.check),
          label: Text(_isEdit ? 'Save changes' : 'Create plan'),
        ),
      ),
      body: ResponsiveCenter(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              TextFormField(
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                maxLength: 60,
                decoration: const InputDecoration(
                  labelText: 'Plan name',
                  hintText: 'e.g. Serve week',
                  prefixIcon: Icon(Icons.flag_outlined),
                ),
                validator: Validators.text('a plan name', min: 3, max: 60),
              ),
              const SizedBox(height: 8),
              Text('Focus skill', style: text.titleSmall),
              const SizedBox(height: 8),
              SkillSelector(
                selected: _focus,
                includeAll: false,
                padding: EdgeInsets.zero,
                onChanged: (s) => setState(() => _focus = s ?? _focus),
              ),
              const SizedBox(height: 20),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: _pickRange,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Dates',
                    prefixIcon: const Icon(Icons.date_range),
                    errorText: _rangeError,
                    helperText: '$days days',
                  ),
                  child: Text('${DateUtil.short(_range.start)} – ${DateUtil.short(_range.end)}'),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _notes,
                maxLength: 500,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Goal or notes (optional)',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes),
                ),
                validator: Validators.text('notes', max: 500, required: false),
              ),
              if (!_isEdit)
                Text(
                  'After creating the plan you can add drills to each day.',
                  style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
