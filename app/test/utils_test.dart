import 'package:flutter_test/flutter_test.dart';
import 'package:revise_tes_maths/utils/utils.dart';

void main() {
  test('The timer rolls seconds over every minute', () {
    expect(Duration.zero.hms, '00:00');
    expect(const Duration(seconds: 59).hms, '00:59');
    expect(const Duration(minutes: 1).hms, '01:00');
    expect(const Duration(minutes: 2, seconds: 18).hms, '02:18');
  });

  test('The timer rolls minutes over every hour', () {
    expect(const Duration(minutes: 59, seconds: 59).hms, '59:59');
    expect(const Duration(hours: 1).hms, '01:00:00');
    expect(const Duration(hours: 1, minutes: 2, seconds: 3).hms, '01:02:03');
  });
}
