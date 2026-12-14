import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_icon.dart';
import 'app_links.dart';
import 'floating_nav.dart';

import '../features/activity/activity_repository.dart' show ActivityScope;
import '../features/activity/activity_screen.dart';
import '../features/activity/chat_group.dart';
import '../features/auth/auth_screens.dart';
import '../features/auth/welcome_screen.dart';
import '../features/collections/collections_screen.dart';
import '../features/book/book_editor_screen.dart';
import '../features/book/book_screen.dart' show NewBookRecipeLauncher;
import '../features/cooking/cooking_screen.dart';
import '../features/editor/drafts_screen.dart';
import '../features/editor/editor_screen.dart';
import '../features/home/feed_screen.dart';
import '../features/home/home_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/shopping/shopping_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/recipes/recipe_repository.dart';
import '../features/recipes/recipe_screen.dart';
import '../features/saved/saved_screen.dart';
import '../features/search/search_filters.dart';
import '../features/search/search_screen.dart';
import '../features/profile/edit_profile_screen.dart';
import '../features/settings/change_password_screen.dart';
import '../features/settings/notification_types_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/social/comments_screen.dart';
import '../features/social/user_screen.dart';
import '../l10n/generated/app_localizations.dart';
import 'layout.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    // Launcher shortcuts and home-screen widgets open the app with a whole link
    // (crispai://open/search), and website links (App Links) arrive as https addresses; route by
    // the path and query alone, translating website paths (app_links.dart).
    redirect: (_, state) => inAppLocation(state.uri),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/', builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (_, state) => SearchScreen(
                  initial: SearchFilters.fromQuery(state.uri.queryParametersAll),
                  query: state.uri.queryParameters['q'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/saved',
                builder: (_, state) => SavedScreen(
                  initial: SavedView.values.asNameMap()[state.uri.queryParameters['view']],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen())],
          ),
        ],
      ),
      GoRoute(
        path: '/r/:id',
        builder: (_, state) => RecipeScreen(recipeId: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'comments',
            builder: (_, state) => CommentsScreen(
              recipeId: state.pathParameters['id']!,
              cookedTab: state.uri.queryParameters['tab'] == 'cooked',
            ),
          ),
          GoRoute(
            path: 'cook',
            builder: (_, state) => CookingScreen(
              recipeId: state.pathParameters['id']!,
              servings: double.tryParse(state.uri.queryParameters['servings'] ?? ''),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/activity',
        builder: (_, state) =>
            ActivityScreen(everyone: state.uri.queryParameters['tab'] == 'everyone'),
        routes: [
          GoRoute(
            path: 'info',
            builder: (_, state) => GroupInfoScreen(
              scope: state.extra is ActivityScope
                  ? state.extra! as ActivityScope
                  : ActivityScope.everyone,
            ),
          ),
        ],
      ),
      GoRoute(path: '/notifications', builder: (_, _) => const NotificationsScreen()),
      GoRoute(path: '/shopping', builder: (_, _) => const ShoppingScreen()),
      GoRoute(
        path: '/collections/:id',
        builder: (_, state) => CollectionScreen(id: state.pathParameters['id']!),
      ),
      // The launcher's "new recipe" shortcut.
      GoRoute(path: '/new', builder: (_, _) => const NewBookRecipeLauncher()),
      GoRoute(
        path: '/feed/:kind',
        builder: (_, state) => FeedScreen(
          feed: Feed.values.asNameMap()[state.pathParameters['kind']] ?? Feed.trending,
        ),
      ),
      GoRoute(
        path: '/u/:handle',
        builder: (_, state) => UserScreen(handle: state.pathParameters['handle']!),
      ),
      GoRoute(
        path: '/drafts',
        builder: (_, _) => const DraftsScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, state) => EditorScreen(localId: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/book/:id',
        builder: (_, state) => BookEditorScreen(
          id: state.pathParameters['id']!,
          isNew: state.uri.queryParameters['new'] == '1',
        ),
      ),
      GoRoute(
        path: '/settings',
        builder: (_, _) => const SettingsScreen(),
        routes: [
          GoRoute(path: 'profile', builder: (_, _) => const EditProfileScreen()),
          GoRoute(path: 'password', builder: (_, _) => const ChangePasswordScreen()),
          GoRoute(path: 'notifications', builder: (_, _) => const NotificationTypesScreen()),
        ],
      ),
      GoRoute(path: '/login', builder: (_, _) => const SignInScreen()),
      GoRoute(path: '/register', builder: (_, _) => const SignUpScreen()),
      GoRoute(path: '/forgot-password', builder: (_, _) => const ForgotPasswordScreen()),
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
    ],
  );
});

/// Bottom navigation on phones, a navigation rail on tablets and in landscape.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final destinations = [
      (TablerIcon.home, TablerIcon.homeFilled, t.tabHome),
      (TablerIcon.search, TablerIcon.search, t.tabSearch),
      (TablerIcon.bookmark, TablerIcon.bookmarkFilled, t.tabSaved),
      (TablerIcon.user, TablerIcon.userFilled, t.tabProfile),
    ];
    void go(int index) => shell.goBranch(index, initialLocation: index == shell.currentIndex);

    // Home links switch tabs (search, a category, the profile), so another tab has nothing of
    // its own to pop. Back there returns to Home, and only Home's back leaves the app.
    return PopScope(
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) go(0);
      },
      child: _layout(context, destinations, go),
    );
  }

  Widget _layout(
    BuildContext context,
    List<(TablerIcon, TablerIcon, String)> destinations,
    void Function(int) go,
  ) {
    if (context.windowSize == WindowSize.compact) {
      return Scaffold(
        extendBody: true,
        // The nav bar floats over the page, and the Scaffold reports its height only as
        // padding. A page's floating action button sits above viewPadding, so raise that too,
        // or the button ends up under the bar.
        body: Builder(
          builder: (context) {
            final media = MediaQuery.of(context);
            final bottom = media.padding.bottom > media.viewPadding.bottom
                ? media.padding.bottom
                : media.viewPadding.bottom;
            return MediaQuery(
              data: media.copyWith(viewPadding: media.viewPadding.copyWith(bottom: bottom)),
              child: shell,
            );
          },
        ),
        bottomNavigationBar: FloatingNavBar(
          selectedIndex: shell.currentIndex,
          onSelected: go,
          items: [
            for (final (icon, selected, label) in destinations)
              FloatingNavItem(icon, selected, label),
          ],
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            NavigationRail(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: go,
              labelType: NavigationRailLabelType.all,
              extended: false,
              destinations: [
                for (final (icon, selected, label) in destinations)
                  NavigationRailDestination(
                    icon: AppIcon(icon),
                    selectedIcon: AppIcon(selected),
                    label: Text(label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: shell),
          ],
        ),
      ),
    );
  }
}

/// The in-app location of a link that carries a scheme, such as
/// `crispai://open/saved?view=book` → `/saved?view=book` (a shortcut or a widget) or
/// `https://app.crispai.yeudaby.com/@dana` → `/u/dana` (a website link). Null for a plain
/// location.
String? inAppLocation(Uri uri) {
  if (!uri.hasScheme) return null;
  // Android checked the host (DeepLinks.kt); a path the app can't show opens home.
  if (uri.isScheme('https')) return webLinkLocation(uri) ?? '/';
  final path = uri.path.isEmpty ? '/' : uri.path;
  return uri.hasQuery ? '$path?${uri.query}' : path;
}
