import 'package:flutter/services.dart';

import '../models/weather_location.dart';

class LocationFetchException implements Exception {
  const LocationFetchException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => message;
}

/// Bridges to MainActivity's native Android LocationManager channel.
/// Always show the in-app permission explanation dialog before calling this.
class LocationService {
  const LocationService();

  static const MethodChannel _channel = MethodChannel('com.example.stormsafe/location');

  Future<WeatherLocation> getCurrentDeviceLocation() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>('getCurrentLocation');
      if (result == null) {
        throw const LocationFetchException(
          'LOCATION_UNAVAILABLE',
          'Could not read device coordinates. Please select a city manually.',
        );
      }

      final lat = (result['latitude'] as num?)?.toDouble();
      final lon = (result['longitude'] as num?)?.toDouble();
      if (lat == null || lon == null || lat < -90 || lat > 90 || lon < -180 || lon > 180) {
        throw const LocationFetchException(
          'INVALID_COORDINATES',
          'Received incomplete coordinates. Please select a city manually.',
        );
      }

      return WeatherLocation(
        name: 'Current Location',
        region: '${lat.toStringAsFixed(2)}°, ${lon.toStringAsFixed(2)}°',
        country: 'GPS',
        latitude: lat,
        longitude: lon,
        isCurrentLocation: true,
      );
    } on PlatformException catch (e) {
      throw LocationFetchException(
        e.code,
        e.message ?? 'Location access unavailable. Please choose a city manually.',
      );
    } on MissingPluginException {
      throw const LocationFetchException(
        'UNSUPPORTED_PLATFORM',
        'Automatic location is available on Android devices. Please choose a city manually.',
      );
    }
  }
}
