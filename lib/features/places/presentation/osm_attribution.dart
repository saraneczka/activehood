import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../../core/utils/external_links.dart';

/// Podpis „© OpenStreetMap contributors” na mapie (wymóg licencji ODbL).
///
/// Skalowanie tekstu ograniczone do 1,3×: przy dużym tekście z ustawień
/// iOS podpis nie mieścił się w szerokości ekranu (flutter_map rysuje go
/// w jednym wierszu bez zawijania).
class OsmAttribution extends StatelessWidget {
  const OsmAttribution({super.key});

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: SimpleAttributionWidget(
      source: const Text('OpenStreetMap contributors'),
      onTap: () =>
          openExternal(Uri.parse('https://www.openstreetmap.org/copyright')),
    ),
  );
}
