import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:revise_tes_maths/model/settings/entry.dart';

/// The interface style is independent of the system, light or dark theme.
enum InterfaceStyle { notebook, grade }

const interfaceStyleKey = 'interfaceStyle';

final interfaceStyleProvider = enumSettingsEntry(interfaceStyleKey, InterfaceStyle.notebook, InterfaceStyle.values);
final themeSettingsEntryProvider = enumSettingsEntry('theme', ThemeMode.system, ThemeMode.values);
