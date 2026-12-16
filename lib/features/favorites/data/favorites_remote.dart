import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_provider.dart';

/// Ulubione zalogowanego użytkownika w bazie (tabela favorite_places;
/// RLS: tylko własne wiersze, user_id uzupełnia baza).
class FavoritesRemote {
  FavoritesRemote(this._db);

  final SupabaseClient _db;

  Future<Set<String>> fetch() async {
    final rows = await _db.from('favorite_places').select('place_id');
    return {for (final r in rows) r['place_id'] as String};
  }

  Future<void> add(Iterable<String> placeIds) async {
    if (placeIds.isEmpty) return;
    await _db
        .from('favorite_places')
        .upsert(
          [
            for (final id in placeIds) {'place_id': id},
          ],
          onConflict: 'user_id,place_id',
          ignoreDuplicates: true,
        );
  }

  Future<void> remove(String placeId) =>
      _db.from('favorite_places').delete().eq('place_id', placeId);
}

final favoritesRemoteProvider = Provider<FavoritesRemote>(
  (ref) => FavoritesRemote(ref.watch(supabaseClientProvider)),
);
