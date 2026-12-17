import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Rebrand type roles.
///
/// - Display: Space Grotesk for Latin headings, Noto Sans Ethiopic for Amharic.
/// - Mono: JetBrains Mono with tabular figures for clocks, durations and counts,
///   so ticking numbers never shift width.
class AppType {
  AppType._();

  static bool _isAmharic(BuildContext context) =>
      Localizations.maybeLocaleOf(context)?.languageCode == 'am';

  static TextStyle display(
    BuildContext context, {
    double size = 28,
    FontWeight weight = FontWeight.w700,
    Color? color,
    double height = 1.08,
  }) {
    if (_isAmharic(context)) {
      return GoogleFonts.notoSansEthiopic(fontSize: size, fontWeight: weight, color: color, height: height * 1.12);
    }
    return GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: size >= 24 ? -0.03 * size : -0.2,
    );
  }

  static TextStyle mono({
    double size = 16,
    FontWeight weight = FontWeight.w600,
    Color? color,
    double height = 1.05,
    double? letterSpacing,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing ?? (size >= 24 ? -0.04 * size : 0),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// Small upper-case mono label, e.g. "THU 17 DEC · IN SHIFT".
  static TextStyle eyebrow({Color? color, double size = 11.5}) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      fontWeight: FontWeight.w600,
      color: color,
      letterSpacing: 1.1,
      height: 1.2,
    );
  }
}
