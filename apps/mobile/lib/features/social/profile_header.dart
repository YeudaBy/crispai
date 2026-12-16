import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../app/app_icon.dart';
import '../../app/palette.dart';
import '../../app/toasts.dart';
import '../../app/user_avatar.dart';
import '../../core/config.dart';
import '../../core/web_links.dart';
import '../../l10n/generated/app_localizations.dart';
import '../recipes/domain.dart';
import 'comments_screen.dart' show textDirectionOf;
import 'social_repository.dart';

/// The top of a profile's sheet, the same on someone else's page and on your own: the avatar
/// riding the sheet's edge, the name, the bio, their links and when they joined, a row of
/// [actions], then the three counts in a card. Mirrors the website's profile header
/// (docs/design.md, "Profile").
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.author,
    required this.recipeCount,
    required this.followerCount,
    this.followingCount,
    this.verified = false,
    this.chef = false,
    this.followsYou = false,
    this.bio,
    this.links = const [],
    this.joined,
    required this.actions,
  });

  final Author author;
  final int recipeCount;
  final int followerCount;

  /// Left out when it isn't known yet.
  final int? followingCount;
  final bool verified;

  /// The badge is the chef one; screen readers name it.
  final bool chef;
  final bool followsYou;
  final String? bio;
  final List<ProfileLink> links;
  final DateTime? joined;
  final Widget actions;

  /// How big the avatar is, and how much of it rises above the sheet.
  static const avatarSize = 92.0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final hasBio = bio != null && bio!.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Half the avatar sits above the sheet's top edge, over the photo.
          Align(
            alignment: AlignmentDirectional.bottomStart,
            heightFactor: 0.52,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: p.bg, width: 4),
                boxShadow: const [
                  BoxShadow(color: Color(0x1F000000), blurRadius: 12, offset: Offset(0, 4)),
                ],
              ),
              child: UserAvatar(
                name: author.displayName,
                url: author.avatarUrl,
                defaultAvatar: author.defaultAvatar,
                size: avatarSize,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Flexible(
                child: Text(
                  author.displayName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (verified) ...[
                const SizedBox(width: 6),
                AppIcon(
                  TablerIcon.verified,
                  size: 22,
                  color: p.accent,
                  semanticLabel: chef ? t.verifiedChef : t.verifiedCreator,
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '@${author.handle}',
                textDirection: TextDirection.ltr,
                style: TextStyle(color: p.inkMuted),
              ),
              if (followsYou)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.surface2,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    child: Text(t.followsYou, style: TextStyle(fontSize: 12, color: p.inkSoft)),
                  ),
                ),
            ],
          ),
          if (hasBio) ...[
            const SizedBox(height: 12),
            Text(
              bio!,
              textDirection: textDirectionOf(bio!),
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.45),
            ),
          ],
          if (links.isNotEmpty || joined != null) ...[
            const SizedBox(height: 4),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final link in links) _LinkButton(link: link),
                if (joined != null)
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: links.isEmpty ? 0 : 8,
                      top: links.isEmpty ? 8 : 0,
                    ),
                    child: Text(
                      t.joinedSince(DateFormat.yMMMM('he').format(joined!.toLocal())),
                      style: TextStyle(fontSize: 13, color: p.inkMuted),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          actions,
          const SizedBox(height: 16),
          _Stats(
            recipeCount: recipeCount,
            followerCount: followerCount,
            followingCount: followingCount,
          ),
        ],
      ),
    );
  }
}

/// The three counts side by side in a quiet card, each with its icon, split by hairlines.
class _Stats extends StatelessWidget {
  const _Stats({required this.recipeCount, required this.followerCount, this.followingCount});
  final int recipeCount;
  final int followerCount;
  final int? followingCount;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final count = NumberFormat.compact(locale: 'he');
    Widget stat(TablerIcon icon, int value, String label, String spoken) => Expanded(
      child: Semantics(
        label: spoken,
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(icon, size: 18, color: p.accent),
              const SizedBox(height: 4),
              Text(
                count.format(value),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: p.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(label, style: TextStyle(fontSize: 13, color: p.inkMuted)),
            ],
          ),
        ),
      ),
    );
    final divider = SizedBox(height: 48, child: VerticalDivider(width: 1, color: p.line));
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.line),
      ),
      child: Row(
        children: [
          stat(TablerIcon.soup, recipeCount, t.statRecipes, t.recipesCount(recipeCount)),
          divider,
          stat(TablerIcon.people, followerCount, t.statFollowers, t.followersCount(followerCount)),
          if (followingCount != null) ...[
            divider,
            stat(
              TablerIcon.user,
              followingCount!,
              t.statFollowing,
              t.followingCount(followingCount!),
            ),
          ],
        ],
      ),
    );
  }
}

/// One of their links as a quiet round icon. It opens in the browser, or is copied when there
/// is no browser to take it.
class _LinkButton extends ConsumerWidget {
  const _LinkButton({required this.link});
  final ProfileLink link;

  static const _icons = {
    'instagram': TablerIcon.instagram,
    'tiktok': TablerIcon.tiktok,
    'youtube': TablerIcon.youtube,
    'facebook': TablerIcon.facebook,
    'x': TablerIcon.x,
  };

  static const _names = {
    'instagram': 'Instagram',
    'tiktok': 'TikTok',
    'youtube': 'YouTube',
    'facebook': 'Facebook',
    'x': 'X',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final name = _names[link.label] ?? t.linkWebsite;
    return IconButton(
      tooltip: name,
      style: IconButton.styleFrom(minimumSize: const Size.square(48)),
      onPressed: () async {
        final toaster = AppToaster.of(context);
        final opened = await ref.read(webLinksProvider).openUrl(link.url);
        if (opened) return;
        await Clipboard.setData(ClipboardData(text: link.url));
        toaster.message(t.openLinkFailed);
      },
      icon: AppIcon(
        _icons[link.label] ?? TablerIcon.website,
        size: 22,
        color: p.inkSoft,
        semanticLabel: '$name: ${link.url}',
      ),
    );
  }
}

/// A round outlined button for the profile's action row (share, ⋯).
class ProfileRoundButton extends StatelessWidget {
  const ProfileRoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final TablerIcon icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(48),
        shape: CircleBorder(side: BorderSide(color: p.lineStrong)),
      ),
      icon: AppIcon(icon, size: 20, color: p.ink, semanticLabel: label),
    );
  }
}

/// Shares a profile's web address through the share sheet, or copies it.
Future<void> shareProfile(BuildContext context, WidgetRef ref, Author author) async {
  final t = AppLocalizations.of(context);
  final toaster = AppToaster.of(context);
  final url = '${AppConfig.webBaseUrl}/@${author.handle}';
  final shared = await ref
      .read(webLinksProvider)
      .share(t.profileShareText(author.displayName, url));
  if (shared) return;
  await Clipboard.setData(ClipboardData(text: url));
  toaster.message(t.linkCopied);
}
