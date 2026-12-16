import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/user_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/status_message.dart';
import '../../auth/application/auth_providers.dart';
import '../../places/presentation/place_tile.dart';
import '../application/favorites_providers.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = ref.watch(favoritePlacesProvider);
    final loggedIn = ref.watch(authUserProvider).value != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Ulubione')),
      body: Column(
        children: [
          if (!loggedIn) const _SyncHint(),
          Expanded(
            child: places.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) {
                final err = UserError.from(e);
                return StatusMessage(
                  icon: err.icon,
                  title: err.title,
                  message: err.message,
                  actions: [
                    FilledButton(
                      onPressed: () => ref.invalidate(favoritePlacesProvider),
                      child: const Text('Spróbuj ponownie'),
                    ),
                  ],
                );
              },
              data: (list) => list.isEmpty
                  ? const StatusMessage(
                      icon: Icons.favorite_border,
                      title: 'Nie masz jeszcze ulubionych',
                      message:
                          'Dotknij serduszka na karcie obiektu, '
                          'żeby mieć go zawsze pod ręką.',
                    )
                  : ListView.separated(
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (_, i) => PlaceTile(list[i]),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Zachęta do logowania: ulubione na wszystkich urządzeniach.
class _SyncHint extends StatelessWidget {
  const _SyncHint();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card.filled(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      color: scheme.secondaryContainer,
      child: ListTile(
        leading: Icon(Icons.sync, color: scheme.onSecondaryContainer),
        title: const Text('Ulubione są zapisane na tym telefonie'),
        subtitle: const Text(
          'Zaloguj się, żeby mieć je na wszystkich swoich urządzeniach.',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.go(AppRoutes.account),
      ),
    );
  }
}
