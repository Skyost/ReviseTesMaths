import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/settings/settings.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/utils/grade_colors.dart';

/// Rebuild the theme only when its brightness, style or grade color changes.
/// Until a grade has been chosen, the logo's yellow is the accent.
final ProviderFamily<FThemeData, Brightness> appearanceProvider = Provider.autoDispose.family<FThemeData, Brightness>((ref, systemBrightness) {
  final Brightness brightness = switch (ref.watch(themeSettingsEntryProvider).value) {
    ThemeMode.dark => Brightness.dark,
    ThemeMode.light => Brightness.light,
    _ => systemBrightness,
  };
  final InterfaceStyle style = ref.watch(interfaceStyleProvider).value ?? interfaceStyleSetting.defaultValue;
  if (style != InterfaceStyle.modern) {
    return buildAppTheme(brightness, style: style);
  }
  final Color? color = ref.watch(currentGradeProvider.select((state) => state.value?.colors.background));
  return buildAppTheme(brightness, style: style, gradeColor: color ?? AppPalette.sun);
});
