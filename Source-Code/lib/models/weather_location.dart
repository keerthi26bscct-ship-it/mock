class WeatherLocation {
  const WeatherLocation({
    required this.name,
    required this.region,
    required this.country,
    required this.latitude,
    required this.longitude,
    this.isCurrentLocation = false,
  });

  final String name;
  final String region;
  final String country;
  final double latitude;
  final double longitude;
  final bool isCurrentLocation;

  String get displayLabel {
    if (isCurrentLocation) {
      return name.isEmpty ? 'Current Location' : name;
    }
    final parts = [name, if (region.isNotEmpty && region != name) region];
    return parts.join(', ');
  }

  String get subtitleLabel {
    final parts = [
      if (region.isNotEmpty && region != name) region,
      if (country.isNotEmpty) country,
    ];
    return parts.join(', ');
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'region': region,
        'country': country,
        'latitude': latitude,
        'longitude': longitude,
        'isCurrentLocation': isCurrentLocation,
      };

  factory WeatherLocation.fromJson(Map<String, dynamic> json) => WeatherLocation(
        name: json['name'] as String? ?? 'Unknown Location',
        region: json['region'] as String? ?? '',
        country: json['country'] as String? ?? '',
        latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
        isCurrentLocation: json['isCurrentLocation'] as bool? ?? false,
      );

  static const List<WeatherLocation> presetCities = [
    WeatherLocation(
      name: 'Coimbatore',
      region: 'Tamil Nadu',
      country: 'India',
      latitude: 11.0168,
      longitude: 76.9558,
    ),
    WeatherLocation(
      name: 'Chennai',
      region: 'Tamil Nadu',
      country: 'India',
      latitude: 13.0827,
      longitude: 80.2707,
    ),
    WeatherLocation(
      name: 'Mumbai',
      region: 'Maharashtra',
      country: 'India',
      latitude: 19.0760,
      longitude: 72.8777,
    ),
    WeatherLocation(
      name: 'New Delhi',
      region: 'Delhi',
      country: 'India',
      latitude: 28.6139,
      longitude: 77.2090,
    ),
    WeatherLocation(
      name: 'London',
      region: 'England',
      country: 'United Kingdom',
      latitude: 51.5072,
      longitude: -0.1276,
    ),
    WeatherLocation(
      name: 'New York',
      region: 'New York',
      country: 'United States',
      latitude: 40.7128,
      longitude: -74.0060,
    ),
    WeatherLocation(
      name: 'Chicago',
      region: 'Illinois',
      country: 'United States',
      latitude: 41.8781,
      longitude: -87.6298,
    ),
    WeatherLocation(
      name: 'Sydney',
      region: 'New South Wales',
      country: 'Australia',
      latitude: -33.8688,
      longitude: 151.2093,
    ),
  ];
}
