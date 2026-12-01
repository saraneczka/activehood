import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_provider.dart';
import '../domain/place_details.dart';
import '../domain/place_result.dart';

class PlacesRepository {
  PlacesRepository(this._db);

  final SupabaseClient _db;

  /// Obiekty w promieniu. Z filtrem aktywności: obiekty z tą kategorią
  /// albo z pasującymi zajęciami; z poziomem/formą: tylko obiekty z zajęciami.
  Future<List<PlaceResult>> searchNearby({
    required double lat,
    required double lng,
    required int radiusM,
    int? categoryId,
    int? activityTypeId,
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
        'p_activity_type_id': activityTypeId,
        'p_level': level,
        'p_format': format,
      },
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
