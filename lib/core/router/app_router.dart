import 'package:go_router/go_router.dart';

import '../../features/places/domain/place_result.dart';
import '../../features/places/presentation/place_details_screen.dart';
import '../../features/search/presentation/search_screen.dart';

abstract final class AppRoutes {
  static const search = '/';

  /// Karta obiektu; `extra` (opcjonalnie): [PlaceResult] z listy/mapy.
  static String place(String id) => '/place/$id';
}

/// Nowa instancja routera (osobna w każdym teście widgetów).
GoRouter createRouter() => GoRouter(
  initialLocation: AppRoutes.search,
  routes: [
    GoRoute(
      path: AppRoutes.search,
      builder: (context, state) => const SearchScreen(),
      routes: [
        GoRoute(
          path: 'place/:id',
          builder: (context, state) => PlaceDetailsScreen(
            placeId: state.pathParameters['id']!,
            preview: state.extra is PlaceResult
                ? state.extra! as PlaceResult
                : null,
          ),
        ),
      ],
    ),
  ],
);

final appRouter = createRouter();
