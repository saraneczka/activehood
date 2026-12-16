import '../../../core/text/format_distance.dart';

/// Jeden wiersz zwracany przez RPC `search_places_nearby`.
class PlaceResult {
  const PlaceResult({
    required this.placeId,
    required this.name,
    required this.address,
    required this.city,
    required this.lat,
    required this.lng,
    required this.phone,
    required this.website,
    required this.classesCount,
    required this.distanceM,
    this.categories = const [],
  });

  final String placeId;
  final String name;
  final String? address;
  final String? city;
  final double lat;
  final double lng;
  final String? phone;
  final String? website;

  /// Liczba aktywnych zajęć spełniających bieżące filtry.
  final int classesCount;

  /// Odległość od wybranej lokalizacji; null, gdy nieznana (np. ulubione
  /// bez ustalonej lokalizacji).
  final double? distanceM;

  /// Kategorie aktywności obiektu (np. „Taniec”), wg kolejności w filtrze.
  final List<String> categories;

  factory PlaceResult.fromMap(Map<String, dynamic> m) => PlaceResult(
    placeId: m['place_id'].toString(),
    name: m['name'] as String? ?? '',
    address: m['address'] as String?,
    city: m['city'] as String?,
    lat: (m['place_lat'] as num).toDouble(),
    lng: (m['place_lng'] as num).toDouble(),
    phone: m['phone'] as String?,
    website: m['website'] as String?,
    classesCount: (m['classes_count'] as num?)?.toInt() ?? 0,
    distanceM: (m['distance_m'] as num?)?.toDouble(),
    categories: [
      for (final c in (m['categories'] as List<dynamic>? ?? const []))
        c as String,
    ],
  );

  bool get hasClasses => classesCount > 0;

  /// „Ulica 1, Miasto” — z tego, co jest dostępne.
  String? get fullAddress {
    final parts = [
      if (address != null && address!.isNotEmpty) address!,
      if (city != null && city!.isNotEmpty) city!,
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }

  String? get distanceLabel =>
      distanceM == null ? null : formatDistance(distanceM!);
}
