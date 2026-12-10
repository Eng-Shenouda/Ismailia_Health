import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../data.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/details_sheet.dart';
import '../widgets/pulse_logo.dart';
import 'home_screen.dart';
import 'map_screen.dart';

String normAr(String s) {
  var t = s
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي');
  t = t.replaceAll(RegExp(r'[\u064B-\u0652]'), '');
  return t.toLowerCase().trim();
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  List<Place>? _all;
  bool _splash = true;
  String _query = '';
  String _cat = 'all';
  bool _sortNear = false;
  bool _locating = false;
  Position? _pos;
  int _tab = 0;
  bool _mapVisited = false;
  Place? _focus;
  int _focusTick = 0;
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final started = DateTime.now();
    final places = await PlacesRepository.load();
    final elapsed = DateTime.now().difference(started).inMilliseconds;
    final wait = math.max(0, 1250 - elapsed);
    await Future<void>.delayed(Duration(milliseconds: wait));
    if (!mounted) return;
    setState(() {
      _all = places;
      _splash = false;
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Map<String, int> get _counts {
    final m = <String, int>{};
    for (final p in _all ?? const <Place>[]) {
      m[p.cat] = (m[p.cat] ?? 0) + 1;
    }
    return m;
  }

  int get _areaCount => (_all ?? const <Place>[])
      .map((p) => p.area)
      .where((a) => a.isNotEmpty)
      .toSet()
      .length;

  List<Place> get _filtered {
    final all = _all ?? const <Place>[];
    final q = normAr(_query);
    final list = all.where((p) {
      if (_cat != 'all' && p.cat != _cat) return false;
      if (q.isEmpty) return true;
      return normAr(p.name).contains(q) ||
          normAr(p.area).contains(q) ||
          normAr(p.address).contains(q) ||
          normAr(specOf(p.cat).label).contains(q);
    }).toList();

    if (_pos != null) {
      for (final p in list) {
        p.distanceKm = const Distance().as(
          LengthUnit.Kilometer,
          LatLng(_pos!.latitude, _pos!.longitude),
          LatLng(p.lat, p.lng),
        );
      }
    }

    if (_sortNear && _pos != null) {
      list.sort((a, b) => (a.distanceKm ?? 1e9).compareTo(b.distanceKm ?? 1e9));
    } else {
      double score(Place p) =>
          p.hasRating ? p.rating * math.log(p.reviews + 2) : 0;
      list.sort((a, b) => score(b).compareTo(score(a)));
    }
    return list;
  }

  Future<void> _locate() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) setState(() => _locating = false);
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );
      if (!mounted) return;
      setState(() {
        _pos = pos;
        _locating = false;
      });
    } catch (_) {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _toggleSortNear(bool value) async {
    if (value && _pos == null) {
      await _locate();
    }
    if (!mounted) return;
    setState(() => _sortNear = value && _pos != null);
  }

  void _openDetails(Place p) => showPlaceDetails(context, p);

  void _showOnMap(Place p) {
    setState(() {
      _focus = p;
      _focusTick++;
      _tab = 1;
      _mapVisited = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_all == null)
            const SizedBox.shrink()
          else
            Positioned.fill(
              child: IndexedStack(
                index: _tab,
                children: [
                  HomeScreen(
                    shown: filtered,
                    totalPlaces: _all!.length,
                    totalAreas: _areaCount,
                    counts: _counts,
                    query: _query,
                    controller: _search,
                    onQuery: (v) => setState(() => _query = v),
                    cat: _cat,
                    onCat: (v) => setState(() => _cat = v),
                    sortNear: _sortNear,
                    onSortNear: _toggleSortNear,
                    locating: _locating,
                    onLocate: _locate,
                    onOpen: _openDetails,
                    onMap: _showOnMap,
                  ),
                  _mapVisited
                      ? MapScreen(
                          places: filtered,
                          cat: _cat,
                          onCat: (v) => setState(() => _cat = v),
                          counts: _counts,
                          total: _all!.length,
                          focus: _focus,
                          focusTick: _focusTick,
                          onOpen: _openDetails,
                          locating: _locating,
                          onLocate: _locate,
                          userPos: _pos == null
                              ? null
                              : LatLng(_pos!.latitude, _pos!.longitude),
                        )
                      : const SizedBox.shrink(),
                ],
              ),
            ),
          if (_all != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Center(
                    child: _BottomNav(
                      index: _tab,
                      onChanged: (i) => setState(() {
                        _tab = i;
                        if (i == 1) _mapVisited = true;
                      }),
                    ),
                  ),
                ),
              ),
            ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 620),
            child: _splash ? const _Splash() : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.ink, Color(0xFF0B3340), AppColors.tealDeep],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const PulseLogo(size: 132),
            const SizedBox(height: 18),
            const Text(
              'نبض',
              style: TextStyle(
                fontFamily: 'Almarai',
                fontSize: 34,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'دليل أطباء وعيادات الإسماعيلية',
              style: TextStyle(
                fontFamily: 'Almarai',
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;

  const _BottomNav({required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      width: 250,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.32),
            blurRadius: 26,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          _navItem(0, Icons.list_alt_rounded, 'الدليل'),
          _navItem(1, Icons.map_rounded, 'الخريطة'),
        ],
      ),
    );
  }

  Widget _navItem(int i, IconData icon, String label) {
    final selected = index == i;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: selected ? AppColors.mint : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected
                    ? AppColors.ink
                    : Colors.white.withValues(alpha: 0.65),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOut,
                child: selected
                    ? Padding(
                        padding: const EdgeInsets.only(right: 5),
                        child: Text(
                          label,
                          style: const TextStyle(
                            fontFamily: 'Almarai',
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
