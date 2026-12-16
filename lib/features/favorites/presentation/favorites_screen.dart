import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/user_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand.dart';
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

    return TabPage(
      title: 'Ulubione',
      child: Column(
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
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: BrandCard(
        onTap: () => context.go(AppRoutes.account),
        child: const Row(
          children: [
            IconTile(Icons.sync, size: 44),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ulubione są zapisane na tym telefonie',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Zaloguj się, żeby mieć je na wszystkich swoich '
                    'urządzeniach.',
                    style: TextStyle(fontSize: 13, color: AppColors.text2),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.text2),
          ],
        ),
      ),
    );
  }
}
