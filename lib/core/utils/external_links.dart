import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Otwiera link poza aplikacją. Zwraca `false`, gdy się nie udało.
Future<bool> openExternal(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

/// Strona www z OSM bywa bez `https://`.
Uri? websiteUri(String? raw) {
  final s = raw?.trim();
  if (s == null || s.isEmpty) return null;
  return Uri.tryParse(s.contains('://') ? s : 'https://$s');
}

/// Pierwszy numer (w OSM bywa kilka po `;`), bez spacji.
Uri? phoneUri(String? raw) {
  final first = raw?.split(';').first.replaceAll(RegExp(r'[^\d+]'), '');
  if (first == null || first.isEmpty) return null;
  return Uri(scheme: 'tel', path: first);
}

/// Nawigacja do punktu: Mapy Apple na iOS, Google Maps gdzie indziej.
Uri directionsUri(double lat, double lng) =>
    defaultTargetPlatform == TargetPlatform.iOS
    ? Uri.https('maps.apple.com', '/', {'daddr': '$lat,$lng'})
    : Uri.https('www.google.com', '/maps/dir/', {
        'api': '1',
        'destination': '$lat,$lng',
      });
