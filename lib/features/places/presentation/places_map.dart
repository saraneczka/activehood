import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/errors/user_error.dart';
import '../../../core/text/plural_pl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/external_links.dart';
import '../../location/domain/user_location.dart';
import '../../search/application/search_providers.dart';
import '../application/places_providers.dart';
import '../domain/place_result.dart';
import 'place_sheet.dart';

/// Mapa obiektów w promieniu wokół wybranej lokalizacji.
class PlacesMap extends ConsumerWidget {
  const PlacesMap({super.key, required this.location});

  final UserLocation location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final radiusKm = ref.watch(searchFiltersProvider.select((f) => f.radiusKm));
    final results = ref.watch(placesResultsProvider);
    final places = results.value ?? const <PlaceResult>[];
    final center = LatLng(location.lat, location.lng);
    final radiusM = radiusKm * 1000.0;
    final scheme = Theme.of(context).colorScheme;

    final withClasses = places.where((p) => p.hasClasses).toList();
    final withoutClasses = places.where((p) => !p.hasClasses).toList();

    return Stack(
      children: [
        FlutterMap(
          // Nowa lokalizacja lub promień → mapa od nowa, dopasowana do okręgu.
          key: ValueKey((location.lat, location.lng, radiusKm)),
          options: MapOptions(
            initialCameraFit: CameraFit.bounds(
              bounds: _circleBounds(center, radiusM),
              padding: const EdgeInsets.all(24),
            ),
            minZoom: 5,
            maxZoom: 19,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'pl.activehood.app',
              maxNativeZoom: 19,
            ),
            CircleLayer(
              circles: [
                CircleMarker(
                  point: center,
                  radius: radiusM,
                  useRadiusInMeter: true,
                  color: scheme.primary.withValues(alpha: 0.06),
                  borderColor: scheme.primary.withValues(alpha: 0.5),
                  borderStrokeWidth: 1.5,
                ),
              ],
            ),
            // Obiekty bez zajęć grupowane w kółka z liczbą; klik przybliża.
            MarkerClusterLayerWidget(
              options: MarkerClusterLayerOptions(
                markers: [
                  for (final p in withoutClasses) _dotMarker(context, p),
                ],
                maxClusterRadius: 60,
                disableClusteringAtZoom: 17,
                centerMarkerOnClick: false,
                showPolygon: false,
                padding: const EdgeInsets.all(48),
                computeSize: (m) => Size.square(_clusterSize(m.length)),
                builder: (context, markers) => _ClusterBubble(markers.length),
              ),
            ),
            // Obiekty z zajęciami i pozycja użytkownika — zawsze widoczne, na wierzchu.
            MarkerLayer(
              markers: [
                if (location.source == LocationSource.gps)
                  Marker(
                    point: center,
                    width: 22,
                    height: 22,
                    child: _UserDot(color: scheme.tertiary),
                  ),
                for (final p in withClasses) _pinMarker(context, p, scheme),
              ],
            ),
            SimpleAttributionWidget(
              source: const Text('OpenStreetMap contributors'),
              onTap: () => openExternal(
                Uri.parse('https://www.openstreetmap.org/copyright'),
              ),
            ),
          ],
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: results.isLoading
              ? const LinearProgressIndicator()
              : const SizedBox.shrink(),
        ),
        Positioned(
          top: 12,
          left: 12,
          right: 12,
          child: Align(
            alignment: Alignment.topLeft,
            child: results.hasError && !results.isLoading
                ? _ErrorBanner(
                    error: UserError.from(results.error!),
                    onRetry: () => ref.invalidate(placesResultsProvider),
                  )
                : results.hasValue
                ? _Summary(places)
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  static double _clusterSize(int n) => n < 10
      ? 34
      : n < 100
      ? 40
      : 46;

  Marker _pinMarker(BuildContext context, PlaceResult p, ColorScheme s) =>
      Marker(
        point: LatLng(p.lat, p.lng),
        width: 40,
        height: 40,
        alignment: Alignment.topCenter,
        child: GestureDetector(
          onTap: () => showPlaceSheet(context, p),
          child: Icon(
            Icons.location_on,
            size: 40,
            color: s.primary,
            shadows: const [Shadow(blurRadius: 3, color: Colors.black38)],
          ),
        ),
      );

  /// Obiekt bez zajęć: mała jasna kropka z większym obszarem dotyku.
  Marker _dotMarker(BuildContext context, PlaceResult p) => Marker(
    point: LatLng(p.lat, p.lng),
    width: 32,
    height: 32,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showPlaceSheet(context, p),
      child: const Center(child: _PlaceDot()),
    ),
  );

  /// Prostokąt opisany na okręgu o promieniu [radiusM] (przybliżenie sferyczne).
  static LatLngBounds _circleBounds(LatLng c, double radiusM) {
    const mPerDegLat = 111320.0;
    final dLat = radiusM / mPerDegLat;
    final dLng = radiusM / (mPerDegLat * math.cos(c.latitude * math.pi / 180));
    return LatLngBounds(
      LatLng(c.latitude - dLat, c.longitude - dLng),
      LatLng(c.latitude + dLat, c.longitude + dLng),
    );
  }
}

/// Pojedynczy obiekt bez zajęć: nasycony środek, biała obwódka i cień —
/// odcina się od szarych i zielonych kafelków, ale jest mniejszy niż
/// pinezka obiektu z zajęciami.
class _PlaceDot extends StatelessWidget {
  const _PlaceDot();

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    decoration: BoxDecoration(
      color: _dotBorder(AppTheme.mapScheme),
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 3),
      boxShadow: const [
        BoxShadow(blurRadius: 4, offset: Offset(0, 1), color: Colors.black45),
      ],
    ),
  );
}

class _ClusterBubble extends StatelessWidget {
  const _ClusterBubble(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final s = AppTheme.mapScheme;
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _dotFill(s).withValues(alpha: 0.92),
        shape: BoxShape.circle,
        border: Border.all(color: _dotBorder(s), width: 2),
        boxShadow: const [BoxShadow(blurRadius: 3, color: Colors.black26)],
      ),
      child: Text(
        '$count',
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: _dotBorder(s), fontWeight: FontWeight.w700),
      ),
    );
  }
}

// Kafelki OSM są jasne także w trybie ciemnym, więc kolory kropek liczymy
// z jasnej palety (AppTheme.mapScheme), a nie z bieżącego motywu.
Color _dotFill(ColorScheme s) => Color.lerp(s.secondary, Colors.white, 0.75)!;
Color _dotBorder(ColorScheme s) => Color.lerp(s.secondary, Colors.black, 0.15)!;

class _UserDot extends StatelessWidget {
  const _UserDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 3),
      boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
    ),
  );
}

/// „42 obiekty · 3 z zajęciami”.
class _Summary extends StatelessWidget {
  const _Summary(this.places);

  final List<PlaceResult> places;

  @override
  Widget build(BuildContext context) {
    final n = places.length;
    final withClasses = places.where((p) => p.hasClasses).length;
    final text = n == 0
        ? 'Brak obiektów w promieniu'
        : '$n ${pluralPl(n, 'obiekt', 'obiekty', 'obiektów')}'
              '${withClasses > 0 ? ' · $withClasses z zajęciami' : ''}';
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(text, style: Theme.of(context).textTheme.labelLarge),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.error, required this.onRetry});

  final UserError error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 2,
    child: Padding(
      padding: const EdgeInsets.only(left: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(error.icon, size: 20),
          const SizedBox(width: 8),
          Flexible(child: Text(error.title)),
          TextButton(onPressed: onRetry, child: const Text('Ponów')),
        ],
      ),
    ),
  );
}
