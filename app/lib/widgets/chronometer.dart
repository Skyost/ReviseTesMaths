import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:revise_tes_maths/utils/utils.dart';

/// Measures the time spent on a series from its creation, to the second, until [stop] is called.
class Chronometer extends ValueNotifier<Duration> {
  /// Counts the elapsed seconds. [Timer.tick] also counts the periods missed while the app was busy.
  late final Timer _timer = Timer.periodic(const Duration(seconds: 1), (timer) => value = Duration(seconds: timer.tick));

  /// Creates and starts a new chronometer.
  Chronometer() : super(Duration.zero) {
    _timer;
  }

  /// Stops the chronometer, keeping its last value.
  void stop() => _timer.cancel();

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
}

/// Displays the time of a [Chronometer], such as `01:23`.
class ChronometerText extends StatelessWidget {
  /// The chronometer to display.
  final Chronometer chronometer;

  /// Creates a new chronometer text instance.
  const ChronometerText({
    super.key,
    required this.chronometer,
  });

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: chronometer,
    builder: (context, duration, _) => Text(duration.hms),
  );
}
