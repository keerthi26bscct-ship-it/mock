import 'package:flutter_test/flutter_test.dart';
import 'package:stormsafe/models/live_weather_data.dart';
import 'package:stormsafe/models/official_weather_alert.dart';
import 'package:stormsafe/models/weather_location.dart';

void main() {
  group('LiveWeatherData', () {
    test('parses Open-Meteo current thunderstorm response accurately', () {
      final parsed = LiveWeatherData.fromOpenMeteoJson({
        'current': {
          'temperature_2m': 26.4,
          'relative_humidity_2m': 82,
          'precipitation': 8.5,
          'weather_code': 95,
          'wind_speed_10m': 31.2,
          'is_day': 0,
        },
      });

      expect(parsed.temperatureC, closeTo(26.4, 0.01));
      expect(parsed.humidityPercent, 82);
      expect(parsed.windKmh, closeTo(31.2, 0.01));
      expect(parsed.isThunderstorm, isTrue);
      expect(parsed.conditionLabel, 'Thunderstorm');
      expect(parsed.rainIntensityLabel, 'Heavy');
      expect(parsed.isDay, isFalse);
    });

    test('describes WMO weather codes cleanly', () {
      expect(LiveWeatherData.describeWmoCode(0), 'Clear Sky');
      expect(LiveWeatherData.describeWmoCode(61), 'Light Rain');
      expect(LiveWeatherData.describeWmoCode(96), 'Severe Thunderstorm with Hail');
    });
  });

  group('OfficialWeatherAlert', () {
    test('classifies NWS warning, watch, and normal tiers', () {
      final warning = OfficialWeatherAlert.fromNwsFeature({
        'id': 'urn:oid:1',
        'properties': {
          'event': 'Severe Thunderstorm Warning',
          'severity': 'Severe',
          'headline': 'Severe Thunderstorm Warning issued',
          'instruction': 'Move to an interior room immediately.',
          'areaDesc': 'Cook County, IL',
          'effective': '2026-12-31T10:00:00Z',
          'expires': '2026-12-31T11:00:00Z',
        },
      });

      expect(warning.tier, OfficialAlertTier.warning);
      expect(warning.isThunderstormRelated, isTrue);
      expect(warning.areaDesc, 'Cook County, IL');
      expect(warning.effective, isNotNull);
      expect(warning.expires, isNotNull);

      expect(
        OfficialWeatherAlert.classifyTier(
          event: 'Severe Thunderstorm Watch',
          severity: 'Moderate',
        ),
        OfficialAlertTier.watch,
      );
      expect(
        OfficialWeatherAlert.classifyTier(
          event: 'Special Weather Statement',
          severity: 'Minor',
        ),
        OfficialAlertTier.normal,
      );
    });
  });

  group('WeatherLocation', () {
    test('round-trips through JSON cleanly', () {
      const city = WeatherLocation(
        name: 'Coimbatore',
        region: 'Tamil Nadu',
        country: 'India',
        latitude: 11.0168,
        longitude: 76.9558,
      );

      final restored = WeatherLocation.fromJson(city.toJson());
      expect(restored.name, 'Coimbatore');
      expect(restored.region, 'Tamil Nadu');
      expect(restored.country, 'India');
      expect(restored.latitude, closeTo(11.0168, 0.0001));
      expect(restored.longitude, closeTo(76.9558, 0.0001));
      expect(restored.displayLabel, 'Coimbatore, Tamil Nadu');
    });
  });
}
