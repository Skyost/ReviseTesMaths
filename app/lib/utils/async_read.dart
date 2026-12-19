import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

/// Reads asynchronous providers from an event handler.
extension AsyncRead on WidgetRef {
  /// Keep an auto-disposed provider alive until its first result is available.
  Future<T> readOnce<T>(ProviderListenable<Future<T>> provider) async {
    final ProviderSubscription<Future<T>> subscription = listenManual(provider, (_, _) {});
    try {
      return await subscription.read();
    } finally {
      subscription.close();
    }
  }
}
