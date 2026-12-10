import 'dart:math' as math;
import 'dart:ui' show lerpDouble, ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets/anim.dart';
import '../widgets/map_pin.dart';
import '../widgets/specialty_chip.dart';

const kIsmailiaCenter = LatLng(30.6043, 32.2715);

class _Cluster {
  final LatLng center;
  final List<Place> places;
  const _Cluster(this.center, this.places);
  bool get single => places.length == 1;
}

class MapScreen extends StatefulWidget {
  final List<Place> places;
  final String cat;
  final ValueChanged<String> onCat;
  final Map<String, int> counts;
  final int total;
  final Place? focus;
  final int focusTick;
  final void Function(Place) onOpen;
  final bool locating;
  final VoidCallback onLocate;
  final LatLng? userPos;

  const MapScreen({
    super.key,
    required this.places,
    required this.cat,
    required this.onCat,
    required this.counts,
    required this.total,
    required this.focus,
    required this.focusTick,
    required this.onOpen,
    required this.locating,
    required this.onLocate,
    required this.userPos,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  final MapController _map = MapController();
  late final AnimationController _flyC = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 780),
  );
  LatLngTween? _tween;
  double _zoomFrom = 13;
  double _zoomTo = 15;
  Place? _selected;
  bool _ready = false;
  List<_Cluster> _clusters = const [];
  String _lastKey = '';

  @override
  void initState() {
    super.initState();
    _selected = widget.focus;
    _flyC.addListener(_onFlyTick);
  }

  @override
  void didUpdateWidget(covariant MapScreen old) {
    super.didUpdateWidget(old);
    if (widget.focusTick != old.focusTick && widget.focus != null) {
      _select(widget.focus!);
    }
    if (!identical(widget.places, old.places)) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _recluster(force: true),
      );
    }
  }

  void _onFlyTick() {
    final t = Curves.easeInOutCubic.transform(_flyC.value);
    final target = _tween?.transform(t);
    if (target == null) return;
    _map.move(target, lerpDouble(_zoomFrom, _zoomTo, t) ?? _zoomTo);
  }

  void _flyTo(LatLng target, double zoom) {
    if (!_ready) return;
    final cam = _map.camera;
    _tween = LatLngTween(begin: cam.center, end: target);
    _zoomFrom = cam.zoom;
    _zoomTo = zoom;
    _flyC.forward(from: 0);
  }

  void _select(Place p) {
    setState(() => _selected = p);
    _flyTo(LatLng(p.lat, p.lng), 16);
  }

  /// Groups places that would land within [radius] pixels of each other at the
  /// current zoom, so crowded districts fan out as he zooms in.
  void _recluster({bool force = false}) {
    if (!_ready) return;
    final cam = _map.camera;
    final key =
        '${cam.zoom.toStringAsFixed(2)}|${cam.center.latitude.toStringAsFixed(5)}|'
        '${cam.center.longitude.toStringAsFixed(5)}|${widget.places.length}';
    if (!force && key == _lastKey) return;
    _lastKey = key;

    const radius = 46.0;
    final offsets = <int, Offset>{};
    for (final p in widget.places) {
      offsets[p.id] = cam.latLngToScreenOffset(LatLng(p.lat, p.lng));
    }
    final used = <int>{};
    final out = <_Cluster>[];
    for (final p in widget.places) {
      if (used.contains(p.id)) continue;
      final o = offsets[p.id]!;
      final members = <Place>[p];
      used.add(p.id);
      for (final q in widget.places) {
        if (used.contains(q.id)) continue;
        final oq = offsets[q.id]!;
        if ((oq - o).distance <= radius) {
          members.add(q);
          used.add(q.id);
        }
      }
      var lat = 0.0, lng = 0.0;
      for (final m in members) {
        lat += m.lat;
        lng += m.lng;
      }
      out.add(
        _Cluster(LatLng(lat / members.length, lng / members.length), members),
      );
    }
    if (!mounted) return;
    setState(() => _clusters = out);
  }

  @override
  void dispose() {
    _flyC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[];
    for (final c in _clusters) {
      if (c.single) {
        final p = c.places.first;
        if (p.id == _selected?.id) continue;
        markers.add(
          Marker(
            point: LatLng(p.lat, p.lng),
            width: 46,
            height: 58,
            alignment: Alignment.bottomCenter,
            child: MapPin(place: p, selected: false, onTap: () => _select(p)),
          ),
        );
      } else {
        markers.add(
          Marker(
            point: c.center,
            width: 66,
            height: 66,
            child: _ClusterPin(
              count: c.places.length,
              onTap: () =>
                  _flyTo(c.center, math.min(_map.camera.zoom + 2.4, 17.5)),
            ),
          ),
        );
      }
    }
    if (_selected != null) {
      markers.add(
        Marker(
          point: LatLng(_selected!.lat, _selected!.lng),
          width: 58,
          height: 70,
          alignment: Alignment.bottomCenter,
          child: MapPin(place: _selected!, selected: true, onTap: () {}),
        ),
      );
    }

    return Stack(
      children: [
        Positioned.fill(
          child: FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: widget.focus == null
                  ? kIsmailiaCenter
                  : LatLng(widget.focus!.lat, widget.focus!.lng),
              initialZoom: widget.focus == null ? 13.1 : 15.4,
              minZoom: 9,
              maxZoom: 18.5,
              backgroundColor: const Color(0xFFEDF2F1),
              onMapReady: () {
                setState(() => _ready = true);
                _recluster(force: true);
              },
              onPositionChanged: (_, _) => _recluster(),
              onTap: (_, _) => setState(() => _selected = null),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.ismailia.ismailia_health',
                maxNativeZoom: 19,
              ),
              if (widget.userPos != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: widget.userPos!,
                      width: 26,
                      height: 26,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.teal,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.teal.withValues(alpha: 0.4),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              MarkerLayer(markers: markers),
            ],
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        color: Colors.white.withValues(alpha: 0.82),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.pin_drop_rounded,
                              size: 17,
                              color: AppColors.teal,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              '${widget.places.length} مكان على الخريطة',
                              style: const TextStyle(
                                fontFamily: 'Almarai',
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppColors.inkSoft,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              widget.cat == 'all'
                                  ? 'كل التخصصات'
                                  : specOf(widget.cat).label,
                              style: const TextStyle(
                                fontFamily: 'Almarai',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 46,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        SpecialtyChip(
                          label: 'الكل',
                          icon: Icons.apps_rounded,
                          color: AppColors.inkSoft,
                          selected: widget.cat == 'all',
                          count: widget.total,
                          onTap: () => widget.onCat('all'),
                        ),
                        for (final s in kSpecialties)
                          if ((widget.counts[s.id] ?? 0) > 0)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: SpecialtyChip(
                                label: s.label,
                                icon: s.icon,
                                color: s.color,
                                selected: widget.cat == s.id,
                                count: widget.counts[s.id],
                                onTap: () => widget.onCat(s.id),
                              ),
                            ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 14,
          bottom: _selected == null ? 96 : 268,
          child: Column(
            children: [
              _MapButton(
                icon: Icons.my_location_rounded,
                busy: widget.locating,
                onTap: () {
                  widget.onLocate();
                  if (widget.userPos != null) _flyTo(widget.userPos!, 14.5);
                },
              ),
              const SizedBox(height: 10),
              _MapButton(
                icon: Icons.center_focus_strong_rounded,
                onTap: () {
                  setState(() => _selected = null);
                  _flyTo(kIsmailiaCenter, 13.1);
                },
              ),
            ],
          ),
        ),
        const Positioned(
          right: 8,
          bottom: 6,
          child: Text(
            '© OpenStreetMap contributors',
            style: TextStyle(
              fontFamily: 'Almarai',
              fontSize: 8.5,
              color: AppColors.muted,
            ),
          ),
        ),
        AnimatedPositioned(
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
          left: 12,
          right: 12,
          bottom: _selected == null ? -260 : 92,
          child: _selected == null
              ? const SizedBox.shrink()
              : _PreviewCard(
                  place: _selected!,
                  onOpen: () => widget.onOpen(_selected!),
                  onClose: () => setState(() => _selected = null),
                ),
        ),
      ],
    );
  }
}

class _ClusterPin extends StatelessWidget {
  final int count;
  final VoidCallback onTap;
  const _ClusterPin({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final size = count < 5
        ? 38.0
        : count < 12
        ? 46.0
        : 56.0;
    return GestureDetector(
      onTap: onTap,
      child: Center(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [AppColors.teal, AppColors.tealDeep],
            ),
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: AppColors.teal.withValues(alpha: 0.45),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Center(
            child: Text(
              '$count',
              style: TextStyle(
                fontFamily: 'Almarai',
                fontSize: count > 99 ? 13 : 14,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MapButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool busy;
  const _MapButton({
    required this.icon,
    required this.onTap,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.14),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: busy
            ? const Padding(
                padding: EdgeInsets.all(13),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.teal,
                ),
              )
            : Icon(icon, size: 20, color: AppColors.teal),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  final Place place;
  final VoidCallback onOpen;
  final VoidCallback onClose;

  const _PreviewCard({
    required this.place,
    required this.onOpen,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final spec = specOf(place.cat);
    return FadeSlideIn(
      key: ValueKey('preview-${place.id}'),
      duration: const Duration(milliseconds: 320),
      offset: 26,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.18),
              blurRadius: 26,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: spec.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(spec.icon, color: spec.color, size: 21),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Almarai',
                          fontSize: 13.5,
                          height: 1.4,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${spec.label}${place.area.isEmpty ? '' : ' · ${place.area}'}',
                        style: const TextStyle(
                          fontFamily: 'Almarai',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: onClose,
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(
                      Icons.close_rounded,
                      size: 17,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            PressableScale(
              onTap: onOpen,
              child: Container(
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.teal,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Center(
                  child: Text(
                    'التفاصيل والاتجاهات',
                    style: TextStyle(
                      fontFamily: 'Almarai',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
