import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models.dart';
import '../theme.dart';
import 'anim.dart';

Future<void> showPlaceDetails(BuildContext context, Place place) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.ink.withValues(alpha: 0.42),
    builder: (_) => PlaceDetailsSheet(place: place),
  );
}

class PlaceDetailsSheet extends StatelessWidget {
  final Place place;
  const PlaceDetailsSheet({super.key, required this.place});

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  String get _directionsUrl =>
      'https://www.google.com/maps/dir/?api=1&destination=${place.lat},${place.lng}&travelmode=driving';

  String? get _telUrl {
    final digits = place.phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.isEmpty) return null;
    if (digits.startsWith('+')) return 'tel:$digits';
    if (digits.startsWith('0')) return 'tel:+20${digits.substring(1)}';
    return 'tel:$digits';
  }

  @override
  Widget build(BuildContext context) {
    final spec = specOf(place.cat);
    final h = MediaQuery.of(context).size.height;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: h * 0.86),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 44,
              height: 4.5,
              decoration: BoxDecoration(
                color: AppColors.line,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FadeSlideIn(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              color: spec.color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(19),
                            ),
                            child: Icon(spec.icon, color: spec.color, size: 28),
                          ),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  place.name,
                                  style: const TextStyle(
                                    fontFamily: 'Almarai',
                                    fontSize: 18,
                                    height: 1.4,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: spec.color.withValues(
                                          alpha: 0.11,
                                        ),
                                        borderRadius: BorderRadius.circular(9),
                                      ),
                                      child: Text(
                                        spec.label,
                                        style: TextStyle(
                                          fontFamily: 'Almarai',
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: spec.color,
                                        ),
                                      ),
                                    ),
                                    if (place.area.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.sand,
                                          borderRadius: BorderRadius.circular(
                                            9,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.place_outlined,
                                              size: 12,
                                              color: AppColors.muted,
                                            ),
                                            const SizedBox(width: 3),
                                            Text(
                                              place.area,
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
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (place.hasRating)
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 60),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.09),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.gold.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: AppColors.gold,
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                place.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontFamily: 'Almarai',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'من ${place.reviews} تقييم على خرائط Google',
                                style: const TextStyle(
                                  fontFamily: 'Almarai',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 110),
                      child: _InfoRow(
                        icon: Icons.location_on_outlined,
                        label: 'العنوان',
                        value: place.address.isEmpty
                            ? place.area
                            : place.address,
                        color: AppColors.teal,
                      ),
                    ),
                    const SizedBox(height: 10),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 150),
                      child: _InfoRow(
                        icon: Icons.phone_outlined,
                        label: 'الهاتف',
                        value: place.hasPhone
                            ? place.phone
                            : 'الرقم غير منشور — يمكنك الاتجاه للعيادة مباشرة',
                        color: place.hasPhone
                            ? AppColors.coral
                            : AppColors.muted,
                        ltr: place.hasPhone,
                      ),
                    ),
                    const SizedBox(height: 10),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 190),
                      child: _InfoRow(
                        icon: Icons.schedule_outlined,
                        label: 'ساعات العمل',
                        value: 'غير منشورة — يُفضّل الاتصال قبل الزيارة',
                        color: AppColors.muted,
                      ),
                    ),
                    if (place.distanceKm != null) ...[
                      const SizedBox(height: 10),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 220),
                        child: _InfoRow(
                          icon: Icons.near_me_outlined,
                          label: 'المسافة',
                          value: place.distanceKm! < 1
                              ? '${(place.distanceKm! * 1000).round()} متر من موقعك'
                              : '${place.distanceKm!.toStringAsFixed(1)} كم من موقعك',
                          color: AppColors.mint,
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 240),
                      child: Row(
                        children: [
                          Expanded(
                            child: _ActionButton(
                              label: 'الاتجاهات',
                              icon: Icons.navigation_rounded,
                              filled: true,
                              color: AppColors.teal,
                              onTap: () => _open(_directionsUrl),
                            ),
                          ),
                          if (_telUrl != null) ...[
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ActionButton(
                                label: 'اتصال',
                                icon: Icons.call_rounded,
                                filled: false,
                                color: AppColors.coral,
                                onTap: () => _open(_telUrl!),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: TextButton.icon(
                        onPressed: place.mapsUrl.isEmpty
                            ? null
                            : () => _open(place.mapsUrl),
                        icon: const Icon(
                          Icons.open_in_new_rounded,
                          size: 14,
                          color: AppColors.muted,
                        ),
                        label: const Text(
                          'عرض المكان على خرائط Google',
                          style: TextStyle(
                            fontFamily: 'Almarai',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool ltr;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.ltr = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Almarai',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Directionality(
                  textDirection: ltr ? TextDirection.ltr : TextDirection.rtl,
                  child: Text(
                    value,
                    textAlign: ltr ? TextAlign.start : TextAlign.start,
                    style: const TextStyle(
                      fontFamily: 'Almarai',
                      fontSize: 12.5,
                      height: 1.6,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkSoft,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool filled;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: filled ? color : color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: filled
              ? null
              : Border.all(color: color.withValues(alpha: 0.45), width: 1.4),
          boxShadow: filled
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.32),
                    blurRadius: 16,
                    offset: const Offset(0, 7),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: filled ? Colors.white : color),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Almarai',
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: filled ? Colors.white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
