import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/utils/platform.dart';

/// The app's Zinc palette, formerly provided by Forui.
final appThemes = (
  light: FThemeData(
    touch: !currentPlatform.isDesktop,
    colors: FColors.neutralLight.copyWith(
      foreground: const Color(0xFF09090B),
      primary: const Color(0xFF18181B),
      secondary: const Color(0xFFF4F4F5),
      secondaryForeground: const Color(0xFF18181B),
      muted: const Color(0xFFF4F4F5),
      mutedForeground: const Color(0xFF71717A),
      destructive: const Color(0xFFEF4444),
      error: const Color(0xFFEF4444),
      border: const Color(0xFFE4E4E7),
    ),
  ),
  dark: FThemeData(
    touch: !currentPlatform.isDesktop,
    colors: FColors.neutralDark.copyWith(
      background: const Color(0xFF09090B),
      card: const Color(0xFF09090B),
      primary: const Color(0xFFFAFAFA),
      primaryForeground: const Color(0xFF18181B),
      secondary: const Color(0xFF27272A),
      muted: const Color(0xFF27272A),
      mutedForeground: const Color(0xFFA1A1AA),
      destructive: const Color(0xFF7F1D1D),
      error: const Color(0xFF7F1D1D),
      border: const Color(0xFF27272A),
    ),
  ),
);
