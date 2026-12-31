import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../models/live_weather_data.dart';
import '../models/official_weather_alert.dart';
import '../models/weather_location.dart';
import '../services/local_storage_service.dart';
import '../services/location_service.dart';
import '../services/weather_api_service.dart';

class WeatherController extends ChangeNotifier {
  WeatherController({
    LocalStorageService? storage,
    WeatherApiService apiService = const WeatherApiService(),
    LocationService locationService = const LocationService(),
  })  : _storage = storage,
        _apiService = apiService,
        _locationService = locationService {
    _loadSavedLocation();
  }

  final LocalStorageService? _storage;
  final WeatherApiService _apiService;
  final LocationService _locationService;

  WeatherLocation? _selectedLocation;
  LiveWeatherData? _currentWeather;
  List<OfficialWeatherAlert> _officialAlerts = const [];
  bool _alertsCoverageAvailable = false;
  String? _alertsStatusNote;

  bool _isLoadingWeather = false;
  bool _isLocating = false;
  bool _isSearching = false;
  bool _isCachedWeather = false;
  String? _weatherError;
  String? _locationError;
  List<WeatherLocation> _searchResults = const [];

  WeatherLocation? get selectedLocation => _selectedLocation;
  LiveWeatherData? get currentWeather => _currentWeather;
  List<OfficialWeatherAlert> get officialAlerts => List.unmodifiable(_officialAlerts);
  bool get alertsCoverageAvailable => _alertsCoverageAvailable;
  String? get alertsStatusNote => _alertsStatusNote;

  bool get isLoadingWeather => _isLoadingWeather;
  bool get isLocating => _isLocating;
  bool get isSearching => _isSearching;
  bool get isCachedWeather => _isCachedWeather;
  String? get weatherError => _weatherError;
  String? get locationError => _locationError;
  List<WeatherLocation> get searchResults => List.unmodifiable(_searchResults);

  bool get hasLocation => _selectedLocation != null;

  void _loadSavedLocation() {
    final raw = _storage?.readString(AppConstants.keySelectedLocation);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          _selectedLocation = WeatherLocation.fromJson(Map<String, dynamic>.from(decoded));
        }
      } on FormatException {
        _selectedLocation = null;
      }
    }

    final cachedRaw = _storage?.readString(AppConstants.keyLastWeatherCache);
    if (cachedRaw != null && cachedRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(cachedRaw);
        if (decoded is Map) {
          _currentWeather = LiveWeatherData.fromJson(Map<String, dynamic>.from(decoded));
          _isCachedWeather = true;
        }
      } on FormatException {
        _currentWeather = null;
      }
    }
  }

  Future<void> selectLocation(WeatherLocation location, {bool fetchNow = true}) async {
    final isDifferent = _selectedLocation == null ||
        _selectedLocation!.name != location.name ||
        _selectedLocation!.country != location.country ||
        (_selectedLocation!.latitude - location.latitude).abs() > 0.001 ||
        (_selectedLocation!.longitude - location.longitude).abs() > 0.001;

    _selectedLocation = location;
    _locationError = null;
    _weatherError = null;
    if (isDifferent) {
      _currentWeather = null;
      _isCachedWeather = false;
      _officialAlerts = const [];
      _alertsCoverageAvailable = false;
      _alertsStatusNote = null;
      await _storage?.remove(AppConstants.keyLastWeatherCache);
    }
    notifyListeners();

    await _storage?.writeString(
      AppConstants.keySelectedLocation,
      jsonEncode(location.toJson()),
    );

    if (fetchNow) {
      await refreshWeatherAndAlerts();
    }
  }

  Future<void> clearWeatherData() async {
    _selectedLocation = null;
    _currentWeather = null;
    _officialAlerts = const [];
    _alertsCoverageAvailable = false;
    _alertsStatusNote = null;
    _isCachedWeather = false;
    _weatherError = null;
    _locationError = null;
    _searchResults = const [];
    notifyListeners();
    await _storage?.remove(AppConstants.keySelectedLocation);
    await _storage?.remove(AppConstants.keyLastWeatherCache);
  }

  /// Must only be called AFTER the user confirms the in-app permission dialog.
  Future<bool> useCurrentLocation() async {
    _isLocating = true;
    _locationError = null;
    notifyListeners();

    try {
      final gpsLocation = await _locationService.getCurrentDeviceLocation();
      _isLocating = false;
      await selectLocation(gpsLocation, fetchNow: true);
      return true;
    } on LocationFetchException catch (err) {
      _isLocating = false;
      _locationError = err.message;
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshWeatherAndAlerts() async {
    final location = _selectedLocation;
    if (location == null) return;

    _isLoadingWeather = true;
    _weatherError = null;
    notifyListeners();

    try {
      final weatherFuture = _apiService.fetchCurrentWeather(location);
      final alertsFuture = _apiService.fetchOfficialAlerts(location);

      final weather = await weatherFuture;
      final alertsResult = await alertsFuture;

      _currentWeather = weather;
      _isCachedWeather = false;
      _officialAlerts = alertsResult.alerts;
      _alertsCoverageAvailable = alertsResult.coverageAvailable;
      _alertsStatusNote = alertsResult.statusNote;
      _weatherError = null;
      await _storage?.writeString(
        AppConstants.keyLastWeatherCache,
        jsonEncode(weather.toJson()),
      );
    } on UnsupportedError catch (err) {
      _weatherError = err.message;
      _officialAlerts = const [];
      _alertsCoverageAvailable = false;
      _alertsStatusNote = err.message;
    } catch (_) {
      _weatherError =
          'Unable to reach weather service right now. Check your internet connection or try again.';
    } finally {
      _isLoadingWeather = false;
      notifyListeners();
    }
  }

  Future<void> searchCities(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      _searchResults = const [];
      _locationError = null;
      notifyListeners();
      return;
    }

    _isSearching = true;
    _locationError = null;
    notifyListeners();

    try {
      _searchResults = await _apiService.searchLocations(trimmed);
      if (_searchResults.isEmpty) {
        _locationError = 'No matching cities found. Try another name or pick a preset city below.';
      }
    } on UnsupportedError catch (err) {
      _searchResults = const [];
      _locationError = err.message;
    } catch (_) {
      _searchResults = const [];
      _locationError = 'City search needs internet access. You can still choose a preset city below.';
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  void clearSearchResults() {
    _searchResults = const [];
    _locationError = null;
    notifyListeners();
  }
}
