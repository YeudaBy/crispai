import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
  bool _promptShown = false;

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
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null || _promptShown) return;
    final t = AppLocalizations.of(context);
    _promptShown = true;
    messenger
        .showSnackBar(
          SnackBar(
            content: Text(t.updateReady),
            action: SnackBarAction(
              label: t.updateInstall,
              onPressed: () => ref.read(updateControllerProvider.notifier).install(),
            ),
          ),
        )
        .closed
        .then((_) {
          _promptShown = false;
        });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(updateControllerProvider, (_, next) {
      if (next.readyToInstall) _showInstallPrompt();
    });
    return widget.child;
  }
}
