import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import 'anim.dart';

class PlaceCard extends StatelessWidget {
  final Place place;
  final VoidCallback onTap;
  final VoidCallback? onMap;
  final bool compact;

  const PlaceCard({
    super.key,
    required this.place,
    required this.onTap,
    this.onMap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final spec = specOf(place.cat);
    return PressableCard(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line),
          boxShadow: AppTheme.softShadow,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: spec.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(spec.icon, color: spec.color, size: 23),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    maxLines: compact ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Almarai',
                      fontSize: 14,
                      height: 1.45,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _pill(spec.label, spec.color),
                      if (place.area.isNotEmpty)
                        _meta(Icons.place_outlined, place.area),
                      if (place.hasRating) _rating(),
                      if (place.distanceKm != null)
                        _meta(Icons.near_me_outlined, _km(place.distanceKm!)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Column(
              children: [
                if (onMap != null)
                  PressableScale(
                    onTap: onMap!,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: AppColors.teal.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.pin_drop_rounded,
                        size: 16,
                        color: AppColors.teal,
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors.muted.withValues(alpha: 0.7),
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontFamily: 'Almarai',
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
        color: color,
      ),
    ),
  );

  Widget _meta(IconData icon, String text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 12.5, color: AppColors.muted),
      const SizedBox(width: 3),
      Text(
        text,
        style: const TextStyle(
          fontFamily: 'Almarai',
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.muted,
        ),
      ),
    ],
  );

  Widget _rating() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(Icons.star_rounded, size: 14, color: AppColors.gold),
      const SizedBox(width: 2),
      Text(
        place.rating.toStringAsFixed(1),
        style: const TextStyle(
          fontFamily: 'Almarai',
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: AppColors.inkSoft,
        ),
      ),
      const SizedBox(width: 2),
      Text(
        '(${place.reviews})',
        style: TextStyle(
          fontFamily: 'Almarai',
          fontSize: 10,
          fontWeight: FontWeight.w400,
          color: AppColors.muted.withValues(alpha: 0.85),
        ),
      ),
    ],
  );

  static String _km(double km) =>
      km < 1 ? '${(km * 1000).round()} م' : '${km.toStringAsFixed(1)} كم';
}

class PressableCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const PressableCard({super.key, required this.child, required this.onTap});

  @override
  State<PressableCard> createState() => _PressableCardState();
}

class _PressableCardState extends State<PressableCard> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.975 : 1,
        alignment: Alignment.center,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
