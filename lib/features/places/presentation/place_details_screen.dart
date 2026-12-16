import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/errors/user_error.dart';
import '../../../core/text/plural_pl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/info_tag.dart';
import '../../favorites/presentation/favorite_button.dart';
import '../../search/application/search_providers.dart';
import '../../search/domain/class_result.dart' show formatLabels, levelLabels;
import '../../search/presentation/widgets/category_icons.dart';
import '../application/places_providers.dart';
import '../domain/place_details.dart';
import '../domain/place_result.dart';
import 'map_tiles.dart';
import 'osm_attribution.dart';

/// Karta obiektu: mapa u góry, nachodzący na nią arkusz z danymi,
/// akcjami (trasa, telefon, strona) i pełną ofertą zajęć.
///
/// [preview] — wiersz z listy/mapy (jeśli jest): odległość widoczna od razu.
class PlaceDetailsScreen extends ConsumerWidget {
  const PlaceDetailsScreen({super.key, required this.placeId, this.preview});

  final String placeId;
  final PlaceResult? preview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details = ref.watch(placeDetailsProvider(placeId));

    final body = switch (details) {
      AsyncData(value: final d?) => _Body(d, distance: preview?.distanceLabel),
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
    };

    return Scaffold(
      body: BrandBackground(
        child: Stack(
          children: [
            Positioned.fill(child: body),
            // Przyciski na mapie: wstecz i serduszko.
            Positioned(
              left: 16,
              right: 16,
              top: MediaQuery.paddingOf(context).top + 8,
              child: Row(
                children: [
                  const _GlassBack(),
                  const Spacer(),
                  FavoriteButton(placeId, glass: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Systemowy przycisk wstecz (VoiceOver, gest) w okrągłym „szkle”.
class _GlassBack extends StatelessWidget {
  const _GlassBack();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: AppDecor.glass(dark: true),
    child: const SizedBox.square(
      dimension: 44,
      child: Center(child: BackButton(color: AppColors.text)),
    ),
  );
}

class _Body extends StatelessWidget {
  const _Body(this.d, {this.distance});

  final PlaceDetails d;
  final String? distance;

  static const _heroHeight = 300.0;
  static const _overlap = 36.0;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        SizedBox(
          height: _heroHeight + topInset,
          child: _HeroMap(lat: d.lat, lng: d.lng),
        ),
        Transform.translate(
          offset: const Offset(0, -_overlap),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF03332F), AppColors.background],
                stops: [0, 0.35],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              boxShadow: [
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 30,
                  offset: Offset(0, -14),
                ),
              ],
            ),
            padding: EdgeInsets.fromLTRB(
              20,
              24,
              20,
              32 + MediaQuery.paddingOf(context).bottom,
            ),
            child: _Content(d, distance: distance),
          ),
        ),
      ],
    );
  }
}

class _Content extends StatelessWidget {
  const _Content(this.d, {this.distance});

  final PlaceDetails d;
  final String? distance;

  @override
  Widget build(BuildContext context) {
    const text2 = TextStyle(fontSize: 14, color: AppColors.text2, height: 1.4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (d.categories.isNotEmpty) ...[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final c in d.categories) InfoTag(c)],
          ),
          const SizedBox(height: 14),
        ],
        Semantics(
          header: true,
          child: Text(d.displayName, style: AppTheme.serifStyle(32)),
        ),
        if (d.fullAddress != null || distance != null) ...[
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                if (d.fullAddress case final a?) TextSpan(text: a),
                if (d.fullAddress != null && distance != null)
                  const TextSpan(text: ' · '),
                if (distance case final km?) ...[
                  TextSpan(
                    text: km,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  const TextSpan(text: ' od Ciebie'),
                ],
              ],
            ),
            style: text2,
          ),
        ],
        const SizedBox(height: 20),
        _Actions(d),
        const SizedBox(height: 28),
        SectionHeader(
          d.classes.isEmpty ? 'Oferta' : 'Zajęcia tutaj',
          trailing: d.classes.isEmpty
              ? null
              : classesCountLabel(d.classes.length),
          size: 23,
        ),
        const SizedBox(height: 12),
        if (d.classes.isEmpty)
          _NoClasses(hasWebsite: websiteUri(d.website) != null)
        else
          for (final c in d.classes)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ClassCard(c),
            ),
        if (d.description case final desc? when desc.trim().isNotEmpty) ...[
          const SizedBox(height: 16),
          const SectionHeader('O miejscu', size: 23),
          const SizedBox(height: 10),
          Text(
            desc,
            style: const TextStyle(
              fontSize: 15,
              height: 1.5,
              color: AppColors.text3,
            ),
          ),
        ],
        const SizedBox(height: 24),
        _ContactCard(d),
        if (d.isFromOsm) ...[
          const SizedBox(height: 20),
          const Text(
            'Dane obiektu: © OpenStreetMap contributors',
            style: TextStyle(fontSize: 12, color: AppColors.text2),
          ),
        ],
      ],
    );
  }
}

/// Mapa z położeniem obiektu (nieruchoma) i przyciemnieniem ku dołowi.
class _HeroMap extends StatelessWidget {
  const _HeroMap({required this.lat, required this.lng});

  final double lat;
  final double lng;

  @override
  Widget build(BuildContext context) {
    final point = LatLng(lat, lng);
    return ColoredBox(
      color: const Color(0xFF0A3D39),
      child: FlutterMap(
        options: MapOptions(
          initialCenter: point,
          initialZoom: 16,
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.none,
          ),
        ),
        children: [
          const DarkTileLayer(),
          MarkerLayer(
            markers: [
              Marker(
                point: point,
                width: 44,
                height: 44,
                alignment: Alignment.topCenter,
                child: const Icon(
                  Icons.location_on,
                  size: 44,
                  color: AppColors.accent,
                  shadows: [Shadow(blurRadius: 8, color: Colors.black54)],
                ),
              ),
            ],
          ),
          // Przyciemnienie pod przyciskami i ku arkuszowi.
          const IgnorePointer(
            child: SizedBox.expand(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x8C00211F),
                      Color(0x0000211F),
                      Color(0x0000211F),
                      Color(0xB300211F),
                    ],
                    stops: [0, 0.3, 0.6, 1],
                  ),
                ),
              ),
            ),
          ),
          // Podpis OSM nad nachodzącym arkuszem.
          const Padding(
            padding: EdgeInsets.only(bottom: _Body._overlap),
            child: OsmAttribution(),
          ),
        ],
      ),
    );
  }
}

/// Trzy duże przyciski: Trasa (złoty), Zadzwoń i Strona (jeśli są).
class _Actions extends StatelessWidget {
  const _Actions(this.d);

  final PlaceDetails d;

  @override
  Widget build(BuildContext context) {
    final web = websiteUri(d.website);
    final tel = phoneUri(d.phone);
    final buttons = [
      _ActionTile(
        icon: Icons.directions,
        label: 'Trasa',
        primary: true,
        onTap: () => _open(context, directionsUri(d.lat, d.lng)),
      ),
      if (tel != null)
        _ActionTile(
          icon: Icons.call_outlined,
          label: 'Zadzwoń',
          onTap: () => _open(context, tel),
        ),
      if (web != null)
        _ActionTile(
          icon: Icons.language,
          label: 'Strona www',
          onTap: () => _open(context, web),
        ),
    ];
    if (AppTheme.isLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, b) in buttons.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            b,
          ],
        ],
      );
    }
    return Row(
      children: [
        for (final (i, b) in buttons.indexed) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(child: b),
        ],
      ],
    );
  }
}

Future<void> _open(BuildContext context, Uri uri) async {
  final messenger = ScaffoldMessenger.of(context);
  if (!await openExternal(uri)) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Nie udało się otworzyć linku.')),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final fg = primary ? AppColors.background : AppColors.text;
    return Semantics(
      button: true,
      child: DecoratedBox(
        decoration: primary
            ? BoxDecoration(
                gradient: AppDecor.goldGradient,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.25),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              )
            : AppDecor.glass(radius: 18),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 22,
                      color: primary ? fg : AppColors.accent,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ClassCard extends ConsumerWidget {
  const _ClassCard(this.c);

  final PlaceClass c;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(activityCatalogProvider).value ?? const [];
    final cat = catalog
        .where((x) => x.slug == c.category || x.name == c.category)
        .firstOrNull;
    final large = AppTheme.isLargeText(context);
    return BrandCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!large) ...[
                IconTile(
                  cat == null ? Icons.event_available : categoryIcon(cat.slug),
                  size: 48,
                ),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                    ),
                    if (c.activity.isNotEmpty && c.activity != c.title) ...[
                      const SizedBox(height: 3),
                      Text(
                        c.activity,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.text2,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (c.priceLabel case final price?)
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(
                    price,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 12),
          if (c.scheduleNote case final note? when note.isNotEmpty) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.schedule,
                    size: 16,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    note,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.text3,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              InfoTag(levelLabels[c.level] ?? c.level),
              InfoTag(formatLabels[c.format] ?? c.format),
            ],
          ),
          if (c.description case final desc? when desc.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              desc,
              style: const TextStyle(
                fontSize: 14,
                height: 1.45,
                color: AppColors.text3,
              ),
            ),
          ],
          if (c.isFromWeb) _WebSource(c),
        ],
      ),
    );
  }
}

/// Dane kontaktowe w jednej karcie: adres, telefon, strona.
class _ContactCard extends StatelessWidget {
  const _ContactCard(this.d);

  final PlaceDetails d;

  @override
  Widget build(BuildContext context) {
    final web = websiteUri(d.website);
    final tel = phoneUri(d.phone);
    final rows = [
      if (d.fullAddress case final a?) (Icons.place_outlined, 'Adres', a, null),
      if (tel != null)
        (Icons.call_outlined, 'Telefon', d.phone!.split(';').first.trim(), tel),
      if (web != null) (Icons.language, 'Strona', web.host, web),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return BrandCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          for (final (i, (icon, label, value, uri)) in rows.indexed) ...[
            if (i > 0) const Divider(height: 1, indent: 52),
            InkWell(
              onTap: uri == null ? null : () => _open(context, uri),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(icon, size: 20, color: AppColors.accent),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.text2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            value,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (uri != null)
                      const Icon(Icons.chevron_right, color: AppColors.text2),
                  ],
                ),
              ),
            ),
          ],
        ],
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
