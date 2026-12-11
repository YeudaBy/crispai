import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/web_links.dart';
import '../../l10n/generated/app_localizations.dart';
import 'google_auth.dart';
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
  bool _googleBusy = false;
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

  Future<void> _continueWithGoogle() async {
    final t = AppLocalizations.of(context);
    setState(() {
      _googleBusy = true;
      _error = null;
    });
    try {
      final signedIn = await ref.read(sessionProvider.notifier).signInWithGoogle();
      if (signedIn && mounted) context.go('/');
    } on GoogleAuthUnavailable {
      if (mounted) setState(() => _error = t.googleUnavailable);
    } on GoogleSignInIncomplete {
      if (mounted) setState(() => _error = t.googleSignInIncomplete);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = switch (problemCode(error)) {
          'oauth_invalid' => t.googleSignInFailed,
          'oauth_email_required' => t.googleEmailRequired,
          _ => t.errorGeneric,
        };
      });
    } finally {
      if (mounted) setState(() => _googleBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final busy = _busy || _googleBusy;
    final google = ref.watch(googleAuthProvider);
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
                    if (google.supported) ...[
                      _GoogleButton(
                        busy: _googleBusy,
                        onPressed: busy ? null : _continueWithGoogle,
                      ),
                      const SizedBox(height: 20),
                      _OrDivider(label: t.orEmail),
                      const SizedBox(height: 20),
                    ],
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
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _error!,
                          style: TextStyle(color: Theme.of(context).colorScheme.error),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: busy ? null : _submit,
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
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
                    // Google sign-in on the login screen can create an account too.
                    const SizedBox(height: 16),
                    const _LegalNote(),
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

/// "Continue with Google", with Google's own "G" mark as its brand guidelines ask.
class _GoogleButton extends StatelessWidget {
  const _GoogleButton({required this.busy, required this.onPressed});

  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      child: busy
          ? SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                semanticsLabel: t.continueWithGoogle,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  'assets/brand/google-g.svg',
                  width: 20,
                  height: 20,
                  excludeFromSemantics: true,
                ),
                const SizedBox(width: 12),
                Text(t.continueWithGoogle),
              ],
            ),
    );
  }
}

/// The terms and privacy notice shown under every way to create an account.
class _LegalNote extends ConsumerWidget {
  const _LegalNote();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Future<void> open(String path) async {
      final messenger = ScaffoldMessenger.of(context);
      if (!await ref.read(webLinksProvider).open(path)) {
        messenger.showSnackBar(SnackBar(content: Text(t.linkOpenFailed)));
      }
    }

    return Column(
      children: [
        Text(
          t.legalNote,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            TextButton(onPressed: () => open('/terms'), child: Text(t.termsOfUse)),
            TextButton(onPressed: () => open('/privacy'), child: Text(t.privacyPolicy)),
          ],
        ),
      ],
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}
