import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/palette.dart';
import '../../app/theme.dart';
import '../../app/toasts.dart';
import '../../l10n/generated/app_localizations.dart';
import 'auth_screens.dart' show authErrorMessage;
import 'recovery.dart';

/// The website's banner for a signed-in person who hasn't confirmed their email yet, with a
/// link that sends a fresh confirmation mail.
class VerifyBanner extends ConsumerStatefulWidget {
  const VerifyBanner({super.key});

  @override
  ConsumerState<VerifyBanner> createState() => _VerifyBannerState();
}

class _VerifyBannerState extends ConsumerState<VerifyBanner> {
  bool _busy = false;
  bool _sent = false;

  Future<void> _resend() async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(authRecoveryProvider).resendVerification();
      if (mounted) setState(() => _sent = true);
    } catch (error) {
      toaster.error(authErrorMessage(error, t));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final style = Theme.of(context).textTheme.bodyMedium;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 6, 6),
      decoration: BoxDecoration(color: p.accentSoft, borderRadius: BorderRadius.circular(kRadius)),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(t.verifyBanner, style: style),
          ),
          if (_sent)
            Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(t.verifyResent, style: style?.copyWith(fontWeight: FontWeight.w600)),
              ),
            )
          else
            AppLink(onTap: _busy ? () {} : _resend, label: t.verifyResend),
        ],
      ),
    );
  }
}
