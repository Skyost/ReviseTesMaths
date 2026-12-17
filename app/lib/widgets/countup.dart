import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:revise_tes_maths/utils/utils.dart';

/// A little utility class that allows to create countups.
class CountupController {
  /// Number of seconds to add.
  final int secondsToAdd;

  /// The countup listeners.
  final List<CountupListener> _listeners = [];

  /// Number of seconds to add currently (i.e. 0 if paused).
  int _currentSecondsToAdd;

  /// The current countup remaining time.
  Duration currentDuration;

  /// The current timer.
  Timer? _timer;

  /// Creates a new countup instance.
  CountupController({
    this.secondsToAdd = 1,
    this.currentDuration = Duration.zero,
  }) : _currentSecondsToAdd = secondsToAdd;

  /// Returns a copy of the instance listeners.
  List<CountupListener> get listeners => List<CountupListener>.from(_listeners);

  /// Adds a countup listener to this instance.
  void addListener(CountupListener listener) => _listeners.add(listener);

  /// Removes a countup listener from this instance.
  void removeListener(CountupListener listener) => _listeners.remove(listener);

  /// Clears all countup listeners from this instance.
  void clearListeners() => _listeners.clear();

  /// Starts the countup.
  void start() {
    if (_timer != null) {
      return;
    }
    _timer = Timer.periodic(
      Duration(seconds: secondsToAdd),
      (timer) {
        if (_currentSecondsToAdd == 0) {
          return;
        }

        int seconds = currentDuration.inSeconds + _currentSecondsToAdd;
        if (seconds <= 0) {
          cancel();
          for (CountupListener listener in listeners) {
            listener.onTick(Duration.zero);
          }
          return;
        }

        currentDuration = Duration(seconds: seconds);
        for (CountupListener listener in listeners) {
          listener.onTick(currentDuration);
        }
      },
    );
    for (CountupListener listener in listeners) {
      listener.onStarted();
    }
  }

  /// Returns whether this countup is started.
  bool get isStarted => _timer != null;

  /// Returns whether this countup is paused.
  bool get isPaused => _currentSecondsToAdd == 0;

  /// Resumes this countup.
  void resume() {
    _currentSecondsToAdd = secondsToAdd;
    for (CountupListener listener in listeners) {
      listener.onResumed();
    }
  }

  /// Pauses this countup.
  void pause() {
    _currentSecondsToAdd = 0;
    for (CountupListener listener in listeners) {
      listener.onPaused();
    }
  }

  /// Chancels this countup.
  void cancel({bool fromConstructor = false}) {
    _timer?.cancel();
    _timer = null;
    currentDuration = Duration.zero;
    _currentSecondsToAdd = secondsToAdd;
  }
}

/// Represents a countup listener that can react to various countup events.
mixin CountupListener {
  /// Triggered when the countup has started.
  void onStarted() {}

  /// Triggered when the countup has updated its current duration.
  void onTick(Duration currentDuration) {}

  /// Triggered when the countup has paused.
  void onPaused() {}

  /// Triggered when the countup has resumed.
  void onResumed() {}

  /// Triggered when the countup was cancelled.
  void onCancelled() {}
}

/// Allows to display a countup.
class CountupWidget extends StatefulWidget {
  /// The countup controller.
  final CountupController countupController;

  /// The widget text style.
  final TextStyle? textStyle;

  /// The widget text align.
  final TextAlign? textAlign;

  /// Creates a new countup widget instance.
  const CountupWidget({
    super.key,
    required this.countupController,
    this.textStyle,
    this.textAlign,
  });

  @override
  State<StatefulWidget> createState() => _CountupWidgetState();
}

/// The countup widget state.
class _CountupWidgetState extends State<CountupWidget> with AutomaticKeepAliveClientMixin, CountupListener {
  /// The countup current duration.
  Duration currentDuration = Duration.zero;

  @override
  void initState() {
    super.initState();

    currentDuration = widget.countupController.currentDuration;
    widget.countupController.addListener(this);
    if (!widget.countupController.isStarted) {
      widget.countupController.start();
    }
  }

  @override
  void didUpdateWidget(CountupWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    oldWidget.countupController.removeListener(this);
    currentDuration = widget.countupController.currentDuration;
    widget.countupController.addListener(this);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Text(
      currentDuration.hms,
      style: widget.textStyle,
      textAlign: widget.textAlign,
    );
  }

  @override
  void dispose() {
    widget.countupController.removeListener(this);
    super.dispose();
  }

  @override
  void onTick(Duration currentDuration) {
    if (mounted) {
      setState(() => this.currentDuration = currentDuration);
    }
  }

  @override
  bool get wantKeepAlive => currentDuration != Duration.zero;
}
