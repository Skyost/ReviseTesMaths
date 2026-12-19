import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/env.dart';
import 'package:revise_tes_maths/model/settings/settings.dart';
import 'package:revise_tes_maths/utils/platform.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// A build without a public DSN has neither an SDK instance nor a switch.
final Provider<ErrorReporting> errorReportingProvider = Provider((ref) => ErrorReporting(Env.sentryDsn));

/// Wait for the saved choice without delaying the first frame.
final errorReportingSettingsProvider = Provider<void>((ref) {
  final ErrorReporting reporting = ref.watch(errorReportingProvider);
  if (!reporting.isConfigured) {
    return;
  }
  ref.listen(enableErrorReportingSettingsEntryProvider, (_, setting) => reporting.setEnabled(setting.value == true), fireImmediately: true);
  ref.onDispose(() => reporting.setEnabled(false));
});

/// Owns the SDK for the lifetime of the app, independently of the settings page.
class ErrorReporting {
  final String _dsn;
  final Future<void> Function(FlutterOptionsConfiguration) _initialize;
  final Future<void> Function() _close;
  Future<void> _pending = Future.value();
  bool _enabled = false;
  bool _running = false;

  /// Creates the reporting service with the DSN supplied at build time.
  ErrorReporting(
    String dsn, {
    this._initialize = SentryFlutter.init,
    this._close = Sentry.close,
  }) : _dsn = dsn.trim();

  /// Ignore missing or malformed build configuration.
  late final bool isConfigured = _hasPublicDsn();

  bool _hasPublicDsn() {
    final Uri? uri = Uri.tryParse(_dsn);
    if (uri == null || !{'https', 'http'}.contains(uri.scheme) || uri.host.isEmpty || uri.hasQuery || uri.hasFragment) {
      return false;
    }
    return RegExp(r'^\w+$').hasMatch(uri.userInfo) && RegExp(r'^\d+$').hasMatch(uri.pathSegments.lastOrNull ?? '');
  }

  /// Block outgoing events immediately, then serialize SDK startup and shutdown.
  Future<void> setEnabled(bool enabled) {
    _enabled = enabled && isConfigured;
    return _pending = _pending.then((_) async {
      final bool start = _enabled;
      if (start == _running) {
        return;
      }
      try {
        if (start) {
          try {
            await _initialize(_configure);
          } catch (_) {
            // Some handlers may have been installed before initialization failed.
            await _close();
            rethrow;
          }
        } else {
          await _close();
        }
        _running = start;
      } catch (error, stackTrace) {
        developer.log('Could not update error reporting.', error: error, stackTrace: stackTrace);
      }
    });
  }

  void _configure(SentryFlutterOptions options) {
    options
      ..dsn = _dsn
      ..debug = false
      ..sendDefaultPii = false
      ..sendClientReports = false
      ..enableAutoSessionTracking = false
      ..enableAutoPerformanceTracing = false
      ..enableFramesTracking = false
      ..enableNativeTraceSync = false
      ..enableUserInteractionTracing = false
      ..enableUserInteractionBreadcrumbs = false
      ..enableAutoNativeBreadcrumbs = false
      ..enablePrintBreadcrumbs = false
      ..maxBreadcrumbs = 0
      // Avoid restarting a native C crash handler when toggling the setting.
      ..enableNativeCrashHandling = currentPlatform != Platform.linux && currentPlatform != Platform.windows
      ..beforeSend = _beforeSend;
    options.beforeSendLog = (_, _) => null;
    options.beforeSendMetric = (_, _) => null;
  }

  /// Exception messages and Flutter diagnostics can contain answers or custom questions.
  SentryEvent? _beforeSend(SentryEvent event, Hint hint) {
    final List<SentryException>? exceptions = event.exceptions;
    if (!_enabled || exceptions == null || exceptions.isEmpty) {
      return null;
    }
    hint.attachments.clear();
    hint.screenshot = null;
    hint.viewHierarchy = null;
    return SentryEvent(
      eventId: event.eventId,
      timestamp: event.timestamp,
      level: event.level,
      sdk: event.sdk,
      platform: event.platform,
      release: event.release,
      dist: event.dist,
      environment: event.environment,
      tags: {'platform': currentPlatform.name},
      exceptions: [
        for (final exception in exceptions)
          SentryException(
            type: exception.type,
            value: null,
            mechanism: switch (exception.mechanism) {
              null => null,
              final Mechanism mechanism => Mechanism(type: mechanism.type, handled: mechanism.handled),
            },
            stackTrace: exception.stackTrace,
          ),
      ],
    );
  }
}
