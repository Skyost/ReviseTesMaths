import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

/// The app has a single window, shared by every route.
final desktopWindowProvider = FutureProvider<Window?>((ref) async {
  // The Linux and Windows runners show their window on the first frame.
  await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
  const WindowManager manager = WindowManager.instance;
  final Window? window = manager.getCurrent() ?? manager.getAll().singleOrNull;
  if (window != null) {
    window.titleBarStyle = TitleBarStyle.hidden;
    if (!kDebugMode) {
      window.center();
    }
    window.show();
    window.focus();
  }
  return window;
});
