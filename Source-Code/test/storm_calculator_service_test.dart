import 'package:flutter_test/flutter_test.dart';
import 'package:stormsafe/core/enums/storm_enums.dart';
import 'package:stormsafe/services/storm_calculator_service.dart';

void main() {
  const calculator = StormCalculatorService();

  group('StormCalculatorService', () {
    test('calculates distance accurately from flash-to-bang delay', () {
      expect(calculator.delayToKilometers(0), 0.0);
      expect(calculator.delayToKilometers(-4), 0.0);
      expect(calculator.delayToKilometers(10), closeTo(3.43, 0.001));
      expect(calculator.delayToKilometers(30), closeTo(10.29, 0.001));
      expect(calculator.kilometersToMiles(10.0), closeTo(6.21371, 0.001));
    });

    test('classifies risk tiers according to the 30-30 rule', () {
      expect(calculator.classifyRisk(5), StormRiskLevel.critical);
      expect(calculator.classifyRisk(9.9), StormRiskLevel.critical);
      expect(calculator.classifyRisk(10), StormRiskLevel.danger);
      expect(calculator.classifyRisk(19.9), StormRiskLevel.danger);
      expect(calculator.classifyRisk(20), StormRiskLevel.caution);
      expect(calculator.classifyRisk(30), StormRiskLevel.caution);
      expect(calculator.classifyRisk(30.1), StormRiskLevel.safe);
    });

    test('determines when the 30-minute all-clear timer should reset', () {
      expect(calculator.shouldResetAllClearTimer(12), isTrue);
      expect(calculator.shouldResetAllClearTimer(30), isTrue);
      expect(calculator.shouldResetAllClearTimer(35), isFalse);
    });

    test('detects approaching, receding, steady, and unknown storm trends', () {
      final t1 = DateTime(2026, 12, 31, 10, 0);
      final t2 = DateTime(2026, 12, 31, 10, 2);

      final single = [calculator.buildReading(delaySeconds: 20, recordedAt: t1)];
      expect(calculator.detectTrend(single), StormTrend.unknown);

      final approaching = [
        calculator.buildReading(delaySeconds: 12, recordedAt: t2),
        calculator.buildReading(delaySeconds: 20, recordedAt: t1),
      ];
      expect(calculator.detectTrend(approaching), StormTrend.approaching);

      final receding = [
        calculator.buildReading(delaySeconds: 28, recordedAt: t2),
        calculator.buildReading(delaySeconds: 20, recordedAt: t1),
      ];
      expect(calculator.detectTrend(receding), StormTrend.receding);

      final steady = [
        calculator.buildReading(delaySeconds: 20.5, recordedAt: t2),
        calculator.buildReading(delaySeconds: 20, recordedAt: t1),
      ];
      expect(calculator.detectTrend(steady), StormTrend.steady);
    });
  });
}
