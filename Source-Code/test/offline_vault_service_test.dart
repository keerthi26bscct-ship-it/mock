import 'package:flutter_test/flutter_test.dart';
import 'package:stormsafe/models/live_weather_data.dart';
import 'package:stormsafe/services/offline_vault_service.dart';

void main() {
  group('OfflineVaultService', () {
    test('reports essential safety guides, rules, helplines and checklist offline', () {
      const vault = OfflineVaultService(null);
      final status = vault.readStatus(
        checklistCountOverride: 19,
        personalContactsCountOverride: 2,
      );

      expect(status.guidesCount, greaterThanOrEqualTo(8));
      expect(status.dosCount, 8);
      expect(status.dontsCount, 8);
      expect(status.emergencyNumbersCount, greaterThanOrEqualTo(4));
      expect(status.checklistCount, 19);
      expect(status.personalContactsCount, 2);
    });
  });

  group('LiveWeatherData local cache', () {
    test('round-trips cached weather JSON cleanly', () {
      final now = DateTime(2026, 12, 31, 11, 30);
      final original = LiveWeatherData(
        temperatureC: 25.0,
        humidityPercent: 78,
        windKmh: 22.5,
        precipitationMm: 3.2,
        weatherCode: 95,
        conditionLabel: 'Thunderstorm',
        fetchedAt: now,
        isDay: true,
      );

      final restored = LiveWeatherData.fromJson(original.toJson());
      expect(restored.temperatureC, 25.0);
      expect(restored.humidityPercent, 78);
      expect(restored.windKmh, 22.5);
      expect(restored.weatherCode, 95);
      expect(restored.isThunderstorm, isTrue);
      expect(restored.fetchedAt, now);
    });
  });
}
