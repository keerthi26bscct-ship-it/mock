import 'dart:convert';

import '../models/live_weather_data.dart';
import '../models/official_weather_alert.dart';
import '../models/weather_location.dart';
import 'weather_http_client.dart';

class OfficialAlertsFetchResult {
  const OfficialAlertsFetchResult({
    required this.alerts,
    required this.coverageAvailable,
    this.statusNote,
  });

  final List<OfficialWeatherAlert> alerts;
  final bool coverageAvailable;
  final String? statusNote;
}

class WeatherApiService {
  const WeatherApiService();

  static const Map<String, String> _nwsHeaders = {
    'Accept': 'application/geo+json',
    'User-Agent': 'StormSafeApp/1.0 (https://example.com/stormsafe)',
  };

  Future<LiveWeatherData> fetchCurrentWeather(WeatherLocation location) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': location.latitude.toStringAsFixed(4),
      'longitude': location.longitude.toStringAsFixed(4),
      'current': 'temperature_2m,relative_humidity_2m,precipitation,weather_code,wind_speed_10m,is_day',
      'timezone': 'auto',
    });

    final raw = await getJsonText(uri);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return LiveWeatherData.fromOpenMeteoJson(decoded);
  }

  Future<List<WeatherLocation>> searchLocations(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];

    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': trimmed,
      'count': '8',
      'language': 'en',
      'format': 'json',
    });

    final raw = await getJsonText(uri);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final results = decoded['results'] as List<dynamic>? ?? const [];

    return results.whereType<Map>().map((entry) {
      final map = Map<String, dynamic>.from(entry);
      return WeatherLocation(
        name: map['name'] as String? ?? trimmed,
        region: map['admin1'] as String? ?? '',
        country: map['country'] as String? ?? '',
        latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      );
    }).toList();
  }

  /// Fetches real official active weather alerts from api.weather.gov (US NWS).
  /// Never fabricates alerts for unsupported regions or offline states.
  Future<OfficialAlertsFetchResult> fetchOfficialAlerts(WeatherLocation location) async {
    final point =
        '${location.latitude.toStringAsFixed(4)},${location.longitude.toStringAsFixed(4)}';
    final uri = Uri.https('api.weather.gov', '/alerts/active', {'point': point});

    try {
      final raw = await getJsonText(uri, headers: _nwsHeaders);
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final features = decoded['features'] as List<dynamic>? ?? const [];
      final alerts = features
          .whereType<Map>()
          .map((item) => OfficialWeatherAlert.fromNwsFeature(Map<String, dynamic>.from(item)))
          .toList();

      return OfficialAlertsFetchResult(
        alerts: alerts,
        coverageAvailable: true,
      );
    } on UnsupportedError catch (err) {
      return OfficialAlertsFetchResult(
        alerts: const [],
        coverageAvailable: false,
        statusNote: err.message,
      );
    } catch (_) {
      return const OfficialAlertsFetchResult(
        alerts: [],
        coverageAvailable: false,
        statusNote:
            'Official NWS alerts are available for US locations when online. Check your local meteorological authority outside the US.',
      );
    }
  }
}
