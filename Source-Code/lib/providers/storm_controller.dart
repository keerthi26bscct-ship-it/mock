import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/enums/storm_enums.dart';
import '../models/lightning_reading.dart';
import '../models/storm_alert_status.dart';
import '../services/local_storage_service.dart';
import '../services/storm_calculator_service.dart';

class StormController extends ChangeNotifier {
  StormController({
    LocalStorageService? storage,
    StormCalculatorService calculator = const StormCalculatorService(),
    this.onAllClearFinished,
  })  : _storage = storage,
        _calculator = calculator {
    _load();
  }

  final LocalStorageService? _storage;
  final StormCalculatorService _calculator;
  final VoidCallback? onAllClearFinished;

  List<LightningReading> _readings = [];
  DistanceUnit _distanceUnit = DistanceUnit.kilometers;

  // Live Flash-to-Bang stopwatch state
  Timer? _stopwatchTimer;
  DateTime? _flashStartTime;
  double _elapsedSeconds = 0.0;

  // 30-30 All-Clear countdown state
  Timer? _allClearTimer;
  DateTime? _allClearEndTime;
  int _allClearRemainingSeconds = AppConstants.allClearDurationSeconds;
  bool _isAllClearRunning = false;

  List<LightningReading> get readings => List.unmodifiable(_readings);
  DistanceUnit get distanceUnit => _distanceUnit;
  bool get isStopwatchRunning => _flashStartTime != null;
  double get elapsedSeconds => _elapsedSeconds;
  int get allClearRemainingSeconds => _allClearRemainingSeconds;
  bool get isAllClearRunning => _isAllClearRunning;
  bool get isAllClearComplete => !_isAllClearRunning && _allClearRemainingSeconds == 0;

  LightningReading? get latestReading => _readings.isEmpty ? null : _readings.first;

  StormRiskLevel get currentRiskLevel {
    final latest = latestReading;
    if (latest == null) return StormRiskLevel.safe;
    if (isAllClearRunning && latest.riskLevel == StormRiskLevel.safe) {
      return StormRiskLevel.caution;
    }
    return latest.riskLevel;
  }

  StormTrend get currentTrend => _calculator.detectTrend(_readings);

  double get previewDistanceKm => _calculator.delayToKilometers(_elapsedSeconds);

  StormAlertStatus get alertStatus => StormAlertStatus(
        riskLevel: currentRiskLevel,
        trend: currentTrend,
        allClearRemainingSeconds: _allClearRemainingSeconds,
        isAllClearRunning: _isAllClearRunning,
        latestDistanceKm: latestReading?.distanceKm,
        latestDelaySeconds: latestReading?.delaySeconds,
      );

  double convertDistance(double km) => _calculator.convertDistance(km, _distanceUnit);

  StormRiskLevel classifyDelay(double seconds) => _calculator.classifyRisk(seconds);

  double delayToKilometers(double seconds) => _calculator.delayToKilometers(seconds);

  void _load() {
    final storage = _storage;
    if (storage == null) return;

    final savedUnit = storage.readString(AppConstants.keyDistanceUnit);
    if (savedUnit != null) {
      _distanceUnit = DistanceUnit.values.firstWhere(
        (unit) => unit.name == savedUnit,
        orElse: () => DistanceUnit.kilometers,
      );
    }

    final rawReadings = storage.readJsonList(AppConstants.keyReadings);
    _readings = rawReadings.map(LightningReading.fromJson).toList()
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

    final wasRunning = storage.readBool(AppConstants.keyAllClearRunning) ?? false;
    final savedEndMs = storage.readInt(AppConstants.keyAllClearEndMs);
    final savedPaused = storage.readInt(AppConstants.keyAllClearPausedRemaining);

    if (wasRunning && savedEndMs != null) {
      final endTime = DateTime.fromMillisecondsSinceEpoch(savedEndMs);
      final remaining = endTime.difference(DateTime.now()).inSeconds;
      if (remaining > 0) {
        _allClearEndTime = endTime;
        _allClearRemainingSeconds = remaining;
        _isAllClearRunning = true;
        _startAllClearTicker();
      } else {
        _allClearRemainingSeconds = 0;
        _isAllClearRunning = false;
      }
    } else if (savedPaused != null && savedPaused >= 0) {
      _allClearRemainingSeconds = savedPaused.clamp(0, AppConstants.allClearDurationSeconds);
      _isAllClearRunning = false;
    }
  }

  void startFlashTimer() {
    _stopwatchTimer?.cancel();
    _flashStartTime = DateTime.now();
    _elapsedSeconds = 0.0;
    _stopwatchTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      final start = _flashStartTime;
      if (start == null) return;
      _elapsedSeconds = DateTime.now().difference(start).inMilliseconds / 1000.0;
      notifyListeners();
    });
    notifyListeners();
  }

  Future<LightningReading?> markThunderHeard({String? note}) async {
    final start = _flashStartTime;
    if (start == null) return null;

    final elapsed = DateTime.now().difference(start).inMilliseconds / 1000.0;
    _stopwatchTimer?.cancel();
    _stopwatchTimer = null;
    _flashStartTime = null;
    _elapsedSeconds = elapsed;

    final reading = await logReading(delaySeconds: elapsed, note: note);
    return reading;
  }

  void cancelFlashTimer() {
    _stopwatchTimer?.cancel();
    _stopwatchTimer = null;
    _flashStartTime = null;
    _elapsedSeconds = 0.0;
    notifyListeners();
  }

  Future<LightningReading> logReading({
    required double delaySeconds,
    String? note,
  }) async {
    final reading = _calculator.buildReading(delaySeconds: delaySeconds, note: note);
    _readings = [reading, ..._readings];
    if (_readings.length > AppConstants.maxSavedReadings) {
      _readings = _readings.take(AppConstants.maxSavedReadings).toList();
    }

    if (_calculator.shouldResetAllClearTimer(reading.delaySeconds)) {
      await startOrResetAllClearTimer(persist: false);
    }

    notifyListeners();
    await _persistReadings();
    await _persistAllClear();
    return reading;
  }

  Future<void> deleteReading(String id) async {
    _readings = _readings.where((item) => item.id != id).toList();
    notifyListeners();
    await _persistReadings();
  }

  Future<void> clearReadings() async {
    _readings = [];
    notifyListeners();
    await _persistReadings();
  }

  Future<void> setDistanceUnit(DistanceUnit unit) async {
    if (_distanceUnit == unit) return;
    _distanceUnit = unit;
    notifyListeners();
    await _storage?.writeString(AppConstants.keyDistanceUnit, unit.name);
  }

  Future<void> startOrResetAllClearTimer({bool persist = true}) async {
    _allClearTimer?.cancel();
    _allClearRemainingSeconds = AppConstants.allClearDurationSeconds;
    _allClearEndTime = DateTime.now().add(Duration(seconds: _allClearRemainingSeconds));
    _isAllClearRunning = true;
    _startAllClearTicker();
    notifyListeners();
    if (persist) {
      await _persistAllClear();
    }
  }

  Future<void> resumeAllClearTimer() async {
    if (_isAllClearRunning || _allClearRemainingSeconds <= 0) return;
    _allClearTimer?.cancel();
    _allClearEndTime = DateTime.now().add(Duration(seconds: _allClearRemainingSeconds));
    _isAllClearRunning = true;
    _startAllClearTicker();
    notifyListeners();
    await _persistAllClear();
  }

  Future<void> pauseAllClearTimer() async {
    if (!_isAllClearRunning) return;
    _allClearTimer?.cancel();
    _allClearTimer = null;
    if (_allClearEndTime != null) {
      final remaining = _allClearEndTime!.difference(DateTime.now()).inSeconds;
      _allClearRemainingSeconds = remaining.clamp(0, AppConstants.allClearDurationSeconds);
    }
    _allClearEndTime = null;
    _isAllClearRunning = false;
    notifyListeners();
    await _persistAllClear();
  }

  Future<void> resetAllClearIdle() async {
    _allClearTimer?.cancel();
    _allClearTimer = null;
    _allClearEndTime = null;
    _allClearRemainingSeconds = AppConstants.allClearDurationSeconds;
    _isAllClearRunning = false;
    notifyListeners();
    await _persistAllClear();
  }

  void _startAllClearTicker() {
    _allClearTimer?.cancel();
    _allClearTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final end = _allClearEndTime;
      if (end == null) return;
      final remaining = end.difference(DateTime.now()).inSeconds;
      if (remaining <= 0) {
        _allClearRemainingSeconds = 0;
        _isAllClearRunning = false;
        _allClearEndTime = null;
        _allClearTimer?.cancel();
        _allClearTimer = null;
        onAllClearFinished?.call();
        notifyListeners();
        unawaited(_persistAllClear());
      } else {
        _allClearRemainingSeconds = remaining;
        notifyListeners();
      }
    });
  }

  Future<void> _persistReadings() async {
    await _storage?.writeJsonList(
      AppConstants.keyReadings,
      _readings.map((r) => r.toJson()).toList(),
    );
  }

  Future<void> _persistAllClear() async {
    final storage = _storage;
    if (storage == null) return;
    await storage.writeBool(AppConstants.keyAllClearRunning, _isAllClearRunning);
    await storage.writeInt(AppConstants.keyAllClearPausedRemaining, _allClearRemainingSeconds);
    if (_allClearEndTime != null) {
      await storage.writeInt(
        AppConstants.keyAllClearEndMs,
        _allClearEndTime!.millisecondsSinceEpoch,
      );
    } else {
      await storage.remove(AppConstants.keyAllClearEndMs);
    }
  }

  @override
  void dispose() {
    _stopwatchTimer?.cancel();
    _allClearTimer?.cancel();
    super.dispose();
  }
}
