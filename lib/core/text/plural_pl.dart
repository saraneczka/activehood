/// Polska odmiana po liczebniku: 1 [one], 2–4 [few] (poza 12–14), reszta [many].
/// Przykład: `pluralPl(5, 'obiekt', 'obiekty', 'obiektów')` → `obiektów`.
String pluralPl(int n, String one, String few, String many) {
  if (n == 1) return one;
  final d = n % 10, dd = n % 100;
  if (d >= 2 && d <= 4 && (dd < 12 || dd > 14)) return few;
  return many;
}

/// „zajęcia” to rzeczownik bez liczby pojedynczej: 1/2 zajęcia, 5 zajęć.
String classesCountLabel(int n) =>
    '$n ${pluralPl(n, 'zajęcia', 'zajęcia', 'zajęć')}';

/// „1 rodzaj”, „3 rodzaje”, „14 rodzajów”, „22 rodzaje”.
String typesCountLabel(int n) =>
    '$n ${pluralPl(n, 'rodzaj', 'rodzaje', 'rodzajów')}';
