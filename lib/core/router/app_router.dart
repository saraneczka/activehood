import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/account_screen.dart';
import '../../features/favorites/application/favorites_providers.dart';
import '../../features/favorites/presentation/favorites_screen.dart';
import '../../features/places/domain/place_result.dart';
import '../../features/places/presentation/place_details_screen.dart';
import '../../features/search/presentation/search_screen.dart';

abstract final class AppRoutes {
  static const search = '/';
  static const favorites = '/favorites';
  static const account = '/account';

  /// Karta obiektu (na całym ekranie, nad zakładkami);
  /// `extra` (opcjonalnie): [PlaceResult] z listy/mapy.
  static String place(String id) => '/place/$id';
}

/// Nowa instancja routera (osobna w każdym teście widgetów).
///
/// Zakładki (Szukaj / Ulubione / Konto) zachowują swój stan przy
/// przełączaniu (StatefulShellRoute.indexedStack).
GoRouter createRouter() {
  final rootKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: AppRoutes.search,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _TabsScaffold(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.search,
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.favorites,
                builder: (context, state) => const FavoritesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.account,
                builder: (context, state) => const AccountScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/place/:id',
        builder: (context, state) => PlaceDetailsScreen(
          placeId: state.pathParameters['id']!,
          preview: state.extra is PlaceResult
              ? state.extra! as PlaceResult
              : null,
        ),
      ),
    ],
  );
}

class _TabsScaffold extends ConsumerWidget {
  const _TabsScaffold({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Ulubione zawsze aktywne (pasek jest zawsze widoczny): po zalogowaniu
    // łączą się z kontem od razu, nie dopiero po wejściu na inną zakładkę
    // (Riverpod wstrzymuje providery używane tylko przez ukryte ekrany).
    ref.watch(favoritesProvider);
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        // ponowne dotknięcie aktywnej zakładki wraca do jej początku
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Szukaj'),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Ulubione',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Konto',
          ),
        ],
      ),
    );
  }
}

final appRouter = createRouter();
