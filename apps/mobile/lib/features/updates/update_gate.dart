import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/toasts.dart';
import '../../l10n/generated/app_localizations.dart';
import 'update_controller.dart';

/// Checks Google Play for a newer version on launch and on every return to the app, and shows
/// the install prompt once a background (flexible) update has downloaded.
class UpdateGate extends ConsumerStatefulWidget {
  const UpdateGate({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<UpdateGate> createState() => _UpdateGateState();
}

class _UpdateGateState extends ConsumerState<UpdateGate> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (mounted) ref.read(updateControllerProvider.notifier).check();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _showInstallPrompt() {
    final t = AppLocalizations.of(context);
    // Stays until the person installs or swipes it away; coming back to the app shows it again.
    AppToaster.of(context).message(
      t.updateReady,
      action: t.updateInstall,
      onAction: () => ref.read(updateControllerProvider.notifier).install(),
      persist: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(updateControllerProvider, (_, next) {
      if (next.readyToInstall) _showInstallPrompt();
    });
    return widget.child;
  }
}
