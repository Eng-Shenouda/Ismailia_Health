import 'package:flutter/material.dart';

class AppColors {
  static const ink = Color(0xFF081B26);
  static const inkSoft = Color(0xFF12303D);
  static const teal = Color(0xFF0E7C6B);
  static const tealDeep = Color(0xFF0A5A4E);
  static const mint = Color(0xFF19C3A6);
  static const coral = Color(0xFFFF6B57);
  static const gold = Color(0xFFE8B44A);
  static const sand = Color(0xFFF3F7F6);
  static const surface = Color(0xFFFFFFFF);
  static const line = Color(0xFFE3EAE8);
  static const muted = Color(0xFF6C838C);
  static const shadow = Color(0x14081B26);
}

class AppTheme {
  static ThemeData build() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.sand,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.teal,
        secondary: AppColors.mint,
        surface: AppColors.surface,
      ),
      textTheme: base.textTheme.apply(
        fontFamily: 'Almarai',
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
    );
  }

  static const display = TextStyle(
    fontFamily: 'Almarai',
    fontSize: 27,
    height: 1.25,
    fontWeight: FontWeight.w800,
    color: Colors.white,
    letterSpacing: -0.4,
  );

  static const h2 = TextStyle(
    fontFamily: 'Almarai',
    fontSize: 18,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    letterSpacing: -0.2,
  );

  static const body = TextStyle(
    fontFamily: 'Almarai',
    fontSize: 13.5,
    height: 1.6,
    fontWeight: FontWeight.w400,
    color: AppColors.muted,
  );

  static const label = TextStyle(
    fontFamily: 'Almarai',
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: AppColors.muted,
    letterSpacing: 0.2,
  );

  static List<BoxShadow> get softShadow => const [
    BoxShadow(color: AppColors.shadow, blurRadius: 18, offset: Offset(0, 8)),
  ];
}
