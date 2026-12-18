import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The bundled fonts with their license file. Flutter only collects the licenses of the packages.
const Map<String, String> _kFontLicenses = {
  'Caveat': 'assets/licenses/caveat.txt',
  'Luckiest Guy': 'assets/licenses/luckiest-guy.txt',
  'Nunito': 'assets/licenses/nunito.txt',
};

/// Adds the licenses of the bundled fonts to the license page. They are only read when the page opens.
void registerFontLicenses() => LicenseRegistry.addLicense(() async* {
  for (final MapEntry(key: font, value: asset) in _kFontLicenses.entries) {
    yield LicenseEntryWithLineBreaks([font], await rootBundle.loadString(asset));
  }
});
