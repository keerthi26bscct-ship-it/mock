class LiveWeatherData {
  const LiveWeatherData({
    required this.temperatureC,
    required this.humidityPercent,
    required this.windKmh,
    required this.precipitationMm,
    required this.weatherCode,
    required this.conditionLabel,
    required this.fetchedAt,
    this.isDay = true,
  });

  final double temperatureC;
  final int humidityPercent;
  final double windKmh;
  final double precipitationMm;
  final int weatherCode;
  final String conditionLabel;
  final DateTime fetchedAt;
  final bool isDay;

  bool get isThunderstorm => weatherCode >= 95 && weatherCode <= 99;

  String get rainIntensityLabel {
    if (precipitationMm <= 0.0) return 'Dry';
    if (precipitationMm < 2.5) return 'Light';
    if (precipitationMm < 7.6) return 'Moderate';
    return 'Heavy';
  }

  static String describeWmoCode(int code) {
    if (code == 0) return 'Clear Sky';
    if (code == 1) return 'Mainly Clear';
    if (code == 2) return 'Partly Cloudy';
    if (code == 3) return 'Overcast';
    if (code == 45 || code == 48) return 'Foggy';
    if (code >= 51 && code <= 57) return 'Drizzle';
    if (code == 61) return 'Light Rain';
    if (code == 63) return 'Moderate Rain';
    if (code == 65) return 'Heavy Rain';
    if (code >= 66 && code <= 67) return 'Freezing Rain';
    if (code >= 71 && code <= 77) return 'Snowfall';
    if (code >= 80 && code <= 82) return 'Rain Showers';
    if (code >= 85 && code <= 86) return 'Snow Showers';
    if (code == 95) return 'Thunderstorm';
    if (code == 96 || code == 99) return 'Severe Thunderstorm with Hail';
    return 'Changing Weather';
  }

  factory LiveWeatherData.fromOpenMeteoJson(
    Map<String, dynamic> json, {
    DateTime? fetchedAt,
  }) {
    final current = json['current'] as Map<String, dynamic>? ?? const {};
    final code = (current['weather_code'] as num?)?.toInt() ?? 0;
    final isDayInt = (current['is_day'] as num?)?.toInt() ?? 1;

    return LiveWeatherData(
      temperatureC: (current['temperature_2m'] as num?)?.toDouble() ?? 0.0,
      humidityPercent: (current['relative_humidity_2m'] as num?)?.toInt() ?? 0,
      windKmh: (current['wind_speed_10m'] as num?)?.toDouble() ?? 0.0,
      precipitationMm: (current['precipitation'] as num?)?.toDouble() ?? 0.0,
      weatherCode: code,
      conditionLabel: describeWmoCode(code),
      fetchedAt: fetchedAt ?? DateTime.now(),
      isDay: isDayInt == 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'temperatureC': temperatureC,
        'humidityPercent': humidityPercent,
        'windKmh': windKmh,
        'precipitationMm': precipitationMm,
        'weatherCode': weatherCode,
        'conditionLabel': conditionLabel,
        'fetchedAt': fetchedAt.toIso8601String(),
        'isDay': isDay,
      };

  factory LiveWeatherData.fromJson(Map<String, dynamic> json) => LiveWeatherData(
        temperatureC: (json['temperatureC'] as num?)?.toDouble() ?? 0.0,
        humidityPercent: (json['humidityPercent'] as num?)?.toInt() ?? 0,
        windKmh: (json['windKmh'] as num?)?.toDouble() ?? 0.0,
        precipitationMm: (json['precipitationMm'] as num?)?.toDouble() ?? 0.0,
        weatherCode: (json['weatherCode'] as num?)?.toInt() ?? 0,
        conditionLabel: json['conditionLabel'] as String? ?? 'Changing Weather',
        fetchedAt: DateTime.tryParse(json['fetchedAt'] as String? ?? '') ?? DateTime.now(),
        isDay: json['isDay'] as bool? ?? true,
      );
}
