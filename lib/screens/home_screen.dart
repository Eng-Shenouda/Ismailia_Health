import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets/anim.dart';
import '../widgets/place_card.dart';
import '../widgets/pulse_logo.dart';
import '../widgets/specialty_chip.dart';

class HomeScreen extends StatelessWidget {
  final List<Place> shown;
  final int totalPlaces;
  final int totalAreas;
  final Map<String, int> counts;
  final String query;
  final TextEditingController controller;
  final ValueChanged<String> onQuery;
  final String cat;
  final ValueChanged<String> onCat;
  final bool sortNear;
  final ValueChanged<bool> onSortNear;
  final bool locating;
  final VoidCallback onLocate;
  final void Function(Place) onOpen;
  final void Function(Place) onMap;

  const HomeScreen({
    super.key,
    required this.shown,
    required this.totalPlaces,
    required this.totalAreas,
    required this.counts,
    required this.query,
    required this.controller,
    required this.onQuery,
    required this.cat,
    required this.onCat,
    required this.sortNear,
    required this.onSortNear,
    required this.locating,
    required this.onLocate,
    required this.onOpen,
    required this.onMap,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _Header(
            totalPlaces: totalPlaces,
            totalAreas: totalAreas,
            controller: controller,
            onQuery: onQuery,
            query: query,
          ),
        ),
        SliverPersistentHeader(
          pinned: true,
          delegate: _ChipsBar(
            cat: cat,
            onCat: onCat,
            counts: counts,
            total: totalPlaces,
            topPadding: 0,
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
            child: Row(
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    '${shown.length} نتيجة',
                    key: ValueKey('${shown.length}-$cat'),
                    style: const TextStyle(
                      fontFamily: 'Almarai',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.inkSoft,
                    ),
                  ),
                ),
                const Spacer(),
                _SortToggle(
                  active: sortNear,
                  busy: locating,
                  onTap: () => onSortNear(!sortNear),
                ),
              ],
            ),
          ),
        ),
        if (shown.isEmpty)
          const SliverToBoxAdapter(child: _EmptyState())
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 150),
            sliver: SliverList.builder(
              itemCount: shown.length,
              itemBuilder: (context, i) {
                final p = shown[i];
                return FadeSlideIn(
                  key: ValueKey('$cat-${p.id}'),
                  delay: Duration(milliseconds: math.min(i, 9) * 42),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: PlaceCard(
                      place: p,
                      onTap: () => onOpen(p),
                      onMap: () => onMap(p),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  final int totalPlaces;
  final int totalAreas;
  final TextEditingController controller;
  final ValueChanged<String> onQuery;
  final String query;

  const _Header({
    required this.totalPlaces,
    required this.totalAreas,
    required this.controller,
    required this.onQuery,
    required this.query,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(34),
          bottomRight: Radius.circular(34),
        ),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.ink, Color(0xFF0B3340), AppColors.tealDeep],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -60,
            top: -40,
            child: DriftBlob(size: 230, color: AppColors.mint),
          ),
          Positioned(
            left: -70,
            bottom: -60,
            child: DriftBlob(
              size: 210,
              color: AppColors.coral,
              travel: const Offset(-18, 16),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const PulseLogo(size: 34),
                      const SizedBox(width: 4),
                      const Text(
                        'نبض',
                        style: TextStyle(
                          fontFamily: 'Almarai',
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.place_rounded,
                              size: 13,
                              color: AppColors.mint,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'الإسماعيلية',
                              style: TextStyle(
                                fontFamily: 'Almarai',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'دليل أطباء وعيادات\nالإسماعيلية',
                    style: AppTheme.display,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'ابحث بالتخصص أو المنطقة، وشوف المكان على الخريطة قبل ما تروح.',
                    style: TextStyle(
                      fontFamily: 'Almarai',
                      fontSize: 12.5,
                      height: 1.7,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _Stat(value: totalPlaces, label: 'مكان موثّق'),
                      const SizedBox(width: 10),
                      _Stat(value: kSpecialties.length, label: 'تخصص'),
                      const SizedBox(width: 10),
                      _Stat(value: totalAreas, label: 'منطقة'),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _SearchField(
                    controller: controller,
                    onQuery: onQuery,
                    query: query,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final int value;
  final String label;
  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CountUpText(
              value,
              style: const TextStyle(
                fontFamily: 'Almarai',
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Almarai',
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: Colors.white.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onQuery;
  final String query;
  const _SearchField({
    required this.controller,
    required this.onQuery,
    required this.query,
  });

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  final FocusNode _node = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _node.addListener(() => setState(() => _focused = _node.hasFocus));
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: _focused ? 0.22 : 0.12),
            blurRadius: _focused ? 22 : 14,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: _focused ? AppColors.mint : Colors.transparent,
          width: 1.6,
        ),
      ),
      child: TextField(
        controller: widget.controller,
        focusNode: _node,
        onChanged: widget.onQuery,
        textInputAction: TextInputAction.search,
        style: const TextStyle(
          fontFamily: 'Almarai',
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          hintText: 'اسم الدكتور أو التخصص أو المنطقة…',
          hintStyle: TextStyle(
            fontFamily: 'Almarai',
            fontSize: 12.5,
            fontWeight: FontWeight.w400,
            color: AppColors.muted.withValues(alpha: 0.8),
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.teal,
            size: 21,
          ),
          suffixIcon: widget.query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.muted,
                  ),
                  onPressed: () {
                    widget.controller.clear();
                    widget.onQuery('');
                  },
                ),
        ),
      ),
    );
  }
}

class _ChipsBar extends SliverPersistentHeaderDelegate {
  final String cat;
  final ValueChanged<String> onCat;
  final Map<String, int> counts;
  final int total;
  final double topPadding;

  const _ChipsBar({
    required this.cat,
    required this.onCat,
    required this.counts,
    required this.total,
    required this.topPadding,
  });

  @override
  double get minExtent => 58;

  @override
  double get maxExtent => 58;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      height: 58,
      color: AppColors.sand,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        children: [
          SpecialtyChip(
            label: 'الكل',
            icon: Icons.apps_rounded,
            color: AppColors.inkSoft,
            selected: cat == 'all',
            count: total,
            onTap: () => onCat('all'),
          ),
          for (final s in kSpecialties)
            if ((counts[s.id] ?? 0) > 0)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SpecialtyChip(
                  label: s.label,
                  icon: s.icon,
                  color: s.color,
                  selected: cat == s.id,
                  count: counts[s.id],
                  onTap: () => onCat(s.id),
                ),
              ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _ChipsBar old) =>
      old.cat != cat || old.total != total || old.counts != counts;
}

class _SortToggle extends StatelessWidget {
  final bool active;
  final bool busy;
  final VoidCallback onTap;

  const _SortToggle({
    required this.active,
    required this.busy,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AppColors.teal : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: active ? AppColors.teal : AppColors.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (busy)
              const SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 1.8,
                  color: AppColors.teal,
                ),
              )
            else
              Icon(
                Icons.near_me_rounded,
                size: 13,
                color: active ? Colors.white : AppColors.muted,
              ),
            const SizedBox(width: 5),
            Text(
              'الأقرب ليا',
              style: TextStyle(
                fontFamily: 'Almarai',
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: active ? Colors.white : AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(30, 60, 30, 120),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: AppColors.teal.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              size: 34,
              color: AppColors.teal,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'مفيش نتائج مطابقة',
            style: TextStyle(
              fontFamily: 'Almarai',
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'جرّب تكتب اسم مختلف أو تختار تخصص تاني.',
            textAlign: TextAlign.center,
            style: AppTheme.body,
          ),
        ],
      ),
    );
  }
}
