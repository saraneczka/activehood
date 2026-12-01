import 'package:activehood/core/text/plural_pl.dart';
import 'package:activehood/core/utils/external_links.dart';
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
}
