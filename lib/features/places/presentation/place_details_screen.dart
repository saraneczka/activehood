import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/errors/user_error.dart';
import '../../../core/text/plural_pl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/widgets/info_tag.dart';
import '../../search/domain/class_result.dart' show formatLabels, levelLabels;
import '../application/places_providers.dart';
import '../domain/place_details.dart';
import '../domain/place_result.dart';

/// Karta obiektu: dane, kontakt, mała mapa i pełna oferta zajęć.
///
/// [preview] — wiersz z listy/mapy (jeśli jest): nazwa i odległość widoczne
/// od razu, zanim dojdą pełne dane.
class PlaceDetailsScreen extends ConsumerWidget {
  const PlaceDetailsScreen({super.key, required this.placeId, this.preview});

  final String placeId;
  final PlaceResult? preview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details = ref.watch(placeDetailsProvider(placeId));
    final title = details.value?.displayName ?? preview?.name ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(title, overflow: TextOverflow.ellipsis)),
      body: switch (details) {
        AsyncData(value: final d?) => _Body(
          d,
          distance: preview?.distanceLabel,
        ),
        AsyncData() => const _Message(
          icon: Icons.search_off,
          text: 'Nie znaleziono tego obiektu.\nMógł zostać usunięty.',
        ),
        AsyncError(:final error) => _Message(
          icon: Icons.cloud_off,
          text:
              'Nie udało się pobrać danych obiektu.\n'
              '${UserError.from(error).message}',
          action: FilledButton(
            onPressed: () => ref.invalidate(placeDetailsProvider(placeId)),
            child: const Text('Spróbuj ponownie'),
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(this.d, {this.distance});

  final PlaceDetails d;
  final String? distance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final address = [?d.fullAddress, ?distance].join(' · ');

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        _MiniMap(lat: d.lat, lng: d.lng),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(d.displayName, style: theme.textTheme.headlineSmall),
              if (address.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  address,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (d.categories.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [for (final c in d.categories) InfoTag(c)],
                ),
              ],
              const SizedBox(height: 16),
              _Actions(d),
              if (d.description case final desc? when desc.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(desc, style: theme.textTheme.bodyLarge),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            d.classes.isEmpty
                ? 'Oferta'
                : 'Oferta · ${classesCountLabel(d.classes.length)}',
            style: theme.textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 8),
        if (d.classes.isEmpty)
          _NoClasses(hasWebsite: websiteUri(d.website) != null)
        else
          for (final c in d.classes) _ClassCard(c),
        if (d.isFromOsm)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            child: Text(
              'Dane obiektu: © OpenStreetMap contributors',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

/// Mała, nieruchoma mapa z położeniem obiektu.
class _MiniMap extends StatelessWidget {
  const _MiniMap({required this.lat, required this.lng});

  final double lat;
  final double lng;

  @override
  Widget build(BuildContext context) {
    final point = LatLng(lat, lng);
    return SizedBox(
      height: 180,
      child: FlutterMap(
        options: MapOptions(
          initialCenter: point,
          initialZoom: 16,
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.none,
          ),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'pl.activehood.app',
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: point,
                width: 40,
                height: 40,
                alignment: Alignment.topCenter,
                child: Icon(
                  Icons.location_on,
                  size: 40,
                  color: AppTheme.mapScheme.primary,
                  shadows: const [Shadow(blurRadius: 3, color: Colors.black38)],
                ),
              ),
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
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions(this.d);

  final PlaceDetails d;

  Future<void> _open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await openExternal(uri)) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Nie udało się otworzyć linku.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final web = websiteUri(d.website);
    final tel = phoneUri(d.phone);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.tonalIcon(
          onPressed: () => _open(context, directionsUri(d.lat, d.lng)),
          icon: const Icon(Icons.directions),
          label: const Text('Trasa'),
        ),
        if (web != null)
          OutlinedButton.icon(
            onPressed: () => _open(context, web),
            icon: const Icon(Icons.language),
            label: const Text('Strona www'),
          ),
        if (tel != null)
          OutlinedButton.icon(
            onPressed: () => _open(context, tel),
            icon: const Icon(Icons.call),
            label: const Text('Zadzwoń'),
          ),
      ],
    );
  }
}

class _ClassCard extends StatelessWidget {
  const _ClassCard(this.c);

  final PlaceClass c;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(c.title, style: theme.textTheme.titleMedium),
                ),
                if (c.priceLabel case final price?)
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(
                      price,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                  ),
              ],
            ),
            if (c.scheduleNote case final note? when note.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(note, style: theme.textTheme.bodyMedium),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                InfoTag(c.activity),
                InfoTag(levelLabels[c.level] ?? c.level),
                InfoTag(formatLabels[c.format] ?? c.format),
              ],
            ),
            if (c.description case final desc? when desc.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(desc, style: theme.textTheme.bodyMedium),
            ],
            if (c.isFromWeb) _WebSource(c),
          ],
        ),
      ),
    );
  }
}

/// „Ze strony obiektu · sprawdzono 01.12.2026” — z linkiem do źródła.
class _WebSource extends StatelessWidget {
  const _WebSource(this.c);

  final PlaceClass c;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final uri = websiteUri(c.sourceUrl);
    final d = c.checkedAt;
    final date = d == null
        ? ''
        : ' · sprawdzono ${d.day.toString().padLeft(2, '0')}.'
              '${d.month.toString().padLeft(2, '0')}.${d.year}';
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: InkWell(
        onTap: uri == null ? null : () => openExternal(uri),
        child: Row(
          children: [
            Icon(Icons.public, size: 14, color: style?.color),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                'Ze strony obiektu$date',
                style: uri == null
                    ? style
                    : style?.copyWith(decoration: TextDecoration.underline),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoClasses extends StatelessWidget {
  const _NoClasses({required this.hasWebsite});

  final bool hasWebsite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.event_busy, color: theme.colorScheme.outline),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              hasWebsite
                  ? 'Ten obiekt nie ma jeszcze zajęć w Activehood. '
                        'Aktualną ofertę znajdziesz na jego stronie www.'
                  : 'Ten obiekt nie ma jeszcze zajęć w Activehood.',
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    ),
  );
}
