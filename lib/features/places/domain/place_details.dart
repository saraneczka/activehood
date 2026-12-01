/// Pełne dane obiektu z RPC `get_place_details` — ekran karty obiektu.
class PlaceDetails {
  const PlaceDetails({
    required this.placeId,
    required this.name,
    required this.description,
    required this.address,
    required this.city,
    required this.lat,
    required this.lng,
    required this.phone,
    required this.website,
    required this.source,
    required this.categories,
    required this.classes,
  });

  final String placeId;
  final String name;
  final String? description;
  final String? address;
  final String? city;
  final double lat;
  final double lng;
  final String? phone;
  final String? website;

  /// Skąd pochodzą dane: `osm`, `manual`, później `owner`.
  final String? source;
  final List<String> categories;

  /// Aktywne zajęcia, wg kategorii i tytułu.
  final List<PlaceClass> classes;

  factory PlaceDetails.fromMap(Map<String, dynamic> m) => PlaceDetails(
    placeId: m['place_id'].toString(),
    name: m['name'] as String? ?? '',
    description: m['description'] as String?,
    address: m['address'] as String?,
    city: m['city'] as String?,
    lat: (m['place_lat'] as num).toDouble(),
    lng: (m['place_lng'] as num).toDouble(),
    phone: m['phone'] as String?,
    website: m['website'] as String?,
    source: m['source'] as String?,
    categories: [
      for (final c in (m['categories'] as List<dynamic>? ?? const []))
        c as String,
    ],
    classes: [
      for (final c in (m['classes'] as List<dynamic>? ?? const []))
        PlaceClass.fromMap(c as Map<String, dynamic>),
    ],
  );

  String get displayName => name.isEmpty ? 'Obiekt sportowy' : name;

  String? get fullAddress {
    final parts = [
      if (address != null && address!.isNotEmpty) address!,
      if (city != null && city!.isNotEmpty) city!,
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }

  bool get isFromOsm => source == 'osm';
}

/// Jedne zajęcia w ofercie obiektu.
class PlaceClass {
  const PlaceClass({
    required this.classId,
    required this.title,
    required this.description,
    required this.activity,
    required this.category,
    required this.level,
    required this.format,
    required this.pricePln,
    required this.scheduleNote,
    this.source,
    this.sourceUrl,
    this.checkedAt,
  });

  final String classId;
  final String title;
  final String? description;
  final String activity;
  final String category;
  final String level;
  final String format;
  final num? pricePln;
  final String? scheduleNote;

  /// `web` — zebrane ze strony www obiektu ([sourceUrl], [checkedAt]).
  final String? source;
  final String? sourceUrl;
  final DateTime? checkedAt;

  bool get isFromWeb => source == 'web';

  factory PlaceClass.fromMap(Map<String, dynamic> m) => PlaceClass(
    classId: m['class_id'].toString(),
    title: m['title'] as String? ?? '',
    description: m['description'] as String?,
    activity: m['activity'] as String? ?? '',
    category: m['category'] as String? ?? '',
    level: m['level'] as String? ?? '',
    format: m['format'] as String? ?? '',
    pricePln: m['price_pln'] as num?,
    scheduleNote: m['schedule_note'] as String?,
    source: m['source'] as String?,
    sourceUrl: m['source_url'] as String?,
    checkedAt: DateTime.tryParse(m['checked_at'] as String? ?? ''),
  );

  /// „40 zł”, „40,50 zł”.
  String? get priceLabel {
    final p = pricePln;
    if (p == null) return null;
    final s = p == p.roundToDouble()
        ? p.round().toString()
        : p.toStringAsFixed(2).replaceAll('.', ',');
    return '$s zł';
  }
}
