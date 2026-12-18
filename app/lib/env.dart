import 'package:envied/envied.dart';

part 'env.g.dart';

/// Local configuration with optional overrides at compile time.
@envied
abstract final class Env {
  @EnviedField(varName: 'SENTRY_DSN', defaultValue: '')
  static const String sentryDsn = String.fromEnvironment('SENTRY_DSN', defaultValue: _Env.sentryDsn);
}
