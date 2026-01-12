import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class LocalCitiesService {
  static List<String>? _names;

  static Future<void> _ensureLoaded() async {
    if (_names != null) return;
    final raw = await rootBundle.loadString('assets/data/indonesia_cities.json');
    final list = json.decode(raw) as List<dynamic>;
    _names = list.map((e) => (e as Map<String, dynamic>)['name'] as String).toList();
  }

  static Future<List<String>> search(String query, {int limit = 50}) async {
    await _ensureLoaded();
    final q = query.trim().toLowerCase();
    // When query is empty, return a default suggestion list (offline)
    if (q.isEmpty) {
      return _names!.take(limit).toList();
    }
    final all = _names!;
    final filtered = all.where((n) => n.toLowerCase().contains(q)).take(limit).toList();
    return filtered;
  }
}
