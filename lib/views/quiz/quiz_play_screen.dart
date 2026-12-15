import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/quiz_controller.dart';
import '../../models/quiz.dart';
import '../../models/skill.dart';
import '../../utils/app_theme.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/responsive.dart';

/// Plays one quiz: one question at a time, instant feedback with an
/// explanation, then the score, which is saved through the REST API.
class QuizPlayScreen extends StatefulWidget {
  const QuizPlayScreen({super.key, required this.topic, required this.questions});

  final QuizTopic topic;
  final List<QuizQuestion> questions;

  @override
  State<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends State<QuizPlayScreen> {
  int _index = 0;
  int? _picked; // option chosen for the current question
  int _score = 0;
  bool _finished = false;

  // Saving state for the result screen.
  bool _saving = false;
  String? _saveMessage; // null + !_saving = saved on the server

  QuizQuestion get _q => widget.questions[_index];
  bool get _answered => _picked != null;
  bool get _inProgress => !_finished && (_index > 0 || _answered);

  void _pick(int i) {
    if (_answered) return;
    setState(() {
      _picked = i;
      if (i == _q.correctIndex) _score++;
    });
  }

  Future<void> _next() async {
    if (_index < widget.questions.length - 1) {
      setState(() {
        _index++;
        _picked = null;
      });
      return;
    }
    setState(() {
      _finished = true;
      _saving = true;
    });
    final message =
        await context.read<QuizController>().saveResult(widget.topic, _score, widget.questions.length);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _saveMessage = message;
    });
  }

  void _restart() {
    final again = context.read<QuizController>().buildQuiz(widget.topic);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => QuizPlayScreen(topic: widget.topic, questions: again)),
    );
  }

  Future<bool> _confirmLeave() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave the quiz?'),
        content: const Text('Your answers so far will not be saved.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep going')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Leave')),
        ],
      ),
    );
    return yes == true;
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.topic == QuizTopic.mixed ? 'Mixed quiz' : '${widget.topic.label} quiz';
    return PopScope(
      canPop: !_inProgress,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmLeave() && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ResponsiveCenter(child: _finished ? _buildResult(context) : _buildQuestion(context)),
      ),
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final total = widget.questions.length;
    final correct = _answered && _picked == _q.correctIndex;

    return Column(
      children: [
        // Progress through the quiz.
        TweenAnimationBuilder<double>(
          tween: Tween(end: (_index + (_answered ? 1 : 0)) / total),
          duration: const Duration(milliseconds: 300),
          builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 6, color: widget.topic.color),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Row(
                children: [
                  Text('Question ${_index + 1} of $total', style: text.labelLarge?.copyWith(color: scheme.primary)),
                  const Spacer(),
                  Icon(Icons.check_circle, size: 18, color: AppTheme.emerald),
                  const SizedBox(width: 4),
                  Text('$_score', style: text.labelLarge),
                ],
              ),
              const SizedBox(height: 12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(_q.question, key: ValueKey(_index), style: text.headlineSmall),
              ),
              const SizedBox(height: 20),
              for (var i = 0; i < _q.options.length; i++) ...[
                _OptionCard(
                  label: String.fromCharCode(65 + i),
                  text: _q.options[i],
                  state: !_answered
                      ? _OptionState.idle
                      : i == _q.correctIndex
                          ? _OptionState.correct
                          : i == _picked
                              ? _OptionState.wrong
                              : _OptionState.dimmed,
                  onTap: () => _pick(i),
                ),
                const SizedBox(height: 10),
              ],
              // Feedback with the explanation, after answering.
              AnimatedSize(
                duration: const Duration(milliseconds: 250),
                child: !_answered
                    ? const SizedBox(width: double.infinity)
                    : Semantics(
                        liveRegion: true,
                        child: Container(
                          margin: const EdgeInsets.only(top: 6),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: (correct ? AppTheme.emerald : const Color(0xFFDC2626)).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(correct ? 'Correct!' : 'Not quite',
                                  style: text.titleMedium?.copyWith(
                                      color: correct ? AppTheme.emerald : const Color(0xFFDC2626))),
                              if (_q.explanation.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(_q.explanation, style: text.bodyMedium),
                              ],
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _answered ? _next : null,
              icon: Icon(_index == total - 1 ? Icons.flag_rounded : Icons.arrow_forward_rounded),
              label: Text(!_answered ? 'Choose an answer' : (_index == total - 1 ? 'See my score' : 'Next question')),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResult(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final total = widget.questions.length;
    final percent = (_score * 100 / total).round();
    final (headline, sub) = switch (percent) {
      >= 90 => ('Ace!', 'Outstanding. You really know your tennis.'),
      >= 70 => ('Great rally!', 'Strong result. Review the ones you missed.'),
      >= 50 => ('Good effort', 'You are getting there. Try this topic again soon.'),
      _ => ('Keep practising', 'Read the drills for this topic, then try again.'),
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
      children: [
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: percent / 100),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => ProgressRing(
              progress: v,
              size: 160,
              strokeWidth: 14,
              color: widget.topic.color,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${(v * 100).round()}%', style: text.displaySmall?.copyWith(fontWeight: FontWeight.w800)),
                  Text('$_score of $total', style: text.titleSmall),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(headline, textAlign: TextAlign.center, style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(sub, textAlign: TextAlign.center, style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant)),
        const SizedBox(height: 20),
        // Where the score was saved.
        Center(
          child: _saving
              ? const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                    SizedBox(width: 8),
                    Text('Saving your score…'),
                  ],
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_saveMessage == null ? Icons.cloud_done_rounded : Icons.info_outline,
                        size: 18, color: _saveMessage == null ? AppTheme.emerald : scheme.tertiary),
                    const SizedBox(width: 8),
                    Flexible(child: Text(_saveMessage ?? 'Score saved to your account')),
                  ],
                ),
        ),
        const SizedBox(height: 28),
        FilledButton.icon(onPressed: _restart, icon: const Icon(Icons.replay_rounded), label: const Text('Try again')),
        const SizedBox(height: 10),
        OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Back to quizzes')),
      ],
    );
  }
}

enum _OptionState { idle, correct, wrong, dimmed }

/// One answer option. Turns green or red after answering.
class _OptionCard extends StatelessWidget {
  const _OptionCard({required this.label, required this.text, required this.state, required this.onTap});

  final String label;
  final String text;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const red = Color(0xFFDC2626);
    final (Color border, Color fill, IconData? icon) = switch (state) {
      _OptionState.idle => (scheme.outlineVariant, scheme.surfaceContainerLow, null),
      _OptionState.correct => (AppTheme.emerald, AppTheme.emerald.withValues(alpha: 0.12), Icons.check_circle_rounded),
      _OptionState.wrong => (red, red.withValues(alpha: 0.10), Icons.cancel_rounded),
      _OptionState.dimmed => (scheme.outlineVariant, scheme.surfaceContainerLow.withValues(alpha: 0.5), null),
    };
    return Semantics(
      button: state == _OptionState.idle,
      label: '$label: $text${state == _OptionState.correct ? ', correct answer' : state == _OptionState.wrong ? ', your answer, wrong' : ''}',
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border, width: state == _OptionState.idle ? 1 : 2),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: state == _OptionState.idle ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: state == _OptionState.idle ? scheme.primaryContainer : border,
                    child: Text(label,
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: state == _OptionState.idle ? scheme.onPrimaryContainer : Colors.white)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Opacity(
                      opacity: state == _OptionState.dimmed ? 0.6 : 1,
                      child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
                    ),
                  ),
                  if (icon != null) Icon(icon, color: border),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
