import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/controls.dart';
import '../../app/feedback.dart';
import '../../app/toasts.dart';
import '../../core/api.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';

/// Changes the password of an account that has one. Accounts that only sign in with Google
/// never get here: account settings explains how to set a password instead.
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  bool _show = false;
  bool _busy = false;
  String? _currentError;
  String? _nextError;

  @override
  void initState() {
    super.initState();
    _current.addListener(_changed);
    _next.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  bool get _ready => _current.text.isNotEmpty && _next.text.isNotEmpty && !_busy;

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    final router = GoRouter.of(context);
    setState(() {
      _currentError = null;
      _nextError = _next.text.length < 10 ? t.passwordTooShort : null;
    });
    if (_nextError != null) {
      AppFeedback.warning();
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await ref.read(sessionProvider.notifier).changePassword(_current.text, _next.text);
      AppFeedback.success();
      toaster.message(t.passwordChanged);
      if (router.canPop()) router.pop();
    } catch (error) {
      if (problemCode(error) == 'invalid_password') {
        setState(() => _currentError = t.invalidPassword);
        AppFeedback.warning();
      } else if (problemFieldCodes(error).contains('password_breached')) {
        setState(() => _nextError = t.passwordBreached);
        AppFeedback.warning();
      } else if (problemCode(error) == 'validation_error') {
        setState(() => _nextError = t.passwordTooShort);
        AppFeedback.warning();
      } else {
        toaster.error(t.errorGeneric);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final eye = IconButton(
      tooltip: _show ? t.hidePassword : t.showPassword,
      onPressed: () => setState(() => _show = !_show),
      icon: AppIcon(
        _show ? TablerIcon.eyeOff : TablerIcon.eye,
        size: 20,
        semanticLabel: _show ? t.hidePassword : t.showPassword,
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(t.changePassword)),
      body: AutofillGroup(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
          children: [
            TextField(
              controller: _current,
              obscureText: !_show,
              textDirection: TextDirection.ltr,
              autofillHints: const [AutofillHints.password],
              decoration: InputDecoration(
                labelText: t.currentPassword,
                errorText: _currentError,
                suffixIcon: eye,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _next,
              obscureText: !_show,
              textDirection: TextDirection.ltr,
              autofillHints: const [AutofillHints.newPassword],
              onSubmitted: (_) => _ready ? _save() : null,
              decoration: InputDecoration(
                labelText: t.newPassword,
                helperText: t.passwordHint,
                errorText: _nextError,
              ),
            ),
            const SizedBox(height: 24),
            ShadButton(
              width: double.infinity,
              enabled: _ready,
              onPressed: _ready ? _save : null,
              leading: _busy ? const ButtonSpinner() : null,
              child: Text(t.changePassword),
            ),
          ],
        ),
      ),
    );
  }
}
