import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/quiz_controller.dart';
import '../../models/quiz.dart';
import '../../models/skill.dart';
import '../../utils/app_images.dart';
import '../../utils/app_theme.dart';
import '../../utils/date_util.dart';
import '../../widgets/form_widgets.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/responsive.dart';
import '../../widgets/skill_widgets.dart';
import 'quiz_play_screen.dart';

/// Quiz hub: choose a topic, and see, annotate or delete past results.
class QuizHomeScreen extends StatelessWidget {
  const QuizHomeScreen({super.key});

  void _start(BuildContext context, QuizTopic topic) {
    final quiz = context.read<QuizController>();
    final questions = quiz.buildQuiz(topic);
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('There are no questions for this topic yet.')));
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => QuizPlayScreen(topic: topic, questions: questions)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizController>();
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tennis quiz'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: quiz.isLoading ? null : quiz.load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ResponsiveCenter(
        child: RefreshIndicator(
          onRefresh: quiz.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              const _QuizHero(),
              const SizedBox(height: 12),
              if (quiz.isLoading) const LinearProgressIndicator(),
              if (quiz.error != null) ...[
                ErrorBanner(message: quiz.error!),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: quiz.load,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try again'),
                  ),
                ),
              ],
              if (quiz.showingSavedCopy && quiz.error == null)
                const _InfoLine(icon: Icons.cloud_off_rounded, text: 'Offline: showing the quiz saved on this phone.'),
              if (quiz.questions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('Choose a topic', style: text.titleLarge),
                const SizedBox(height: 10),
                _TopicGrid(onStart: (t) => _start(context, t)),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: Text('Your results', style: text.titleLarge)),
                  if (quiz.pendingCount > 0)
                    Text('${quiz.pendingCount} waiting to upload', style: text.labelLarge),
                ],
              ),
              const SizedBox(height: 8),
              if (quiz.results.isEmpty && !quiz.isLoading)
                const EmptyState(
                  icon: Icons.emoji_events_outlined,
                  title: 'No quiz results yet',
                  message: 'Finish a quiz and your score is saved here.',
                )
              else
                for (final r in quiz.results) _ResultTile(result: r),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuizHero extends StatelessWidget {
  const _QuizHero();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
        constraints: const BoxConstraints(minHeight: 160),
        decoration: BoxDecoration(
          color: AppTheme.navy,
          image: DecorationImage(
            image: const AssetImage(AppImages.quizHero),
            fit: BoxFit.cover,
            alignment: const Alignment(0.3, -0.35), // player and ball in view
            onError: (_, __) {}, // without the photo the navy card is shown
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          // Brand gradient over the photo so the white text stays readable.
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.navy.withValues(alpha: 0.95),
                const Color(0xFF0B5D4B).withValues(alpha: 0.75),
                Colors.transparent,
              ],
              stops: const [0, 0.55, 1],
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.quiz_rounded, color: AppTheme.ballYellow, size: 32),
              SizedBox(height: 8),
              SizedBox(
                width: 240,
                child: Text('Test your tennis knowledge',
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.15)),
              ),
              SizedBox(height: 6),
              SizedBox(
                width: 230,
                child: Text('Rules and technique questions with an explanation after every answer.',
                    style: TextStyle(color: Colors.white70)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(color: color))),
        ],
      ),
    );
  }
}

/// Responsive grid of topic tiles (2 columns on phones, 3–4 on wider screens).
class _TopicGrid extends StatelessWidget {
  const _TopicGrid({required this.onStart});

  final ValueChanged<QuizTopic> onStart;

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizController>();
    return LayoutBuilder(
      builder: (context, c) {
        final columns = c.maxWidth >= 600 ? 4 : (c.maxWidth >= 420 ? 3 : 2);
        const gap = 10.0;
        final width = (c.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final t in QuizTopic.values)
              SizedBox(
                width: width,
                child: _TopicTile(
                  topic: t,
                  count: quiz.countFor(t),
                  best: quiz.bestFor(t),
                  onTap: () => onStart(t),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _TopicTile extends StatelessWidget {
  const _TopicTile({required this.topic, required this.count, required this.best, required this.onTap});

  final QuizTopic topic;
  final int count;
  final int? best;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final questions = topic == QuizTopic.mixed && count > QuizController.questionsPerQuiz
        ? QuizController.questionsPerQuiz
        : count;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: count == 0 ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkillIcon(icon: topic.icon, color: topic.color),
              const SizedBox(height: 10),
              Text(topic == QuizTopic.mixed ? 'Mixed quiz' : topic.label,
                  style: text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text('$questions questions', style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              const SizedBox(height: 6),
              Text(
                best == null ? 'Not taken yet' : 'Best: $best%',
                style: text.labelLarge?.copyWith(color: best == null ? scheme.onSurfaceVariant : topic.color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.result});

  final QuizResult result;

  Future<void> _editNote(BuildContext context) async {
    final quiz = context.read<QuizController>();
    final messenger = ScaffoldMessenger.of(context);
    final note = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _NoteSheet(initial: result.note),
    );
    if (note == null) return;
    final error = await quiz.updateNote(result, note);
    messenger.showSnackBar(SnackBar(content: Text(error ?? 'Note saved')));
  }

  Future<void> _delete(BuildContext context) async {
    final quiz = context.read<QuizController>();
    final messenger = ScaffoldMessenger.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this result?'),
        content: Text('${result.topic.label} quiz · ${result.score}/${result.total} on ${DateUtil.short(result.takenAt)}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (yes != true) return;
    final error = await quiz.deleteResult(result);
    messenger.showSnackBar(SnackBar(content: Text(error ?? 'Result deleted')));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final busy = context.watch<QuizController>().isBusy(result.id);
    final color = result.topic.color;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProgressRing(
                progress: result.percent / 100,
                size: 52,
                strokeWidth: 6,
                color: color,
                child: Text('${result.percent}%', style: text.labelMedium?.copyWith(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${result.topic == QuizTopic.mixed ? 'Mixed' : result.topic.label} quiz · ${result.score}/${result.total}',
                      style: text.titleSmall,
                    ),
                    Text(DateUtil.friendly(result.takenAt),
                        style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                    if (result.pending)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            Icon(Icons.cloud_upload_outlined, size: 14, color: scheme.tertiary),
                            const SizedBox(width: 4),
                            Text('Waiting to upload', style: text.labelSmall?.copyWith(color: scheme.tertiary)),
                          ],
                        ),
                      ),
                    if (result.note.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text('“${result.note}”', style: text.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
                      ),
                  ],
                ),
              ),
              if (busy)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                )
              else
                PopupMenuButton<String>(
                  tooltip: 'Result options',
                  onSelected: (v) => v == 'note' ? _editNote(context) : _delete(context),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'note',
                      child: ListTile(
                        leading: const Icon(Icons.edit_note),
                        title: Text(result.note.isEmpty ? 'Add note' : 'Edit note'),
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Delete')),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet to write what the player learned from a quiz.
class _NoteSheet extends StatefulWidget {
  const _NoteSheet({required this.initial});

  final String initial;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  final _form = GlobalKey<FormState>();
  late final _note = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('What did you learn?', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextFormField(
              controller: _note,
              autofocus: true,
              maxLines: 3,
              maxLength: QuizController.noteMaxLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'e.g. Remember: a let serve is replayed'),
              validator: (v) => (v ?? '').trim().length > QuizController.noteMaxLength
                  ? 'Keep it under ${QuizController.noteMaxLength} characters'
                  : null,
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () {
                if (_form.currentState!.validate()) Navigator.pop(context, _note.text.trim());
              },
              child: const Text('Save note'),
            ),
          ],
        ),
      ),
    );
  }
}
