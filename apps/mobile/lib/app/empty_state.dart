import 'package:material_ui/material_ui.dart';

import 'drawing.dart';
import 'palette.dart';

/// What a list shows when it has nothing in it yet: a drawing, a short title, a line of help and
/// sometimes a button. The same pictures and words as the website's empty states.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.art,
    required this.title,
    this.body,
    this.action,
    this.compact = false,
  });

  final EmptyArt art;
  final String title;
  final String? body;
  final Widget? action;

  /// Smaller, for an empty part of a page (comments).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: compact ? 16 : 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          EmptyArtView(art, width: compact ? 112 : 160),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: (compact ? text.titleSmall : text.titleMedium)?.copyWith(
              color: p.ink,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (body != null) ...[
            const SizedBox(height: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Text(
                body!,
                textAlign: TextAlign.center,
                style: TextStyle(color: p.inkMuted),
              ),
            ),
          ],
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}
