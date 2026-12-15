import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../models/skill.dart';
import '../../utils/validators.dart';
import '../../widgets/auth_background.dart';
import '../../widgets/form_widgets.dart';
import '../../widgets/skill_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  Level _level = Level.beginner;
  bool _hidePassword = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthController>();
    auth.clearError();
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final ok = await auth.register(
      name: _name.text,
      email: _email.text,
      password: _password.text,
      level: _level,
    );
    // Close this screen; AuthGate (underneath) now shows the home screen.
    if (ok && mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final text = Theme.of(context).textTheme;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: AuthBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  children: [
                    const AuthHeader(subtitle: 'Create your account and start learning step by step'),
                    const SizedBox(height: 24),
                    Card(
                      elevation: 8,
                      shadowColor: Colors.black38,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                        child: Form(
                          key: _form,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text('Create account', style: text.headlineSmall),
                              const SizedBox(height: 16),
                              if (auth.errorMessage != null) ...[
                                ErrorBanner(message: auth.errorMessage!, onClose: auth.clearError),
                                const SizedBox(height: 16),
                              ],
                              TextFormField(
                                controller: _name,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person_outline)),
                                validator: Validators.name,
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
                                validator: Validators.email,
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _password,
                                obscureText: _hidePassword,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  helperText: 'At least 8 characters, with letters and numbers',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    tooltip: _hidePassword ? 'Show password' : 'Hide password',
                                    icon: Icon(_hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                                    onPressed: () => setState(() => _hidePassword = !_hidePassword),
                                  ),
                                ),
                                validator: Validators.newPassword,
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _confirm,
                                obscureText: _hidePassword,
                                textInputAction: TextInputAction.done,
                                decoration: const InputDecoration(labelText: 'Confirm password', prefixIcon: Icon(Icons.lock_outline)),
                                validator: Validators.confirmPassword(() => _password.text),
                              ),
                              const SizedBox(height: 20),
                              Text('Your tennis level', style: text.titleSmall),
                              const SizedBox(height: 8),
                              OptionBar<Level>(
                                options: [for (final l in Level.values) (l, l.label)],
                                selected: _level,
                                padding: EdgeInsets.zero,
                                onChanged: (l) => setState(() => _level = l),
                              ),
                              const SizedBox(height: 24),
                              LoadingButton(label: 'Create account', icon: Icons.person_add_alt_1, busy: auth.isBusy, onPressed: _submit),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
