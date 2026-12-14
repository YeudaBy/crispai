import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/api.dart';
import '../../core/web_links.dart';
import '../../l10n/generated/app_localizations.dart';
import 'google_auth.dart';
import 'recovery.dart';
import 'session.dart';
import '../../app/app_icon.dart';
import '../../app/controls.dart';
import '../../app/palette.dart';
import '../../app/theme.dart';
import '../../app/toasts.dart';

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
  bool _showPassword = false;
  bool _googleBusy = false;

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
    final toaster = AppToaster.of(context);
    setState(() => _busy = true);
    final session = ref.read(sessionProvider.notifier);
    try {
      if (widget.register) {
        await session.signUp(_email.text, _password.text, _name.text);
      } else {
        await session.signIn(_email.text, _password.text);
      }
      // New accounts get the welcome step first, as on the website.
      if (mounted) context.go(widget.register ? '/welcome' : '/');
    } catch (error) {
      toaster.error(authErrorMessage(error, t));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Sign-up wants the API's minimum length; sign-in only needs something typed.
  String? _checkPassword(String? v, AppLocalizations t) {
    if (!widget.register) return (v == null || v.isEmpty) ? '' : null;
    return (v == null || v.length < 10) ? t.passwordTooShort : null;
  }

  Future<void> _continueWithGoogle() async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    setState(() => _googleBusy = true);
    try {
      final isNew = await ref.read(sessionProvider.notifier).signInWithGoogle();
      if (isNew != null && mounted) context.go(isNew ? '/welcome' : '/');
    } on GoogleAuthUnavailable {
      toaster.error(t.googleUnavailable);
    } on GoogleSignInIncomplete {
      toaster.error(t.googleSignInIncomplete);
    } catch (error) {
      toaster.error(switch (problemCode(error)) {
        'oauth_invalid' => t.googleSignInFailed,
        'oauth_email_required' => t.googleEmailRequired,
        _ => t.errorGeneric,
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
                      // Signing in takes the username too; signing up needs the email.
                      decoration: InputDecoration(
                        labelText: widget.register ? t.email : t.emailOrUsername,
                      ),
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      autocorrect: false,
                      autofillHints: widget.register
                          ? const [AutofillHints.email]
                          : const [AutofillHints.username, AutofillHints.email],
                      validator: required,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      decoration: InputDecoration(
                        labelText: t.password,
                        helperText: widget.register ? t.passwordHint : null,
                        suffixIcon: IconButton(
                          tooltip: _showPassword ? t.hidePassword : t.showPassword,
                          onPressed: () => setState(() => _showPassword = !_showPassword),
                          icon: AppIcon(
                            _showPassword ? TablerIcon.eyeOff : TablerIcon.eye,
                            size: 20,
                            semanticLabel: _showPassword ? t.hidePassword : t.showPassword,
                          ),
                        ),
                      ),
                      obscureText: !_showPassword,
                      textDirection: TextDirection.ltr,
                      autofillHints: [
                        widget.register ? AutofillHints.newPassword : AutofillHints.password,
                      ],
                      validator: (v) => _checkPassword(v, t),
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    if (widget.register)
                      const SizedBox(height: 24)
                    else ...[
                      const SizedBox(height: 4),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: AppLink(
                          onTap: () => context.push('/forgot-password'),
                          label: t.forgotLink,
                          textAlign: TextAlign.start,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    ShadButton(
                      width: double.infinity,
                      enabled: !busy,
                      onPressed: busy ? null : _submit,
                      leading: _busy ? const ButtonSpinner() : null,
                      child: Text(widget.register ? t.signUp : t.signIn),
                    ),
                    const SizedBox(height: 4),
                    AppLink(
                      onTap: () =>
                          context.pushReplacement(widget.register ? '/login' : '/register'),
                      label: widget.register ? t.haveAccount : t.noAccount,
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

/// The website's /forgot-password: asks for a reset link by email. The link opens the website,
/// where the new password is chosen.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(authRecoveryProvider).forgotPassword(_email.text);
      if (mounted) setState(() => _sent = true);
    } catch (error) {
      toaster.error(authErrorMessage(error, t));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _backToSignIn() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(t.forgotTitle)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(t.forgotTitle, style: text.headlineMedium),
                  const SizedBox(height: 8),
                  Text(t.forgotSubtitle, style: text.bodyLarge?.copyWith(color: p.inkMuted)),
                  const SizedBox(height: 24),
                  if (_sent)
                    Semantics(
                      liveRegion: true,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: p.accentSoft,
                          borderRadius: BorderRadius.circular(kRadius),
                        ),
                        child: Text(t.forgotSent, style: text.bodyMedium),
                      ),
                    )
                  else ...[
                    TextFormField(
                      controller: _email,
                      decoration: InputDecoration(labelText: t.email),
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      autocorrect: false,
                      autofillHints: const [AutofillHints.email],
                      validator: (v) => (v == null || !v.contains('@') || v.trim().length < 3)
                          ? t.invalidEmail
                          : null,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 24),
                    ShadButton(
                      width: double.infinity,
                      enabled: !_busy,
                      onPressed: _busy ? null : _submit,
                      leading: _busy ? const ButtonSpinner() : null,
                      child: Text(t.forgotSubmit),
                    ),
                  ],
                  const SizedBox(height: 8),
                  AppLink(onTap: _backToSignIn, label: t.backToSignIn),
                ],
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
    return ShadButton.outline(
      width: double.infinity,
      onPressed: onPressed,
      gap: 12,
      leading: busy
          ? const ButtonSpinner()
          : SvgPicture.asset(
              'assets/brand/google-g.svg',
              width: 20,
              height: 20,
              excludeFromSemantics: true,
            ),
      child: Text(t.continueWithGoogle),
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
      final toaster = AppToaster.of(context);
      if (!await ref.read(webLinksProvider).open(path)) {
        toaster.error(t.linkOpenFailed);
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
            AppLink(onTap: () => open('/terms'), label: t.termsOfUse),
            AppLink(onTap: () => open('/privacy'), label: t.privacyPolicy),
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

/// The message for a failed email sign-in or sign-up: the API's problem code first, then the
/// field that failed validation, so a rejected password or email says what to fix.
String authErrorMessage(Object error, AppLocalizations t) {
  switch (problemCode(error)) {
    case 'invalid_credentials':
      return t.invalidCredentials;
    case 'email_taken':
      return t.emailTaken;
    case 'rate_limited':
      return t.tooManyAttempts;
  }
  final fields = problemFieldErrors(error);
  final password = fields['password'];
  if (password == 'password_breached') return t.passwordBreached;
  if (password == 'string_too_short') return t.passwordTooShort;
  if (fields.containsKey('email')) return t.invalidEmail;
  if (fields.containsKey('display_name')) return t.invalidDisplayName;
  return t.errorGeneric;
}
