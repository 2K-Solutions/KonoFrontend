import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF971746);
  static const background = Color(0xFFFFFFFF);
  static const textDark = Color(0xFF1A1A1A);
  static const textMuted = Color(0xFF6B6B6B);
  static const border = Color(0xFFE0E0E0);
  static const error = Color(0xFFDC2626);
  static const success = Color(0xFF16A34A);
  static const danger = Color(0xFFDC2626);
  static const primaryDark = Color(0xFF7E113A);
  static const primaryMedium = Color(0xFF9A1848);
  static const primaryLight = Color(0xFFA72255);
  static const primaryShade = Color(0xFF8B1440);
  static const surface = Color(0xFFF7F4F5);
  static const tileLight = Color(0xFFFAFAFB);
  static const tileShade = Color(0xFFF3F3F5);
  static const textSoft = Color(0xFF3B3236);
  static const tileActive = Color(0xFFF5F5F7);
  static const tileActiveShade = Color(0xFFECECEF);
  static const iconDisabled = Color(0xFFCFC7CB);
  static const noteFill = Color(0xFFFBEFF4);
  static const fieldBorder = Color(0xFFE4DFE1);
  static const fieldHint = Color(0xFFA59CA0);
  static const iconMuted = Color(0xFFA59CA0);
  static const noteText = Color(0xFF7A5966);
  static const headerButton = Color(0x29FFFFFF);
  static const selectedBorder = Color(0x73971746);
}

class AppGradients {
  const AppGradients._();

  static const header = LinearGradient(
    begin: Alignment(-0.74, -3.4),
    end: Alignment(0.74, 3.4),
    colors: [AppColors.primaryLight, AppColors.primaryMedium, AppColors.primaryShade],
    stops: [0, 0.45, 1],
  );

  static const panel = LinearGradient(
    begin: Alignment(-0.35, -1),
    end: Alignment(0.35, 1),
    colors: [AppColors.primaryLight, AppColors.primaryMedium, AppColors.primaryShade],
    stops: [0, 0.45, 1],
  );

  static const iconTile = LinearGradient(
    begin: Alignment(-0.8, -1.14),
    end: Alignment(0.8, 1.14),
    colors: [AppColors.tileLight, AppColors.tileShade],
  );

  static const iconTileActive = LinearGradient(
    begin: Alignment(-0.8, -1.14),
    end: Alignment(0.8, 1.14),
    colors: [AppColors.tileActive, AppColors.tileActiveShade],
  );

  static const action = LinearGradient(
    begin: Alignment(-0.8, -1.14),
    end: Alignment(0.8, 1.14),
    colors: [AppColors.primaryLight, AppColors.primary, AppColors.primaryShade],
    stops: [0, 0.6, 1],
  );
}

class AppShadows {
  const AppShadows._();

  static const card = [BoxShadow(color: Color(0x0F000000), blurRadius: 8, offset: Offset(0, 3))];

  static const row = [BoxShadow(color: Color(0x0D000000), blurRadius: 6, offset: Offset(0, 2))];

  static const selectedRow = [
    BoxShadow(color: Color(0x1A971746), blurRadius: 8, offset: Offset(0, 3)),
  ];
}

class AppTextStyles {
  const AppTextStyles._();

  static const fontFamily = 'Inter';

  static const button = TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700);

  static const sectionLabel = TextStyle(
    color: AppColors.primaryDark,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
  );
}

class AppShapes {
  const AppShapes._();

  static const tile = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14)));

  static const dialog = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(24)));
}

class AppDecorations {
  const AppDecorations._();

  static final BoxDecoration card = BoxDecoration(
    color: Colors.white,
    border: Border.all(color: AppColors.border),
    borderRadius: BorderRadius.circular(8),
  );

  static const BoxDecoration bottomBar = BoxDecoration(
    color: Colors.white,
    border: Border(top: BorderSide(color: AppColors.border)),
  );

  static const BoxDecoration raisedBottomBar = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  );

  static const BoxDecoration joinedBottomBar = BoxDecoration(color: Colors.white);

  static const BoxDecoration searchPanel = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
  );
}

final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  fontFamily: AppTextStyles.fontFamily,
  scaffoldBackgroundColor: AppColors.background,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    error: AppColors.error,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
    elevation: 0,
    centerTitle: false,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(72),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      textStyle: AppTextStyles.button.copyWith(
        fontWeight: FontWeight.w800,
        fontSize: 18,
        letterSpacing: 0.5,
      ),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    labelStyle: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600),
  ),
  textTheme: const TextTheme(
    headlineSmall: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textDark),
    bodyMedium: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w400),
  ),
);
