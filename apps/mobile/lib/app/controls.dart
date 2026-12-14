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

/// A pill that can be on or off: filter choices, tags. When on it takes the website's soft
/// brand fill and border (`ChipSelect`), and a tick when several can be on, so the state never
/// rests on colour alone.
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
    final p = AppPalette.of(Theme.of(context).brightness);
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
            (multiple && selected ? AppIcon(TablerIcon.tick, size: 16, color: p.accent) : null),
        decoration: ShadDecoration(
          border: ShadBorder.all(
            radius: const BorderRadius.all(Radius.circular(999)),
            color: selected ? p.accent : p.lineStrong,
            width: 1,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

/// A row of two or three exclusive choices drawn as one control, stretched to the width it
/// is given. Like the website's tabs: a sunken track, with the chosen item raised on it.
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
    final p = AppPalette.of(Theme.of(context).brightness);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: p.surface2, borderRadius: BorderRadius.circular(kRadius)),
      child: Row(
        children: [
          for (final (option, label, icon) in options)
            Expanded(
              child: _Segment(
                label: label,
                icon: icon,
                selected: option == value,
                palette: p,
                dark: dark,
                onTap: () {
                  if (option == value) return;
                  AppFeedback.tick();
                  onChanged(option);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.icon,
    required this.selected,
    required this.palette,
    required this.dark,
    required this.onTap,
  });

  final String label;
  final Widget? icon;
  final bool selected;
  final AppPalette palette;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final color = selected ? p.ink : p.inkMuted;
    const radius = BorderRadius.all(Radius.circular(6));
    // The whole slot, margin included, takes the tap: 48 dp tall around a 44 dp pill.
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: selected ? p.surface : p.surface.withValues(alpha: 0),
              borderRadius: radius,
              boxShadow: selected && !dark
                  ? const [BoxShadow(color: Color(0x14000000), blurRadius: 2, offset: Offset(0, 1))]
                  : null,
              border: Border.all(color: selected && dark ? p.line : p.line.withValues(alpha: 0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  IconTheme.merge(
                    data: IconThemeData(color: color, size: 18),
                    child: icon!,
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.2,
                    ),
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
    this.leading,
  });

  final String label;

  /// A small picture between the box and the label (an ingredient's drawing).
  final Widget? leading;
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
                if (leading != null) ...[leading!, const SizedBox(width: 10)],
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
