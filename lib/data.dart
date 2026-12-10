import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';

class PlacesRepository {
  static List<Place>? _cache;

  static Future<List<Place>> load() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/data/doctors.json');
    final list = (json.decode(raw) as List)
        .map((e) => Place.fromJson(e as Map<String, dynamic>))
        .where((p) => p.name.isNotEmpty)
        .toList();
    _cache = list;
    return list;
  }
}
