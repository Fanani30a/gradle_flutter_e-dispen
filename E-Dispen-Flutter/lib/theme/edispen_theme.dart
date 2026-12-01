import 'package:material_ui/material_ui.dart';

class EDispenColors {
  EDispenColors._();

  static const Color crimson = Color(0xFFE12525);
  static const Color crimsonDark = Color(0xFFC81E1E);
  static const Color crimsonBarEnd = Color(0xFFCF1E1E);
  static const Color roseSoft = Color(0xFFFEF2F2);
  static const Color roseTint = Color(0xFFFDE8E8);
  static const Color roseIconActive = Color(0xFFFBD5D5);
  static const Color roseBorder = Color(0xFFFECACA);
  static const Color greenDot = Color(0xFF22C55E);
  static const Color background = Color(0xFFF4F6F9);
  static const Color inputBg = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF18181B);
  static const Color textMuted = Color(0xFF64748B);
  static const Color borderSubtle = Color(0xFFE9EDF3);
  static const Color inputBorder = Color(0xFFE2E8F0);

  static const Color waitingBg = Color(0xFFFEF3C7);
  static const Color waitingText = Color(0xFFB45309);
  static const Color approvedBg = Color(0xFFDCFCE7);
  static const Color approvedText = Color(0xFF15803D);
  static const Color rejectedBg = Color(0xFFFEE2E2);
  static const Color rejectedText = Color(0xFFDC2626);
  static const Color cancelledBg = Color(0xFFF1F5F9);
  static const Color cancelledText = Color(0xFF475569);
}

ThemeData buildEDispenTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: EDispenColors.crimson,
    brightness: Brightness.light,
  ).copyWith(
    primary: EDispenColors.crimson,
    onPrimary: Colors.white,
    primaryContainer: EDispenColors.roseTint,
    onPrimaryContainer: EDispenColors.crimsonDark,
    secondary: const Color(0xFF334155),
    onSecondary: Colors.white,
    surface: EDispenColors.surface,
    onSurface: EDispenColors.textDark,
    outline: EDispenColors.borderSubtle,
    error: EDispenColors.rejectedText,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: EDispenColors.background,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: EDispenColors.inputBg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: EDispenColors.inputBorder, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: EDispenColors.inputBorder, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: EDispenColors.crimson, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
  );
}
