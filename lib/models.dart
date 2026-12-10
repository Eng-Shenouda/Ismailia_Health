import 'package:flutter/material.dart';

class Specialty {
  final String id;
  final String label;
  final IconData icon;
  final Color color;
  const Specialty(this.id, this.label, this.icon, this.color);
}

class Place {
  final int id;
  final String name;
  final String cat;
  final String address;
  final String area;
  final String phone;
  final String mapsUrl;
  final double lat;
  final double lng;
  final double rating;
  final int reviews;
  double? distanceKm;

  Place({
    required this.id,
    required this.name,
    required this.cat,
    required this.address,
    required this.area,
    required this.phone,
    required this.mapsUrl,
    required this.lat,
    required this.lng,
    required this.rating,
    required this.reviews,
    this.distanceKm,
  });

  factory Place.fromJson(Map<String, dynamic> j) => Place(
    id: (j['id'] as num).toInt(),
    name: (j['name'] as String? ?? '').trim(),
    cat: j['cat'] as String? ?? 'general',
    address: (j['address'] as String? ?? '').trim(),
    area: (j['area'] as String? ?? '').trim(),
    phone: (j['phone'] as String? ?? '').trim(),
    mapsUrl: j['mapsUrl'] as String? ?? '',
    lat: (j['lat'] as num).toDouble(),
    lng: (j['lng'] as num).toDouble(),
    rating: (j['rating'] as num?)?.toDouble() ?? 0,
    reviews: (j['reviews'] as num?)?.toInt() ?? 0,
  );

  bool get hasPhone => phone.isNotEmpty;
  bool get hasRating => rating > 0 && reviews > 0;
}

const kSpecialties = <Specialty>[
  Specialty(
    'internal',
    'باطنة',
    Icons.monitor_heart_outlined,
    Color(0xFF2E7DD1),
  ),
  Specialty('pediatrics', 'أطفال', Icons.child_care_rounded, Color(0xFFE39A2B)),
  Specialty(
    'dentistry',
    'أسنان',
    Icons.sentiment_very_satisfied_rounded,
    Color(0xFF16A6B6),
  ),
  Specialty('derma', 'جلدية', Icons.spa_rounded, Color(0xFFE2718B)),
  Specialty('eyes', 'عيون', Icons.remove_red_eye_rounded, Color(0xFF6C5CE7)),
  Specialty('ent', 'أنف وأذن', Icons.hearing_rounded, Color(0xFF3FAE7A)),
  Specialty(
    'ortho',
    'عظام',
    Icons.accessibility_new_rounded,
    Color(0xFF9A7154),
  ),
  Specialty(
    'obgyn',
    'نساء وتوليد',
    Icons.pregnant_woman_rounded,
    Color(0xFFD9559B),
  ),
  Specialty('cardio', 'قلب', Icons.favorite_rounded, Color(0xFFE05252)),
  Specialty('urology', 'مسالك', Icons.water_drop_rounded, Color(0xFF4A7FB5)),
  Specialty('neuro', 'مخ وأعصاب', Icons.psychology_rounded, Color(0xFF7C5CD6)),
  Specialty('imaging', 'أشعة ومعامل', Icons.biotech_rounded, Color(0xFF2FA8A0)),
  Specialty(
    'hospital',
    'مستشفيات',
    Icons.local_hospital_rounded,
    Color(0xFF1F6F8B),
  ),
  Specialty(
    'other',
    'تخصصات أخرى',
    Icons.health_and_safety_rounded,
    Color(0xFF7A8B99),
  ),
  Specialty(
    'general',
    'أطباء وعيادات',
    Icons.badge_outlined,
    Color(0xFF5B6B7A),
  ),
];

final Map<String, Specialty> kSpecById = {
  for (final s in kSpecialties) s.id: s,
};

Specialty specOf(String id) => kSpecById[id] ?? kSpecialties.last;
