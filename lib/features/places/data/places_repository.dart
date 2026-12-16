import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_provider.dart';
import '../domain/place_details.dart';
import '../domain/place_result.dart';

class PlacesRepository {
  PlacesRepository(this._db);

  final SupabaseClient _db;

  /// Obiekty w promieniu. Z filtrem aktywności: obiekty z tą kategorią
  /// albo z zajęciami któregoś z wybranych rodzajów; z poziomem/formą:
  /// tylko obiekty z pasującymi zajęciami.
  Future<List<PlaceResult>> searchNearby({
    required double lat,
    required double lng,
    required int radiusM,
    int? categoryId,
    Set<int> activityTypeIds = const {},
    String? level,
    String? format,
  }) async {
    final rows = await _db.rpc(
      'search_places_nearby',
      params: {
        'lat': lat,
        'lng': lng,
        'radius_m': radiusM,
        'p_category_id': categoryId,
        'p_level': level,
        'p_format': format,
        // tylko gdy wybrano rodzaje — bez nich działa też starsza wersja RPC
        if (activityTypeIds.isNotEmpty)
          'p_activity_type_ids': activityTypeIds.toList()..sort(),
      },
    ) as List<dynamic>;
    return rows
        .map((r) => PlaceResult.fromMap(r as Map<String, dynamic>))
        .toList();
  }

  /// Obiekty po identyfikatorach (ekran „Ulubione”); odległość od
  /// [lat]/[lng], gdy podane. Ukrytych obiektów baza nie zwraca.
  Future<List<PlaceResult>> byIds(
    Set<String> ids, {
    double? lat,
    double? lng,
  }) async {
    final rows = await _db.rpc(
      'get_places_by_ids',
      params: {'p_ids': ids.toList(), 'lat': lat, 'lng': lng},
    ) as List<dynamic>;
    return rows
        .map((r) => PlaceResult.fromMap(r as Map<String, dynamic>))
        .toList();
  }

  /// Karta obiektu z pełną ofertą zajęć; `null`, gdy obiekt nie istnieje.
  Future<PlaceDetails?> details(String placeId) async {
    final row = await _db.rpc(
      'get_place_details',
      params: {'p_place_id': placeId},
    );
    return row == null
        ? null
        : PlaceDetails.fromMap(row as Map<String, dynamic>);
  }
}

final placesRepositoryProvider = Provider<PlacesRepository>(
  (ref) => PlacesRepository(ref.watch(supabaseClientProvider)),
);
