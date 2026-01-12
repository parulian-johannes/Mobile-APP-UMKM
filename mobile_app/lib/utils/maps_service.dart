import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/api_config.dart';

class MapsService {
  static const String _placesAutocompleteUrl =
      'https://maps.googleapis.com/maps/api/place/autocomplete/json';
  static const String _placeDetailsUrl =
      'https://maps.googleapis.com/maps/api/place/details/json';
  static const String _distanceMatrixUrl =
      'https://maps.googleapis.com/maps/api/distancematrix/json';

  // Autocomplete search for Indonesian cities/regencies
  static Future<List<Map<String, String>>> autocompleteCities(String query) async {
    if (query.trim().isEmpty) return [];

    // Use a per-call random session token to improve relevance (not mandatory)
    final sessionToken = DateTime.now().microsecondsSinceEpoch.toString();

    final uri = Uri.parse(_placesAutocompleteUrl).replace(queryParameters: {
      'input': query,
      'components': 'country:ID',
      // Prefer city/regency results from Places
      'types': '(cities)',
      'sessiontoken': sessionToken,
      'key': ApiConfig.googleMapsApiKey,
    });

    final resp = await http.get(uri);
    if (resp.statusCode != 200) {
      throw Exception('HTTP ${resp.statusCode} saat mengakses Places Autocomplete');
    }

    final data = json.decode(resp.body) as Map<String, dynamic>;

    // Explicitly handle API status to surface useful errors (e.g., REQUEST_DENIED)
    final status = (data['status'] ?? '') as String;
    if (status != 'OK') {
      final msg = (data['error_message'] ?? 'Status: $status') as String;
      throw Exception('Autocomplete gagal: $msg');
    }

    final preds = (data['predictions'] as List<dynamic>? ?? []);

    // Map predictions to {description, place_id}; optionally filter by locality/administrative areas
    final results = preds.map((p) {
      final map = p as Map<String, dynamic>;
      return {
        'description': (map['description'] ?? '') as String,
        'place_id': (map['place_id'] ?? '') as String,
      };
    }).where((e) => (e['description'] ?? '').isNotEmpty).toList();

    // Prefer items that contain 'Kota' or 'Kabupaten' or well-known localities
    results.sort((a, b) {
      final ad = a['description']!.toLowerCase();
      final bd = b['description']!.toLowerCase();
      int score(String s) {
        int sc = 0;
        if (s.contains('kabupaten')) sc += 2;
        if (s.contains('kota')) sc += 2;
        if (s.contains('kecamatan')) sc -= 1; // de-prioritize subdistrict
        return sc;
      }
      return score(bd).compareTo(score(ad));
    });

    return results;
  }

  // Get place details to retrieve lat/lng
  static Future<Map<String, double>?> getPlaceLatLng(String placeId) async {
    if (placeId.isEmpty) return null;

    final uri = Uri.parse(_placeDetailsUrl).replace(queryParameters: {
      'place_id': placeId,
      'fields': 'geometry',
      'key': ApiConfig.googleMapsApiKey,
    });

    final resp = await http.get(uri);
    if (resp.statusCode != 200) return null;

    final data = json.decode(resp.body) as Map<String, dynamic>;
    final result = data['result'] as Map<String, dynamic>?;
    if (result == null) return null;
    final geom = result['geometry'] as Map<String, dynamic>?;
    final loc = geom?['location'] as Map<String, dynamic>?;
    if (loc == null) return null;

    return {
      'lat': (loc['lat'] as num).toDouble(),
      'lng': (loc['lng'] as num).toDouble(),
    };
  }

  // Distance Matrix driving distance in meters
  static Future<int?> getDrivingDistanceMeters({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    final uri = Uri.parse(_distanceMatrixUrl).replace(queryParameters: {
      'origins': '$originLat,$originLng',
      'destinations': '$destLat,$destLng',
      'mode': 'driving',
      'key': ApiConfig.googleMapsApiKey,
    });

    final resp = await http.get(uri);
    if (resp.statusCode != 200) return null;
    final data = json.decode(resp.body) as Map<String, dynamic>;
    final rows = data['rows'] as List<dynamic>?;
    if (rows == null || rows.isEmpty) return null;
    final elements = (rows.first as Map<String, dynamic>)['elements'] as List<dynamic>?;
    if (elements == null || elements.isEmpty) return null;
    final elem = elements.first as Map<String, dynamic>;
    final distance = elem['distance'] as Map<String, dynamic>?;
    if (distance == null) return null;
    return (distance['value'] as num).toInt(); // meters
  }
}
