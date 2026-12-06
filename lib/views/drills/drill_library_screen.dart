import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/drill_controller.dart';
import '../../models/drill.dart';
import '../../models/skill.dart';
import '../../widgets/drill_card.dart';
import '../../widgets/skill_widgets.dart';
import 'drill_detail_screen.dart';

/// Drill library: search by text, filter by skill and level, open a drill.
class DrillLibraryScreen extends StatefulWidget {
  const DrillLibraryScreen({super.key});

  @override
  State<DrillLibraryScreen> createState() => _DrillLibraryScreenState();
}

class _DrillLibraryScreenState extends State<DrillLibraryScreen> {
  late final TextEditingController _search =
      TextEditingController(text: context.read<DrillController>().query);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final drills = context.watch<DrillController>();
    final results = drills.filtered;
    final text = Theme.of(context).textTheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            onChanged: drills.setQuery,
            decoration: InputDecoration(
              hintText: 'Search drills',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _search.clear();
                        drills.setQuery('');
                      },
                    ),
            ),
          ),
        ),
        // Skill filter: one chip per skill, scrolls sideways on small screens.
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _SkillChip(
                label: 'All skills',
                selected: drills.skill == null,
                onTap: () => drills.setSkill(null),
              ),
              for (final s in Skill.values)
                _SkillChip(
                  label: s.label,
                  icon: s.icon,
                  color: s.color,
                  selected: drills.skill == s,
                  onTap: () => drills.setSkill(drills.skill == s ? null : s),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<Level>(
              segments: [for (final l in Level.values) ButtonSegment(value: l, label: Text(l.label))],
              selected: drills.levels,
              multiSelectionEnabled: true,
              emptySelectionAllowed: true,
              showSelectedIcon: false,
              onSelectionChanged: drills.setLevels,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  drills.isLoading ? 'Loading drills…' : '${results.length} of ${drills.all.length} drills',
                  style: text.labelLarge,
                ),
              ),
              if (drills.fromCache && drills.all.isNotEmpty)
                const Tooltip(
                  message: 'Showing the copy saved on this phone',
                  child: Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: Icon(Icons.cloud_off, size: 18),
                  ),
                ),
              if (drills.hasFilters)
                TextButton(
                  onPressed: () {
                    _search.clear();
                    drills.clearFilters();
                  },
                  child: const Text('Clear filters'),
                ),
            ],
          ),
        ),
        Expanded(child: _buildList(context, drills, results)),
      ],
    );
  }

  Widget _buildList(BuildContext context, DrillController drills, List<Drill> results) {
    if (drills.isLoading && drills.all.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (drills.errorMessage != null && drills.all.isEmpty) {
      return EmptyState(icon: Icons.wifi_off, title: 'Drills not available', message: drills.errorMessage);
    }
    if (drills.all.isEmpty) {
      return const EmptyState(
        icon: Icons.cloud_download_outlined,
        title: 'No drills downloaded yet',
        message: 'Connect to the internet once to download the drill library. After that it works offline.',
      );
    }
    if (results.isEmpty) {
      return EmptyState(
        icon: Icons.search_off,
        title: 'No drills match',
        message: 'Try another search word or clear the filters.',
        action: OutlinedButton(
          onPressed: () {
            _search.clear();
            drills.clearFilters();
          },
          child: const Text('Clear filters'),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: results.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final drill = results[i];
        return DrillCard(
          drill: drill,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => DrillDetailScreen(drillId: drill.id)),
          ),
        );
      },
    );
  }
}

class _SkillChip extends StatelessWidget {
  const _SkillChip({required this.label, required this.selected, required this.onTap, this.icon, this.color});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        avatar: icon == null ? null : Icon(icon, size: 18, color: selected ? null : color),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onTap(),
      ),
    );
  }
}
