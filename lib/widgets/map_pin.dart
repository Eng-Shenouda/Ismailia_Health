import 'package:flutter/material.dart';

import '../models.dart';

class MapPin extends StatelessWidget {
  final Place place;
  final bool selected;
  final VoidCallback onTap;

  const MapPin({
    super.key,
    required this.place,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final spec = specOf(place.cat);
    final size = selected ? 42.0 : 30.0;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedScale(
            scale: 1,
            duration: const Duration(milliseconds: 220),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutBack,
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: spec.color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: selected ? 3 : 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: spec.color.withValues(alpha: selected ? 0.55 : 0.28),
                    blurRadius: selected ? 16 : 7,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                spec.icon,
                size: selected ? 20 : 15,
                color: Colors.white,
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            width: selected ? 9 : 7,
            height: selected ? 9 : 7,
            transform: Matrix4.translationValues(0, selected ? -5 : -4, 0)
              ..rotateZ(0.785398),
            decoration: BoxDecoration(
              color: spec.color,
              borderRadius: const BorderRadius.only(
                bottomRight: Radius.circular(2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
