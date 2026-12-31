import 'package:material_ui/material_ui.dart';

import '../../models/live_weather_data.dart';
import '../../models/weather_location.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';

/// Displays real local weather from Open-Meteo when a location is selected,
/// or a clean, honest location setup prompt (with zero fabricated live data).
class WeatherStatusCard extends StatelessWidget {
  const WeatherStatusCard({
    super.key,
    required this.location,
    required this.weather,
    required this.isLoading,
    required this.errorMessage,
    required this.onChooseLocation,
    required this.onRefresh,
    required this.onTrackTap,
    this.isCached = false,
  });

  final WeatherLocation? location;
  final LiveWeatherData? weather;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onChooseLocation;
  final VoidCallback onRefresh;
  final VoidCallback onTrackTap;
  final bool isCached;

  IconData _iconForWeather(LiveWeatherData data) {
    if (data.isThunderstorm) return Icons.thunderstorm_rounded;
    if (data.weatherCode >= 61 && data.weatherCode <= 82) return Icons.umbrella_rounded;
    if (data.weatherCode >= 51 && data.weatherCode <= 57) return Icons.grain_rounded;
    if (data.weatherCode == 45 || data.weatherCode == 48) return Icons.cloud_queue_rounded;
    if (data.weatherCode >= 71 && data.weatherCode <= 86) return Icons.ac_unit_rounded;
    if (data.weatherCode == 0 || data.weatherCode == 1) {
      return data.isDay ? Icons.wb_sunny_rounded : Icons.nights_stay_rounded;
    }
    return Icons.cloud_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navyDeep, Color(0xFF0E4F88), AppColors.skyPrimary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.navyDeep.withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            const Positioned.fill(
              child: CustomPaint(painter: _WeatherCardBackdrop()),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Location bar & refresh button
                  Row(
                    children: [
                      Flexible(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: onChooseLocation,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.location_on_rounded,
                                  color: AppColors.skySoft,
                                  size: 15,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    location?.displayLabel ?? 'Select Location',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: AppColors.skySoft,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (location != null)
                        IconButton(
                          tooltip: 'Refresh weather',
                          onPressed: isLoading ? null : onRefresh,
                          icon: isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.refresh_rounded,
                                  color: AppColors.white,
                                  size: 20,
                                ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Body state: No location selected / Loading / Live Data / Error
                  if (location == null) ...[
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.cloud_outlined,
                            color: AppColors.white,
                            size: 34,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Local Weather & Alerts',
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Choose a city or allow location access to fetch live Open-Meteo weather.',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.82),
                                  fontSize: 12.5,
                                  height: 1.38,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: onChooseLocation,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.white,
                            foregroundColor: AppColors.navyDeep,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                          ),
                          icon: const Icon(Icons.my_location_rounded, size: 17),
                          label: const Text('Set Location'),
                        ),
                        OutlinedButton.icon(
                          onPressed: onTrackTap,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.white,
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                          ),
                          icon: const Icon(Icons.bolt_rounded, size: 17),
                          label: const Text('Track'),
                        ),
                      ],
                    ),
                  ] else if (weather != null) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            _iconForWeather(weather!),
                            color: AppColors.white,
                            size: 38,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${weather!.temperatureC.round()}°C',
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 38,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1.0,
                                  height: 1.0,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                weather!.conditionLabel,
                                style: const TextStyle(
                                  color: AppColors.skySoft,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _WeatherMetricChip(
                            icon: Icons.water_drop_rounded,
                            label: 'Humidity',
                            value: '${weather!.humidityPercent}%',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _WeatherMetricChip(
                            icon: Icons.air_rounded,
                            label: 'Wind',
                            value: '${weather!.windKmh.round()} km/h',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _WeatherMetricChip(
                            icon: Icons.umbrella_rounded,
                            label: 'Rain',
                            value: weather!.rainIntensityLabel,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            errorMessage != null
                                ? 'Updated ${AppFormatters.formatClockTime(weather!.fetchedAt)} • $errorMessage'
                                : '${isCached ? 'Cached offline' : 'Live • Open-Meteo'} • Updated ${AppFormatters.formatClockTime(weather!.fetchedAt)}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.tonalIcon(
                          onPressed: onTrackTap,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.white,
                            foregroundColor: AppColors.navyDeep,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                            minimumSize: const Size(0, 36),
                          ),
                          icon: const Icon(Icons.bolt_rounded, size: 16),
                          label: const Text('Track', style: TextStyle(fontSize: 13)),
                        ),
                      ],
                    ),
                  ] else if (isLoading) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 18),
                      child: Row(
                        children: [
                          CircularProgressIndicator(color: AppColors.white, strokeWidth: 2.5),
                          SizedBox(width: 14),
                          Text(
                            'Fetching live local weather...',
                            style: TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    Text(
                      errorMessage ?? 'Tap refresh to load current weather for this location.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: onRefresh,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.white,
                        foregroundColor: AppColors.navyDeep,
                      ),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Retry'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherMetricChip extends StatelessWidget {
  const _WeatherMetricChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: AppColors.skySoft),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherCardBackdrop extends CustomPainter {
  const _WeatherCardBackdrop();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      Offset(size.width * 0.90, size.height * 0.18),
      72,
      Paint()..color = AppColors.skyBright.withValues(alpha: 0.18),
    );
    final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.06);
    canvas.drawCircle(Offset(size.width * 0.80, size.height * 0.34), 40, cloudPaint);
    canvas.drawCircle(Offset(size.width * 0.94, size.height * 0.40), 34, cloudPaint);
  }

  @override
  bool shouldRepaint(covariant _WeatherCardBackdrop oldDelegate) => false;
}
