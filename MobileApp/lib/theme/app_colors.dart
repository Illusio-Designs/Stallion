import 'package:flutter/material.dart';

/// Colors aligned with IntenseFocus Frontend `src/app/globals.css` tokens.
/// Light theme: white surfaces, near-black primary.
class AppColors {
  // ---- Brand (monochrome) ----
  static const Color primary = Color(0xFF16171D);
  static const Color primary50 = Color(0xFFF3F4F5); // --color-primary-soft
  static const Color primary100 = Color(
    0xFFE8E9EA,
  ); // --color-primary-soft-hover
  static const Color primary200 = Color(0xFFD0D1D4);
  static const Color primary300 = Color(0xFF9A9BA0);
  static const Color primary400 = Color(0xFF2B2D38); // --color-primary-hover
  static const Color primary500 = Color(0xFF16171D); // --color-primary
  static const Color primary600 = Color(0xFF101116);
  static const Color primary700 = Color(0xFF0B0C10); // --color-primary-active
  static const Color primary800 = Color(0xFF08090C);
  static const Color primary900 = Color(0xFF050506);
  static const Color primary950 = Color(0xFF030304);

  // ---- Semantic surfaces / text (website light theme) ----
  static const Color background = Color(0xFFFAFAFA); // --color-bg / grey-50
  static const Color surface = Color(0xFFFFFFFF); // --color-surface
  static const Color surfaceMuted = Color(0xFFF4F4F5); // --color-surface-muted
  static const Color border = Color(0xFFE9EAEB); // --color-border
  static const Color borderStrong = Color(0xFFDCDDDF); // --color-border-strong
  static const Color text = Color(0xFF16171D); // --color-text
  static const Color textMuted = Color(0xFF6A6B6F); // --color-text-muted
  static const Color textSubtle = Color(0xFF909194); // --color-text-subtle
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ---- Status ----
  static const Color error = Color(0xFFD92D20);
  static const Color errorSoft = Color(0xFFFDECEA);
  static const Color success = Color(0xFF0F7D55);
  static const Color successSoft = Color(0xFFE7F4EE);
  static const Color warning = Color(0xFFB45309);
  static const Color warningSoft = Color(0xFFFBE7D6);

  static const Color white05 = Color(0x0DFFFFFF);
  static const Color white10 = Color(0x1AFFFFFF);
  static const Color white20 = Color(0x33FFFFFF);
  static const Color white40 = Color(0x66FFFFFF);
  static const Color white60 = Color(0x99FFFFFF);
  static const Color white80 = Color(0xCCFFFFFF);
  static const Color white90 = Color(0xE6FFFFFF);
  static const Color white100 = Color(0xFFFFFFFF);

  static const Color black05 = Color(0x0D000000);
  static const Color black10 = Color(0x1A000000);
  static const Color black20 = Color(0x33000000);
  static const Color black40 = Color(0x66000000);
  static const Color black60 = Color(0x99000000);
  static const Color black80 = Color(0xCC000000);
  static const Color black90 = Color(0xE6000000);
  static const Color black100 = Color(0xFF000000);

  static const Color grey50 = Color(0xFFFAFAFA);
  static const Color grey100 = Color(0xFFF4F4F5);
  static const Color grey200 = Color(0xFFE9EAEB);
  static const Color grey300 = Color(0xFFDCDDDF);
  static const Color grey400 = Color(0xFFC0C1C4);
  static const Color grey500 = Color(0xFF909194);
  static const Color grey600 = Color(0xFF6A6B6F);
  static const Color grey700 = Color(0xFF48494D);
  static const Color grey800 = Color(0xFF2B2C30);
  static const Color grey900 = Color(0xFF161718);
  static const Color grey950 = Color(0xFF0B0C10);
}
