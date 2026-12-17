import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_theme_extension.dart';

/// Work-Force theme.
///
/// Colours come unchanged from [AppColorsExtension]; the refresh changes type
/// (Space Grotesk headings, Inter body, Noto Sans Ethiopic for Amharic) and
/// component shape (rounder cards, pill chips, soft sheets, bottom tab bar).
class AppTheme {
  AppTheme._();

  static ThemeData light(Locale? locale) => _build(AppColorsExtension.light, Brightness.light, locale);

  static ThemeData dark(Locale? locale) => _build(AppColorsExtension.dark, Brightness.dark, locale);

  static const double radiusCard = 22;
  static const double radiusControl = 16;
  static const double radiusSheet = 28;

  static TextTheme _textTheme(bool isAmharic) {
    if (isAmharic) return GoogleFonts.notoSansEthiopicTextTheme();
    final body = GoogleFonts.interTextTheme();
    TextStyle display(TextStyle? base, {double tracking = -0.6}) =>
        GoogleFonts.spaceGrotesk(textStyle: base, fontWeight: FontWeight.w700, letterSpacing: tracking);
    return body.copyWith(
      displayLarge: display(body.displayLarge, tracking: -1.6),
      displayMedium: display(body.displayMedium, tracking: -1.2),
      displaySmall: display(body.displaySmall, tracking: -1.0),
      headlineLarge: display(body.headlineLarge, tracking: -0.9),
      headlineMedium: display(body.headlineMedium, tracking: -0.8),
      headlineSmall: display(body.headlineSmall, tracking: -0.6),
      titleLarge: display(body.titleLarge, tracking: -0.3),
    );
  }

  static ThemeData _build(AppColorsExtension colors, Brightness brightness, Locale? locale) {
    final isAmharic = locale?.languageCode == 'am';
    final textTheme = _textTheme(isAmharic);
    final bodyFamily = isAmharic ? GoogleFonts.notoSansEthiopic().fontFamily : GoogleFonts.inter().fontFamily;
    final displayFamily = isAmharic ? GoogleFonts.notoSansEthiopic().fontFamily : GoogleFonts.spaceGrotesk().fontFamily;
    final onPrimary = brightness == Brightness.light ? Colors.white : const Color(0xFF0F172A);

    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: onPrimary,
      secondary: colors.primaryDark,
      onSecondary: Colors.white,
      error: colors.error,
      onError: Colors.white,
      surface: colors.surface,
      onSurface: colors.textPrimary,
    );

    final controlShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusControl));

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.background,
      textTheme: textTheme.apply(
        bodyColor: colors.textPrimary,
        displayColor: colors.textPrimary,
      ),
      fontFamily: bodyFamily,
      fontFamilyFallback: const ['Roboto', 'Arial'],
      extensions: [colors],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: isAmharic ? 0 : -0.4,
          color: colors.textPrimary,
          fontFamily: displayFamily,
        ),
        shape: Border(bottom: BorderSide(color: colors.border.withValues(alpha: 0.6))),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(radiusCard)),
          side: BorderSide(color: colors.border),
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        width: 304,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(right: Radius.circular(radiusSheet)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        indicatorColor: colors.primary.withValues(alpha: brightness == Brightness.light ? 0.14 : 0.22),
        indicatorShape: const StadiumBorder(),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(size: 22, color: selected ? colors.primary : colors.textSecondary);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? colors.textPrimary : colors.textSecondary,
            fontFamily: bodyFamily,
          );
        }),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colors.primary,
        unselectedLabelColor: colors.textSecondary,
        indicatorColor: colors.primary,
        dividerColor: colors.border,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: BorderSide(color: colors.primary, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: onPrimary,
          elevation: 0,
          minimumSize: const Size.fromHeight(54),
          shape: controlShape,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: onPrimary,
          minimumSize: const Size(64, 48),
          shape: controlShape,
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.textPrimary,
          minimumSize: const Size(64, 48),
          side: BorderSide(color: colors.border, width: 1.4),
          shape: controlShape,
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.primary,
          shape: controlShape,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          side: WidgetStatePropertyAll(BorderSide(color: colors.border)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? colors.textPrimary : colors.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? colors.background : colors.textPrimary,
          ),
          iconColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? colors.background : colors.textPrimary,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: StadiumBorder(side: BorderSide(color: colors.border)),
        side: BorderSide(color: colors.border),
        backgroundColor: colors.surface,
        selectedColor: colors.primary.withValues(alpha: 0.14),
        labelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: colors.textPrimary, fontFamily: bodyFamily),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.background,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: colors.background,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(radiusSheet)),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: colors.textPrimary,
          fontFamily: displayFamily,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.textPrimary,
        contentTextStyle: TextStyle(color: colors.background, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: bodyFamily),
        actionTextColor: brightness == Brightness.light ? const Color(0xFF93C5FD) : colors.primaryDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusControl)),
        elevation: 0,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          side: BorderSide(color: colors.border),
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusControl)),
        iconColor: colors.textSecondary,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: colors.primary),
      badgeTheme: BadgeThemeData(backgroundColor: colors.error, textColor: Colors.white),
      dividerColor: colors.border,
      dividerTheme: DividerThemeData(color: colors.border, thickness: 1),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      tooltipTheme: const TooltipThemeData(waitDuration: Duration(milliseconds: 450)),
    );
  }
}
