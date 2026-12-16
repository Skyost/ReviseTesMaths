import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Prints an exception to the console.
void printException(Object? exception, [StackTrace? stackTrace]) {
  if (kDebugMode) {
    stderr.writeln(exception);
    stderr.writeln(stackTrace ?? StackTrace.current);
  }
}

/// Contains some useful random methods.
extension RanomUtils on Random {
  /// Returns a random element from [list].
  T randomElement<T>(List<T> list) => list[nextInt(list.length)];
}

/// Contains some useful color methods.
extension ColorUtils on Color {
  /// Returns a darker version of this color.
  Color darken([double amount = .1]) {
    assert(amount >= 0 && amount <= 1);

    HSLColor hsl = HSLColor.fromColor(this);
    HSLColor hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));

    return hslDark.toColor();
  }

  /// Returns a lighter version of this color.
  Color lighten([double amount = .1]) {
    assert(amount >= 0 && amount <= 1);

    HSLColor hsl = HSLColor.fromColor(this);
    HSLColor hslLight = hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));

    return hslLight.toColor();
  }
}

/// Contains some useful date time methods.
extension DateTimeUtils on DateTime {
  /// Returns the date without the time.
  DateTime withoutTime() => DateTime(year, month, day);

  /// Returns the date of yesterday.
  DateTime yesterday() => add(const Duration(days: -1));

  /// Returns the date formatted as `dd/mm/yyyy`.
  String dmy() => '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}/$year';
}

/// Contains some useful duration methods.
extension DurationUtils on Duration {
  /// Returns the duration formatted as `mm:ss` or `hh:mm:ss` after the first hour.
  String get hms {
    int minutes = inMinutes % Duration.minutesPerHour;
    int seconds = inSeconds % Duration.secondsPerMinute;
    String result = '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    if (inHours > 0) {
      result = '${inHours.toString().padLeft(2, '0')}:$result';
    }
    return result;
  }
}

/// Contains some useful iterable methods.
extension IterableUtils<T> on Iterable<T> {
  /// Returns the first element satisfying [test], or `null` if there are none.
  T? firstWhereOrNull(bool Function(T element) test) {
    for (var element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}

/// Contains some useful list methods.
extension ListUtils<T> on List<T> {
  /// Shuffles [list] in place and returns a `Map<int, int>` mapping original indices to new indices.
  Map<int, int> shuffleWithPermutation([Random? random]) {
    random ??= Random();
    List<int> permutation = List<int>.generate(length, (i) => i);

    for (int i = length - 1; i > 0; i--) {
      int j = random.nextInt(i + 1);

      T temp = this[i];
      this[i] = this[j];
      this[j] = temp;

      int tempIndex = permutation[i];
      permutation[i] = permutation[j];
      permutation[j] = tempIndex;
    }

    return {
      for (int newIndex = 0; newIndex < permutation.length; newIndex++) permutation[newIndex]: newIndex,
    };
  }
}
