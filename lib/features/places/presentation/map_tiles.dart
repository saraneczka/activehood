import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

/// Kafelki OpenStreetMap w ciemnej, zielonej tonacji „Nocnej zieleni”.
///
/// Jasność kafelka jest odwracana i mapowana na skalę od ciemnej zieleni
/// (tło, drogi) do jasnej szarozieleni (napisy) — sama treść mapy się nie
/// zmienia, więc zasady korzystania z kafelków OSM są zachowane.
class DarkTileLayer extends StatelessWidget {
  const DarkTileLayer({super.key, this.maxNativeZoom = 19});

  final int maxNativeZoom;

  // out = base + gain · (255 − luminancja)
  static const _base = [6.0, 44.0, 41.0];
  static const _gain = [0.78, 0.86, 0.84];
  static const _lum = [0.2126, 0.7152, 0.0722];

  static final _filter = ColorFilter.matrix([
    for (var c = 0; c < 3; c++) ...[
      -_gain[c] * _lum[0],
      -_gain[c] * _lum[1],
      -_gain[c] * _lum[2],
      0,
      _base[c] + _gain[c] * 255,
    ],
    0,
    0,
    0,
    1,
    0,
  ]);

  // Filtr na całej warstwie, nie na każdym kafelku osobno — inaczej
  // na łączeniach kafelków widać cienkie jasne linie.
  @override
  Widget build(BuildContext context) => ColorFiltered(
    colorFilter: _filter,
    child: TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      userAgentPackageName: 'pl.activehood.app',
      maxNativeZoom: maxNativeZoom,
    ),
  );
}
