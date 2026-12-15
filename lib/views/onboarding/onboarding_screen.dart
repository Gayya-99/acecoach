import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/app_images.dart';
import '../../utils/app_theme.dart';

/// One page of the "how to use" slider.
class _Slide {
  const _Slide({
    required this.image,
    required this.icon,
    required this.where,
    required this.title,
    required this.text,
    required this.steps,
  });

  final String image;
  final IconData icon; // the same icon as the tab in the bottom menu
  final String where; // where to find it in the app
  final String title;
  final String text;
  final List<String> steps;
}

const _slides = [
  _Slide(
    image: AppImages.heroClay,
    icon: Icons.space_dashboard_rounded,
    where: 'Home',
    title: 'Welcome to AceCoach',
    text: 'Learn tennis step by step: study a drill, practise it, plan your week and test what you know.',
    steps: [
      'Home shows your weekly goal, streak and skill balance',
      'It suggests a drill for your weakest skill',
      'Tap the sun/moon at the top for light or dark mode',
    ],
  ),
  _Slide(
    image: AppImages.serve,
    icon: Icons.sports_tennis_rounded,
    where: 'Drills tab',
    title: 'Learn the drills',
    text: '20 drills for serve, forehand, backhand, volley and footwork, from beginner to advanced.',
    steps: [
      'Pick a skill and level at the top',
      'Open a drill to read the steps and coaching tips',
      'Tap "Log this drill" after you practise it',
    ],
  ),
  _Slide(
    image: AppImages.racketGrass,
    icon: Icons.timer_rounded,
    where: 'Practice tab',
    title: 'Log your practice',
    text: 'Keep a diary of every session so you can see your progress.',
    steps: [
      'Tap "Log practice" and choose the skill',
      'Enter the minutes and rate it with 1–5 tennis balls',
      'Swipe a session to delete it. No internet? It saves and syncs later',
    ],
  ),
  _Slide(
    image: AppImages.courtDoubles,
    icon: Icons.event_note_rounded,
    where: 'Plans tab',
    title: 'Plan your week',
    text: 'Make a training plan and put drills on the days you train.',
    steps: [
      'Tap "New plan", give it a name and dates',
      'Tap "Add drill" and choose the day and minutes',
      "Tick drills off as you go; today's drills also appear on Home",
    ],
  ),
  _Slide(
    image: AppImages.quizHero,
    icon: Icons.quiz_rounded,
    where: 'Quiz button at the top, or the card on Home',
    title: 'Test your knowledge',
    text: 'Quick quizzes on the rules and on technique, with an explanation after every answer.',
    steps: [
      'Choose a topic or a mixed quiz',
      'Your score is saved; add a note about what you learned',
      'Try again to beat your best score',
    ],
  ),
];

/// "How to use" slider shown once after the first login, and again from
/// Profile > How to use AceCoach. Swipe or use the buttons to move.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  /// Saved on the phone so the slider is only shown once.
  static const seenKey = 'onboarding_seen';

  static Future<bool> hasBeenSeen() async {
    try {
      return (await SharedPreferences.getInstance()).getBool(seenKey) ?? false;
    } catch (_) {
      return true; // if storage fails, do not block the app
    }
  }

  static Future<void> markSeen() async {
    try {
      await (await SharedPreferences.getInstance()).setBool(seenKey, true);
    } catch (_) {/* ignore */}
  }

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  int _page = 0;

  bool get _last => _page == _slides.length - 1;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    if (_last) {
      widget.onDone();
    } else {
      _pages.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                // Skip
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: _last ? 0 : 1,
                      child: TextButton(onPressed: _last ? null : widget.onDone, child: const Text('Skip')),
                    ),
                  ),
                ),
                // Slides
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: _slides.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (_, i) => _SlideView(slide: _slides[i], number: i + 1),
                  ),
                ),
                // Dots
                Semantics(
                  label: 'Page ${_page + 1} of ${_slides.length}',
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _slides.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: i == _page ? 26 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _page ? AppTheme.emerald : Theme.of(context).colorScheme.outlineVariant,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                    ],
                  ),
                ),
                // Back / Next
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: Row(
                    children: [
                      if (_page > 0)
                        OutlinedButton(
                          onPressed: () => _pages.previousPage(
                              duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic),
                          child: const Text('Back'),
                        ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: _next,
                        icon: Icon(_last ? Icons.check_rounded : Icons.arrow_forward_rounded),
                        label: Text(_last ? 'Get started' : 'Next'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide, required this.number});

  final _Slide slide;
  final int number;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Photo with the tab icon on top.
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    slide.image,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (_, __, ___) =>
                        const DecoratedBox(decoration: BoxDecoration(gradient: AppTheme.heroGradient)),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, AppTheme.navy.withValues(alpha: 0.75)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    bottom: 14,
                    right: 14,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [AppTheme.emerald, AppTheme.emeraldBright]),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(slide.icon, color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            slide.where,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('STEP $number', style: text.labelLarge?.copyWith(color: AppTheme.emerald, letterSpacing: 1.5)),
          const SizedBox(height: 4),
          Text(slide.title, style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(slide.text, style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 16),
          for (var i = 0; i < slide.steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: AppTheme.ballYellow,
                    child: Text('${i + 1}',
                        style: const TextStyle(color: AppTheme.navy, fontWeight: FontWeight.w800, fontSize: 12)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(slide.steps[i], style: text.bodyLarge)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
