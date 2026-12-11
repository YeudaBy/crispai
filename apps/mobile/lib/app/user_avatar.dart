import 'package:material_ui/material_ui.dart';

import '../core/image_files.dart';
import 'palette.dart';

/// A round avatar: the photo when there is one, otherwise the first letter of the name, as on
/// the website. Decorative, because the name is always shown next to it.
///
/// The default kitchen avatars (chef-hat characters) will slot in here, in place of the letter.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.url, this.size = 64});

  final String name;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    final letter = name.trim().isEmpty ? '' : name.trim().characters.first;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: p.accentSoft, shape: BoxShape.circle),
        child: url != null && url!.isNotEmpty
            ? SizedBox.expand(child: RecipeImage(url!))
            : Text(
                letter,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  color: p.accent,
                  fontSize: size * 0.4,
                  fontWeight: FontWeight.w500,
                  height: 1,
                ),
              ),
      ),
    );
  }
}
