import 'package:activehood/core/text/plural_pl.dart';
import 'package:activehood/core/utils/external_links.dart';
import 'package:activehood/features/places/domain/place_details.dart';
import 'package:activehood/features/places/domain/place_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pluralPl', () {
    String f(int n) => pluralPl(n, 'obiekt', 'obiekty', 'obiektów');
    expect(f(1), 'obiekt');
    expect(f(3), 'obiekty');
    expect(f(5), 'obiektów');
    expect(f(12), 'obiektów');
    expect(f(22), 'obiekty');
    expect(classesCountLabel(5), '5 zajęć');
    expect(classesCountLabel(2), '2 zajęcia');
  });

  test('PlaceResult.fromMap', () {
    final p = PlaceResult.fromMap({
      'place_id': 'abc',
      'name': 'Basen',
      'address': 'Wolna 1',
      'city': 'Bytom',
      'place_lat': 50.3,
      'place_lng': 18.9,
      'phone': null,
      'website': null,
      'classes_count': 0,
      'distance_m': 1520.0,
    });
    expect(p.hasClasses, isFalse);
    expect(p.fullAddress, 'Wolna 1, Bytom');
    expect(p.distanceLabel, '1.5 km');
    expect(p.categories, isEmpty);
  });

  test('PlaceResult.fromMap: kategorie', () {
    final p = PlaceResult.fromMap({
      'place_id': 'x',
      'name': 'Szkoła Tańca',
      'place_lat': 50.0,
      'place_lng': 19.0,
      'classes_count': 0,
      'distance_m': 10,
      'categories': ['Fitness', 'Taniec'],
    });
    expect(p.categories, ['Fitness', 'Taniec']);
  });

  test('linki zewnętrzne', () {
    expect(websiteUri('example.pl').toString(), 'https://example.pl');
    expect(websiteUri('  '), isNull);
    expect(
      phoneUri('+48 32 123 45 67; 600 100 200').toString(),
      'tel:+48321234567',
    );
  });

  test('PlaceDetails.fromMap i cena', () {
    final d = PlaceDetails.fromMap({
      'place_id': 'p',
      'name': '',
      'place_lat': 50.0,
      'place_lng': 19.0,
      'source': 'manual',
      'classes': [
        {'class_id': 'c', 'title': 'Salsa', 'price_pln': 45.5},
        {
          'class_id': 'd',
          'title': 'Zumba',
          'price_pln': 30,
          'source': 'web',
          'source_url': 'https://studio.pl/zajecia',
          'checked_at': '2026-12-01',
        },
      ],
    });
    expect(d.displayName, 'Obiekt sportowy');
    expect(d.isFromOsm, isFalse);
    expect(d.categories, isEmpty);
    expect(d.classes.map((c) => c.priceLabel), ['45,50 zł', '30 zł']);
    expect(d.classes.first.isFromWeb, isFalse);
    expect(d.classes.last.isFromWeb, isTrue);
    expect(d.classes.last.checkedAt, DateTime(2026, 12, 1));
  });
}
