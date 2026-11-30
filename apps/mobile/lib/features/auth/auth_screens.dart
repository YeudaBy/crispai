import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../l10n/generated/app_localizations.dart';
import 'session.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) => const _AuthForm(register: false);
}

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) => const _AuthForm(register: true);
}

class _AuthForm extends ConsumerStatefulWidget {
  const _AuthForm({required this.register});
  final bool register;

  @override
  ConsumerState<_AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends ConsumerState<_AuthForm> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final t = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final session = ref.read(sessionProvider.notifier);
    try {
      if (widget.register) {
        await session.signUp(_email.text, _password.text, _name.text);
      } else {
        await session.signIn(_email.text, _password.text);
      }
      if (mounted) context.go('/');
    } catch (error) {
      setState(() {
        _error = switch (problemCode(error)) {
          'invalid_credentials' => t.invalidCredentials,
          'email_taken' => t.emailTaken,
          _ => t.errorGeneric,
        };
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    String? required(String? v) => (v == null || v.trim().isEmpty) ? '' : null;
    return Scaffold(
      appBar: AppBar(title: Text(widget.register ? t.signUp : t.signIn)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _form,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.register ? t.signUpTitle : t.signInTitle,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 24),
                    if (widget.register) ...[
                      TextFormField(
                        controller: _name,
                        decoration: InputDecoration(labelText: t.displayName),
                        autofillHints: const [AutofillHints.name],
                        validator: required,
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _email,
                      decoration: InputDecoration(labelText: t.email),
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      autofillHints: const [AutofillHints.email],
                      validator: required,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      decoration: InputDecoration(
                        labelText: t.password,
                        helperText: widget.register ? t.passwordHint : null,
                      ),
                      obscureText: true,
                      textDirection: TextDirection.ltr,
                      autofillHints: [
                        widget.register ? AutofillHints.newPassword : AutofillHints.password,
                      ],
                      validator: (v) =>
                          (v == null || v.length < (widget.register ? 10 : 1)) ? '' : null,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: TextStyle(color: Theme.of(context).colorScheme.error),
                        semanticsLabel: _error,
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                      child: _busy
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(widget.register ? t.signUp : t.signIn),
                    ),
                    TextButton(
                      onPressed: () =>
                          context.pushReplacement(widget.register ? '/login' : '/register'),
                      child: Text(widget.register ? t.haveAccount : t.noAccount),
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
