import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../l10n/generated/app_localizations.dart';
import 'app_icon.dart';
import 'feedback.dart';
import 'palette.dart';
import 'theme.dart';

/// Small wrappers around shadcn_ui that keep Android's 48 dp touch targets and screen-reader
/// labels. Screens use these (and plain `ShadButton`s) rather than Material controls.

/// Grows the touch area of a smaller control to 48 × 48 dp without changing how it looks.
/// Taps around the control count as taps on it, and screen readers see one 48 dp element.
class TapTarget extends StatelessWidget {
  const TapTarget({super.key, required this.onTap, required this.child});
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: kControlHeight, minHeight: kControlHeight),
        child: Center(widthFactor: 1, heightFactor: 1, child: child),
      ),
    ),
  );
}

/// A pill that can be on or off: filter choices, tags. Filled with ink when on.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.leading,
    this.multiple = false,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final Widget? leading;

  /// One of several choices that can be on together: shows a tick when on.
  final bool multiple;

  @override
  Widget build(BuildContext context) {
    void toggle(bool on) {
      AppFeedback.tick();
      onSelected?.call(on);
    }

    return TapTarget(
      onTap: onSelected == null ? null : () => toggle(!selected),
      child: ShadToggle.outline(
        value: selected,
        onChanged: onSelected == null ? null : toggle,
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        leading:
            leading ??
            (multiple && selected
                ? AppIcon(
                    TablerIcon.tick,
                    size: 16,
                    color: AppPalette.of(Theme.of(context).brightness).bg,
                  )
                : null),
        decoration: ShadDecoration(
          border: ShadBorder.all(
            radius: const BorderRadius.all(Radius.circular(999)),
            color: AppPalette.of(Theme.of(context).brightness).lineStrong,
            width: 1,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

/// A row of two or three exclusive choices drawn as one control (shadcn's toggle group),
/// stretched to the width it is given.
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final T value;
  final List<(T, String, Widget?)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // The outer edges of the first and last item each keep 2 px for the focus ring, on
        // top of the width given here, so leave those 4 px out to fill the row exactly.
        final width = constraints.hasBoundedWidth
            ? (constraints.maxWidth - 4) / options.length
            : null;
        return ShadToggleGroup<T>(
          // Rebuilt when the value changes from outside (a reset).
          key: ValueKey(value),
          initialValue: value,
          allowDeselection: false,
          variant: ShadToggleVariant.outline,
          onChanged: (selected) {
            if (selected == null || selected == value) return;
            AppFeedback.tick();
            onChanged(selected);
          },
          items: [
            for (final (option, label, icon) in options)
              ShadToggleGroupItem<T>(
                value: option,
                width: width,
                leading: icon,
                child: Flexible(child: Text(label, overflow: TextOverflow.ellipsis, maxLines: 1)),
              ),
          ],
        );
      },
    );
  }
}

/// A checkbox with its label; the whole row is the touch target.
class AppCheckRow extends StatelessWidget {
  const AppCheckRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.textDirection,
    this.strikeWhenChecked = false,
  });

  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final TextDirection? textDirection;

  /// Crosses the label out once checked (ingredients you already added).
  final bool strikeWhenChecked;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    final done = strikeWhenChecked && value;
    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null
            ? null
            : () {
                AppFeedback.tick();
                onChanged!(!value);
              },
        borderRadius: BorderRadius.circular(kRadius),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kControlHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Row(
              children: [
                ExcludeFocus(
                  child: AppCheckBox(value: value, onChanged: onChanged),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        textDirection: textDirection,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.45,
                          color: done ? p.inkMuted : p.ink,
                          decoration: done ? TextDecoration.lineThrough : null,
                          decorationColor: p.inkMuted,
                        ),
                      ),
                      if (subtitle != null)
                        Text(subtitle!, style: TextStyle(fontSize: 13, color: p.inkMuted)),
                    ],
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

/// The app's tick box, like the website's: a hairline square on the page colour that fills with
/// the accent and a white tick once checked.
class AppCheckBox extends StatelessWidget {
  const AppCheckBox({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    return ShadCheckbox(
      value: value,
      onChanged: onChanged,
      size: 20,
      padding: EdgeInsets.zero,
      color: p.accent,
      uncheckedColor: p.surface,
      decoration: ShadDecoration(
        border: ShadBorder.all(
          width: 1.5,
          color: value ? p.accent : p.lineStrong,
          radius: const BorderRadius.all(Radius.circular(5)),
        ),
      ),
      icon: AppIcon(TablerIcon.tick, size: 14, color: p.accentInk),
    );
  }
}

/// Asks before something that can't be undone. Returns true when confirmed.
Future<bool> confirmAction(
  BuildContext context, {
  String? title,
  required String message,
  required String confirm,
  bool destructive = false,
}) async {
  final t = AppLocalizations.of(context);
  final result = await showShadDialog<bool>(
    context: context,
    builder: (context) => ShadDialog.alert(
      title: title == null ? null : Text(title),
      description: Text(message),
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(t.cancel),
        ),
        if (destructive)
          ShadButton.destructive(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirm),
          )
        else
          ShadButton(onPressed: () => Navigator.of(context).pop(true), child: Text(confirm)),
      ],
    ),
  );
  return result ?? false;
}

/// A small spinner for buttons that are working.
class ButtonSpinner extends StatelessWidget {
  const ButtonSpinner({super.key, this.color, this.semanticsLabel});
  final Color? color;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 18,
    child: CircularProgressIndicator(
      strokeWidth: 2,
      color: color ?? DefaultTextStyle.of(context).style.color,
      semanticsLabel: semanticsLabel,
    ),
  );
}

/// An inline text link in the accent colour. Wraps like text (a button's label can't), and
/// keeps a 48 dp tap area.
class AppLink extends StatelessWidget {
  const AppLink({super.key, required this.label, required this.onTap, this.textAlign});
  final String label;
  final VoidCallback onTap;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    return Semantics(
      link: true,
      onTap: onTap,
      child: TapTarget(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Text(
            label,
            textAlign: textAlign ?? TextAlign.center,
            style: TextStyle(
              fontFamily: 'Heebo',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.4,
              color: p.accent,
              decoration: TextDecoration.underline,
              decorationColor: p.accent.withValues(alpha: 0.4),
            ),
          ),
        ),
      ),
    );
  }
}
