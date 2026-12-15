import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/plan_controller.dart';
import '../../models/training_plan.dart';
import '../../utils/app_images.dart';
import '../../widgets/plan_card.dart';
import '../../widgets/skill_widgets.dart';
import 'plan_detail_screen.dart';
import 'plan_form_screen.dart';

/// Plans tab: current, upcoming and finished training plans.
class PlanListScreen extends StatelessWidget {
  const PlanListScreen({super.key});

  Future<void> _create(BuildContext context) async {
    final id = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const PlanFormScreen()),
    );
    if (id != null && context.mounted) _open(context, id);
  }

  void _open(BuildContext context, String id) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlanDetailScreen(planId: id)));
  }

  @override
  Widget build(BuildContext context) {
    final plans = context.watch<PlanController>();

    return Scaffold(
      floatingActionButton: plans.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _create(context),
              icon: const Icon(Icons.add),
              label: const Text('New plan'),
            ),
      body: _body(context, plans),
    );
  }

  Widget _body(BuildContext context, PlanController plans) {
    if (plans.isLoading) return const Center(child: CircularProgressIndicator());
    if (plans.loadError != null && plans.items.isEmpty) {
      return EmptyState(icon: Icons.cloud_off_outlined, title: 'Plans unavailable', message: plans.loadError);
    }
    if (plans.isEmpty) {
      return EmptyState(
        icon: Icons.calendar_month_outlined,
        image: AppImages.courtDoubles,
        title: 'No training plans yet',
        message: 'Make a weekly plan, add drills to each day and tick them off as you train.',
        action: FilledButton.icon(
          onPressed: () => _create(context),
          icon: const Icon(Icons.add),
          label: const Text('Create your first plan'),
        ),
      );
    }

    Widget section(String title, List<TrainingPlan> list) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
              child: Text(title, style: Theme.of(context).textTheme.titleMedium),
            ),
            for (final p in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PlanCard(plan: p, pending: plans.isPending(p.id), onTap: () => _open(context, p.id)),
              ),
          ],
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96), // room for the button
      children: [
        if (plans.current.isNotEmpty) section('This week', plans.current),
        if (plans.upcoming.isNotEmpty) section('Upcoming', plans.upcoming),
        if (plans.finished.isNotEmpty) section('Finished', plans.finished),
      ],
    );
  }
}
