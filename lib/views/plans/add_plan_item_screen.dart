import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../controllers/drill_controller.dart';
import '../../controllers/plan_controller.dart';
import '../../models/drill.dart';
import '../../models/skill.dart';
import '../../models/training_plan.dart';
import '../../utils/date_util.dart';
import '../../utils/validators.dart';
import '../../widgets/form_widgets.dart';
import '../../widgets/responsive.dart';
import '../../widgets/skill_widgets.dart';
import 'plan_form_screen.dart';

/// Schedules a drill on a weekday of a plan.
///
/// Opened from a plan (the player picks the drill) or from a drill page
/// (the player picks the plan). Pops with a message for a SnackBar.
class AddPlanItemScreen extends StatefulWidget {
  const AddPlanItemScreen({super.key, this.plan, this.drill})
      : assert(plan != null || drill != null);

  final TrainingPlan? plan;
  final Drill? drill;

  @override
  State<AddPlanItemScreen> createState() => _AddPlanItemScreenState();
}

class _AddPlanItemScreenState extends State<AddPlanItemScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _minutes;
  String? _planId;
  String? _drillId;
  late Skill _skill;
  int _day = DateUtil.today().weekday;
  String? _error;

  @override
  void initState() {
    super.initState();
    _planId = widget.plan?.id;
    _drillId = widget.drill?.id;
    _skill = widget.drill?.skill ?? widget.plan?.focusSkill ?? Skill.serve;
    _minutes = TextEditingController(text: '${widget.drill?.durationMins ?? 20}');
  }

  @override
  void dispose() {
    _minutes.dispose();
    super.dispose();
  }

  Future<void> _newPlan() async {
    final id = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const PlanFormScreen()),
    );
    if (id != null) setState(() => _planId = id);
  }

  void _save() {
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    final plans = context.read<PlanController>();
    final plan = _planId == null ? null : plans.byId(_planId!);
    final drill = context.read<DrillController>().byId(_drillId);
    if (plan == null) {
      setState(() => _error = 'Please choose a plan.');
      return;
    }
    if (drill == null) {
      setState(() => _error = 'Please choose a drill.');
      return;
    }
    final error = plans.addItem(plan, drill, day: _day, minutes: int.parse(_minutes.text.trim()));
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop('${drill.title} added to ${PlanItem.dayNames[_day - 1]} in ${plan.title}');
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final plans = context.watch<PlanController>();
    final drills = context.watch<DrillController>();
    final skillDrills = drills.forSkill(_skill);
    final openPlans = plans.open;
    // Keep a selection that is no longer in the list from breaking the dropdown.
    if (_drillId != null && !skillDrills.any((d) => d.id == _drillId)) _drillId = null;

    return Scaffold(
      appBar: AppBar(title: const Text('Add to plan')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton.icon(onPressed: _save, icon: const Icon(Icons.check), label: const Text('Add to plan')),
      ),
      body: ResponsiveCenter(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              if (_error != null) ...[
                ErrorBanner(message: _error!, onClose: () => setState(() => _error = null)),
                const SizedBox(height: 16),
              ],
              // ---- Plan ----
              if (widget.plan == null) ...[
                if (openPlans.isEmpty)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.calendar_month_outlined),
                      title: const Text('You have no current plans'),
                      subtitle: const Text('Create one to schedule this drill.'),
                      trailing: FilledButton.tonal(onPressed: _newPlan, child: const Text('New plan')),
                    ),
                  )
                else
                  DropdownButtonFormField<String>(
                    key: ValueKey('$_planId-${openPlans.length}'),
                    initialValue: openPlans.any((p) => p.id == _planId) ? _planId : null,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Plan', prefixIcon: Icon(Icons.calendar_month_outlined)),
                    items: [
                      for (final p in openPlans)
                        DropdownMenuItem(
                          value: p.id,
                          child: Text('${p.title} · ${DateUtil.short(p.startDate)} – ${DateUtil.short(p.endDate)}',
                              overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (id) => setState(() => _planId = id),
                    validator: (v) => v == null ? 'Please choose a plan' : null,
                  ),
                if (openPlans.isNotEmpty)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(onPressed: _newPlan, icon: const Icon(Icons.add), label: const Text('New plan')),
                  ),
                const SizedBox(height: 8),
              ],
              // ---- Drill ----
              if (widget.drill == null) ...[
                Text('Skill', style: text.titleSmall),
                const SizedBox(height: 8),
                SkillSelector(
                  selected: _skill,
                  includeAll: false,
                  padding: EdgeInsets.zero,
                  onChanged: (s) => setState(() => _skill = s ?? _skill),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  key: ValueKey(_skill),
                  initialValue: _drillId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Drill', prefixIcon: Icon(Icons.menu_book_outlined)),
                  items: [
                    for (final d in skillDrills)
                      DropdownMenuItem(
                        value: d.id,
                        child: Text('${d.title} · ${d.level.label}', overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (id) => setState(() {
                    _drillId = id;
                    final d = drills.byId(id);
                    if (d != null) _minutes.text = '${d.durationMins}';
                  }),
                  validator: (v) => v == null ? 'Please choose a drill' : null,
                ),
              ] else
                Card(
                  child: ListTile(
                    leading: SkillIcon(icon: widget.drill!.skill.icon, color: widget.drill!.skill.color),
                    title: Text(widget.drill!.title),
                    subtitle: Text('${widget.drill!.skill.label} · ${widget.drill!.level.label}'),
                  ),
                ),
              const SizedBox(height: 20),
              // ---- Day and minutes ----
              Text('Day', style: text.titleSmall),
              const SizedBox(height: 8),
              OptionBar<int>(
                options: [for (var d = 1; d <= 7; d++) (d, PlanItem.dayNames[d - 1])],
                selected: _day,
                padding: EdgeInsets.zero,
                onChanged: (d) => setState(() => _day = d),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _minutes,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Minutes',
                  suffixText: 'min',
                  prefixIcon: Icon(Icons.timer_outlined),
                ),
                validator: Validators.intRange('Minutes', 5, 120),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
