import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

extension AsyncRead on WidgetRef {
  /// Keep an auto-disposed provider alive until its first result is available.
  Future<T> readOnce<T>(ProviderListenable<Future<T>> provider) async {
    final subscription = listenManual(provider, (_, _) {});
    try {
      return await subscription.read();
    } finally {
      subscription.close();
    }
  }
}
