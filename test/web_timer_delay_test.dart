import 'package:flutter_test/flutter_test.dart';
import 'package:orbitask/services/web_timer_delay.dart';

void main() {
  group('nextWebTimerStep', () {
    test('un recordatorio cercano se programa de una vez', () {
      const remaining = Duration(days: 3, hours: 2);
      expect(nextWebTimerStep(remaining), remaining);
    });

    test('un recordatorio lejano se trocea en tramos seguros', () {
      // 06/03/2027 visto desde el 10/12/2026: unos 86 días.
      const remaining = Duration(days: 86);
      expect(nextWebTimerStep(remaining), maxWebTimerDelay);
    });

    test('ningún tramo supera el límite de setTimeout (2^31-1 ms)', () {
      const setTimeoutMax = Duration(milliseconds: 0x7fffffff);
      expect(maxWebTimerDelay < setTimeoutMax, isTrue);
      expect(
        nextWebTimerStep(const Duration(days: 400)) < setTimeoutMax,
        isTrue,
      );
    });
  });
}
