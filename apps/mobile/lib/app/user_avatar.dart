import 'package:material_ui/material_ui.dart';

import '../core/image_files.dart';
import 'drawing.dart';
import 'palette.dart';

/// A round avatar: the photo when there is one, otherwise the person's kitchen drawing (a pot,
/// a whisk… in a chef's hat), as on the website. Decorative, because the name is always shown
/// next to it.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.url, this.defaultAvatar, this.size = 64});

  final String name;
  final String? url;

  /// The API's `default_avatar` key; the pot when unknown.
  final String? defaultAvatar;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    final drawing = kitchenAvatars[defaultAvatar] ?? kitchenAvatars['pot']!;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: p.surface2, shape: BoxShape.circle),
        child: url != null && url!.isNotEmpty
            ? SizedBox.expand(child: RecipeImage(url!))
            : DrawingView(drawing, width: size, lineWidth: size < 40 ? 1 : 1.25),
      ),
    );
  }
}
