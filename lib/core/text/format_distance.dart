/// Odległość do wyświetlenia: „350 m” albo „2,4 km” (polski przecinek).
String formatDistance(double meters) => meters < 1000
    ? '${meters.round()} m'
    : '${(meters / 1000).toStringAsFixed(1).replaceAll('.', ',')} km';
