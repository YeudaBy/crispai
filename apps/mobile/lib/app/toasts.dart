import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_icon.dart';
import 'palette.dart';

enum ToastKind { info, error }

@immutable
class Toast {
  const Toast(
    this.message, {
    this.kind = ToastKind.info,
    this.action,
    this.onAction,
    this.persist = false,
  });
  final String message;
  final ToastKind kind;

  /// An optional button on the toast ("Undo", "Try again").
  final String? action;
  final VoidCallback? onAction;

  /// Stays until dismissed (a prompt that waits for the person, like installing an update).
  final bool persist;

  Duration get duration =>
      kind == ToastKind.error ? const Duration(seconds: 8) : const Duration(seconds: 5);
}

/// Pop-up messages at the top of the screen, over everything. Swipe one sideways (or tap its
/// close button) to dismiss it; it also goes away by itself after a few seconds. A new toast
/// replaces the one on screen. Errors stay a little longer and carry an alert icon.
///
/// Placed once, in the app's builder; show one with `AppToaster.of(context).error(...)`.
class AppToaster extends StatefulWidget {
  const AppToaster({super.key, required this.child});
  final Widget child;

  static AppToasterState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_ToasterScope>();
    assert(scope != null, 'No AppToaster above this context.');
    return scope!.state;
  }

  @override
  State<AppToaster> createState() => AppToasterState();
}

class AppToasterState extends State<AppToaster> {
  Toast? _toast;
  int _serial = 0;
  Timer? _timer;

  Toast? get current => _toast;

  void show(Toast toast) {
    _timer?.cancel();
    setState(() {
      _toast = toast;
      _serial++;
    });
    if (toast.kind == ToastKind.error) HapticFeedback.mediumImpact();
    if (!toast.persist) _timer = Timer(toast.duration, hide);
  }

  void message(String text, {String? action, VoidCallback? onAction, bool persist = false}) =>
      show(Toast(text, action: action, onAction: onAction, persist: persist));

  void error(String text, {String? action, VoidCallback? onAction}) =>
      show(Toast(text, kind: ToastKind.error, action: action, onAction: onAction));

  void hide() {
    _timer?.cancel();
    if (mounted && _toast != null) setState(() => _toast = null);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final toast = _toast;
    return _ToasterScope(
      state: this,
      child: Stack(
        children: [
          widget.child,
          PositionedDirectional(
            top: 0,
            start: 0,
            end: 0,
            child: SafeArea(
              bottom: false,
              minimum: const EdgeInsets.only(top: 8),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    reverseDuration: const Duration(milliseconds: 160),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0, -0.4),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: toast == null
                        ? const SizedBox.shrink()
                        : Dismissible(
                            key: ValueKey(_serial),
                            direction: DismissDirection.horizontal,
                            onDismissed: (_) => setState(() => _toast = null),
                            child: _ToastCard(toast: toast, onClose: hide),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToasterScope extends InheritedWidget {
  const _ToasterScope({required this.state, required super.child});
  final AppToasterState state;

  @override
  bool updateShouldNotify(_ToasterScope oldWidget) => oldWidget.state != state;
}

class _ToastCard extends StatelessWidget {
  const _ToastCard({required this.toast, required this.onClose});
  final Toast toast;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    final error = toast.kind == ToastKind.error;
    final localizations = MaterialLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Semantics(
        container: true,
        liveRegion: true,
        child: Material(
          color: p.surface,
          elevation: 8,
          shadowColor: Colors.black.withValues(alpha: 0.35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: error ? p.danger.withValues(alpha: 0.55) : p.line),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 4, 4),
            child: Row(
              children: [
                AppIcon(
                  error ? TablerIcon.alert : TablerIcon.check,
                  size: 20,
                  color: error ? p.danger : p.inkSoft,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      toast.message,
                      style: TextStyle(
                        fontFamily: 'Heebo',
                        fontSize: 15,
                        height: 1.4,
                        color: p.ink,
                      ),
                    ),
                  ),
                ),
                if (toast.action != null)
                  TextButton(
                    onPressed: () {
                      onClose();
                      toast.onAction?.call();
                    },
                    style: TextButton.styleFrom(foregroundColor: p.accent),
                    child: Text(toast.action!),
                  ),
                // No tooltip: the toaster sits above the Navigator, so there is no Overlay
                // for one. The icon's semantics label names the button.
                IconButton(
                  onPressed: onClose,
                  icon: AppIcon(
                    TablerIcon.close,
                    size: 18,
                    color: p.inkMuted,
                    semanticLabel: localizations.closeButtonTooltip,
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
