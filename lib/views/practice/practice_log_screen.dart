import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/session_controller.dart';
import '../../models/practice_session.dart';
import '../../utils/date_util.dart';
import '../../widgets/session_tile.dart';
import '../../widgets/skill_widgets.dart';
import 'session_form_screen.dart';

/// Practice log: sessions grouped by day, with date and skill filters.
/// Swipe a session left to delete it (with Undo); tap it to edit.
class PracticeLogScreen extends StatelessWidget {
  const PracticeLogScreen({super.key});

  Future<void> _openForm(BuildContext context, {PracticeSession? session}) async {
    final message = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => SessionFormScreen(session: session)),
    );
    if (message != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _choosePeriod(BuildContext context, SessionPeriod period) async {
    final sessions = context.read<SessionController>();
    if (period != SessionPeriod.custom) {
      sessions.setPeriod(period);
      return;
    }
    final today = DateUtil.today();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(today.year - 2),
      lastDate: today,
      initialDateRange: sessions.customRange ??
          DateTimeRange(start: today.subtract(const Duration(days: 13)), end: today),
      helpText: 'Show sessions between',
    );
    if (range != null) sessions.setPeriod(SessionPeriod.custom, range: range);
  }

  @override
  Widget build(BuildContext context) {
    final sessions = context.watch<SessionController>();
    final groups = sessions.groupedByDay;
    final range = sessions.activeRange;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Log practice'),
      ),
      body: Column(
        children: [
          // Period filter
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final p in SessionPeriod.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(p == SessionPeriod.custom && sessions.period == p && range != null
                          ? '${DateUtil.short(range.start)} – ${DateUtil.short(range.end)}'
                          : p.label),
                      avatar: p == SessionPeriod.custom ? const Icon(Icons.date_range, size: 18) : null,
                      selected: sessions.period == p,
                      showCheckmark: false,
                      onSelected: (_) => _choosePeriod(context, p),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          SkillFilterBar(selected: sessions.skill, onChanged: sessions.setSkill),
          _Summary(sessions: sessions),
          Expanded(child: _buildList(context, sessions, groups)),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, SessionController sessions, Map<DateTime, List<PracticeSession>> groups) {
    if (sessions.isLoading && sessions.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (sessions.loadError != null && sessions.items.isEmpty) {
      return EmptyState(icon: Icons.wifi_off, title: 'Practice log not available', message: sessions.loadError);
    }
    if (sessions.items.isEmpty) {
      return EmptyState(
        icon: Icons.sports_tennis,
        title: 'No practice logged yet',
        message: 'Log each session to track your progress. It works offline too.',
        action: FilledButton.icon(
          onPressed: () => _openForm(context),
          icon: const Icon(Icons.add),
          label: const Text('Log your first session'),
        ),
      );
    }
    if (groups.isEmpty) {
      return const EmptyState(
        icon: Icons.filter_alt_off_outlined,
        title: 'No sessions in this period',
        message: 'Choose another period or skill.',
      );
    }

    final days = groups.keys.toList();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96), // room for the button
      itemCount: days.length,
      itemBuilder: (context, i) {
        final day = days[i];
        final list = groups[day]!;
        final minutes = list.fold<int>(0, (sum, s) => sum + s.durationMins);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
              child: Row(
                children: [
                  Expanded(child: Text(DateUtil.friendly(day), style: Theme.of(context).textTheme.titleSmall)),
                  Text('$minutes min', style: Theme.of(context).textTheme.labelLarge),
                ],
              ),
            ),
            for (final s in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Dismissible(
                  key: ValueKey(s.id),
                  direction: DismissDirection.endToStart,
                  background: const _DeleteBackground(),
                  onDismissed: (_) {
                    final removed = sessions.delete(s);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(
                        content: const Text('Session deleted'),
                        action: SnackBarAction(label: 'Undo', onPressed: () => sessions.restore(removed)),
                      ));
                  },
                  child: SessionTile(
                    session: s,
                    pendingSync: sessions.pendingIds.contains(s.id),
                    onTap: () => _openForm(context, session: s),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.sessions});

  final SessionController sessions;

  @override
  Widget build(BuildContext context) {
    final count = sessions.filtered.length;
    final minutes = sessions.filteredMinutes;
    final hours = (minutes / 60).toStringAsFixed(minutes % 60 == 0 ? 0 : 1);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$count ${count == 1 ? 'session' : 'sessions'} · $hours h',
              style: text.titleMedium,
            ),
          ),
          if (sessions.hasPendingWrites)
            Chip(
              avatar: const Icon(Icons.cloud_upload_outlined, size: 18),
              label: Text('${sessions.pendingIds.length} waiting to sync'),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: BorderRadius.circular(16)),
      child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
    );
  }
}
