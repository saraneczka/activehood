import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/external_links.dart';

/// Podpis „© OpenStreetMap contributors” w prawym dolnym rogu mapy
/// (wymóg licencji ODbL); dotknięcie otwiera stronę praw autorskich OSM.
///
/// Skalowanie tekstu ograniczone do 1,3× — przy dużym tekście z ustawień
/// iOS podpis zasłaniałby mapę.
class OsmAttribution extends StatelessWidget {
  const OsmAttribution({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.bottomRight,
    child: MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Material(
        color: const Color(0xB300211F),
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(8)),
        child: InkWell(
          onTap: () => openExternal(
            Uri.parse('https://www.openstreetmap.org/copyright'),
          ),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Text(
              '© OpenStreetMap contributors',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: AppColors.text2),
            ),
          ),
        ),
      ),
    ),
  );
}
