import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../controllers/theme_controller.dart';
import '../models/skill.dart';
import '../utils/app_images.dart';
import '../utils/app_theme.dart';
import '../utils/date_util.dart';
import '../utils/validators.dart';
import '../widgets/form_widgets.dart';
import 'onboarding/onboarding_screen.dart';

/// The player's profile: view details, change name and level, log out.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final profile = auth.profile;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    if (profile == null) return const Center(child: CircularProgressIndicator());

    final initials = profile.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        if (auth.errorMessage != null) ...[
          ErrorBanner(message: auth.errorMessage!, onClose: auth.clearError),
          const SizedBox(height: 12),
        ],
        Card(
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              children: [
                // Cover photo with the avatar overlapping its bottom edge.
                SizedBox(
                  height: 170,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        bottom: 44,
                        child: Image.asset(
                          AppImages.racketGrass,
                          fit: BoxFit.cover,
                          alignment: const Alignment(0, -0.1), // racket and ball in view
                          excludeFromSemantics: true,
                          errorBuilder: (_, __, ___) =>
                              const DecoratedBox(decoration: BoxDecoration(gradient: AppTheme.heroGradient)),
                        ),
                      ),
                      Positioned.fill(
                        bottom: 44,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, AppTheme.navy.withValues(alpha: 0.55)],
                            ),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(color: scheme.surfaceContainerLow, shape: BoxShape.circle),
                          child: CircleAvatar(
                            radius: 40,
                            backgroundColor: AppTheme.emerald,
                            child: Text(initials,
                                style: text.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(profile.name, style: text.titleLarge, textAlign: TextAlign.center),
                const SizedBox(height: 4),
                Text(profile.email, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                const SizedBox(height: 12),
                Chip(
                  avatar: const Icon(Icons.emoji_events_outlined, size: 18),
                  label: Text('${profile.level.label} player'),
                ),
                Text('Member since ${DateUtil.long(profile.createdAt)}',
                    style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const _AppearanceCard(),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.help_outline_rounded),
                title: const Text('How to use AceCoach'),
                subtitle: const Text('See the quick guide again'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (ctx) => OnboardingScreen(onDone: () => Navigator.of(ctx).pop()),
                  ),
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit profile'),
                subtitle: const Text('Change your name or level'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _editProfile(context),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                leading: Icon(Icons.logout, color: scheme.error),
                title: Text('Log out', style: TextStyle(color: scheme.error)),
                onTap: () => _confirmLogout(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _editProfile(BuildContext context) async {
    final auth = context.read<AuthController>();
    final result = await showModalBottomSheet<(String, Level)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EditProfileSheet(name: auth.profile!.name, level: auth.profile!.level),
    );
    if (result == null) return;
    auth.updateProfile(name: result.$1, level: result.$2);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Your data is saved in your account and will be here next time you log in.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Log out')),
        ],
      ),
    );
    if (yes == true && context.mounted) await context.read<AuthController>().logout();
  }
}

/// Bottom sheet form for changing name and level. It owns its text
/// controller, so the controller is disposed only after the sheet closes.
class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.name, required this.level});

  final String name;
  final Level level;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.name);
  late Level _level = widget.level;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Edit profile', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person_outline)),
              validator: Validators.name,
            ),
            const SizedBox(height: 16),
            SegmentedButton<Level>(
              segments: [for (final l in Level.values) ButtonSegment(value: l, label: Text(l.label))],
              selected: {_level},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _level = s.first),
            ),
            const SizedBox(height: 20),
            LoadingButton(
              label: 'Save',
              onPressed: () {
                if (_formKey.currentState!.validate()) Navigator.pop(context, (_name.text.trim(), _level));
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Light / dark / system switch. Saved on this device.
class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard();

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_outlined), label: Text('Light')),
                ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_outlined), label: Text('Dark')),
                ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.phone_android), label: Text('System')),
              ],
              selected: {theme.mode},
              showSelectedIcon: false,
              onSelectionChanged: (s) => theme.setMode(s.first),
            ),
          ],
        ),
      ),
    );
  }
}
