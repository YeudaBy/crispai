import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../app/app_icon.dart';
import '../../app/palette.dart';
import '../../app/toasts.dart';
import '../../app/user_avatar.dart';
import '../../core/config.dart';
import '../../core/image_files.dart';
import '../../core/web_links.dart';
import '../../l10n/generated/app_localizations.dart';
import '../recipes/domain.dart';
import 'comments_screen.dart' show textDirectionOf;
import 'social_repository.dart';

/// The top of a profile, the same on someone else's page and on your own: the avatar beside
/// the name, the three counts, the bio, their links and when they joined, then a row of
/// [actions]. Mirrors the website's profile header (docs/design.md, "Profile").
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.author,
    required this.recipeCount,
    required this.followerCount,
    this.followingCount,
    this.verified = false,
    this.followsYou = false,
    this.bio,
    this.links = const [],
    this.joined,
    this.bannerUrl,
    required this.actions,
  });

  final Author author;
  final int recipeCount;
  final int followerCount;

  /// Left out when it isn't known yet.
  final int? followingCount;
  final bool verified;
  final bool followsYou;
  final String? bio;
  final List<ProfileLink> links;
  final DateTime? joined;

  /// The wide photo across the top, when they have one. The avatar then sits on its edge.
  final String? bannerUrl;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final count = NumberFormat.compact(locale: 'he');
    Widget stat(int value, String label, String spoken) => Semantics(
      label: spoken,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            count.format(value),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: p.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(label, style: TextStyle(fontSize: 13, color: p.inkMuted)),
        ],
      ),
    );
    final hasBio = bio != null && bio!.trim().isNotEmpty;
    final hasBanner = bannerUrl != null && bannerUrl!.isNotEmpty;
    Widget avatar(double size) => UserAvatar(
      name: author.displayName,
      url: author.avatarUrl,
      defaultAvatar: author.defaultAvatar,
      size: size,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasBanner)
            Stack(
              clipBehavior: Clip.none,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 48),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AspectRatio(
                      aspectRatio: 3,
                      child: ColoredBox(
                        color: p.surface2,
                        child: RecipeImage(bannerUrl!, semanticLabel: t.bannerAlt),
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 12,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: theme.scaffoldBackgroundColor, width: 4),
                    ),
                    child: avatar(88),
                  ),
                ),
              ],
            ),
          if (hasBanner) const SizedBox(height: 12),
          Row(
            children: [
              if (!hasBanner) ...[avatar(80), const SizedBox(width: 20)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            author.displayName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (verified) ...[
                          const SizedBox(width: 6),
                          AppIcon(
                            TablerIcon.verified,
                            size: 22,
                            color: p.accent,
                            semanticLabel: t.verifiedCreator,
                          ),
                        ],
                      ],
                    ),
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
                              child: Text(
                                t.followsYou,
                                style: TextStyle(fontSize: 12, color: p.inkSoft),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 24,
                      runSpacing: 8,
                      children: [
                        stat(recipeCount, t.statRecipes, t.recipesCount(recipeCount)),
                        stat(followerCount, t.statFollowers, t.followersCount(followerCount)),
                        if (followingCount != null)
                          stat(followingCount!, t.statFollowing, t.followingCount(followingCount!)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (hasBio) ...[
            const SizedBox(height: 16),
            Text(
              bio!,
              textDirection: textDirectionOf(bio!),
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.45),
            ),
          ],
          if (links.isNotEmpty || joined != null) ...[
            const SizedBox(height: 8),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final link in links) _LinkButton(link: link),
                if (joined != null)
                  Padding(
                    padding: EdgeInsetsDirectional.only(start: links.isEmpty ? 0 : 8),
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
