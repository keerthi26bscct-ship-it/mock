abstract final class AppConstants {
  static const String appName = 'StormSafe';
  static const String appTagline = 'Offline Thunderstorm Safety Companion';
  static const String appVersion = '1.0.0';

  // Physics & safety rule constants (NOAA / NWS 30-30 Rule)
  static const double speedOfSoundMetersPerSecond = 343.0;
  static const double metersPerKilometer = 1000.0;
  static const double milesPerKilometer = 0.621371;
  static const double cautionThresholdSeconds = 30.0;
  static const double dangerThresholdSeconds = 20.0;
  static const double criticalThresholdSeconds = 10.0;
  static const int allClearDurationMinutes = 30;
  static const int allClearDurationSeconds = allClearDurationMinutes * 60;
  static const int maxSavedReadings = 60;
  static const double trendDeltaSecondsThreshold = 1.5;

  // SharedPreferences keys
  static const String keyReadings = 'stormsafe_readings_v1';
  static const String keyChecklist = 'stormsafe_checklist_v1';
  static const String keyContacts = 'stormsafe_contacts_v1';
  static const String keyThemeMode = 'stormsafe_theme_mode_v1';
  static const String keyDistanceUnit = 'stormsafe_distance_unit_v1';
  static const String keyAllClearEndMs = 'stormsafe_all_clear_end_ms_v1';
  static const String keyAllClearPausedRemaining = 'stormsafe_all_clear_paused_sec_v1';
  static const String keyAllClearRunning = 'stormsafe_all_clear_running_v1';
  static const String keyOnboardingCompleted = 'stormsafe_onboarding_done_v1';
  static const String keySelectedLocation = 'stormsafe_selected_location_v1';
  static const String keyNotificationsEnabled = 'stormsafe_notifications_enabled_v1';
  static const String keySafetyRemindersEnabled = 'stormsafe_safety_reminders_v1';
  static const String keyChecklistRemindersEnabled = 'stormsafe_checklist_reminders_v1';
  static const String keyReminderIntervalMinutes = 'stormsafe_reminder_interval_min_v1';
  static const String keyOfflineVault = 'stormsafe_offline_vault_v1';
  static const String keyLastWeatherCache = 'stormsafe_last_weather_cache_v1';
  static const String keyAppLanguage = 'stormsafe_language_v1';
  static const String keyLargeText = 'stormsafe_large_text_v1';
  static const String keyHighContrast = 'stormsafe_high_contrast_v1';
  static const String keyReduceMotion = 'stormsafe_reduce_motion_v1';

  // Golden safety rule text
  static const String goldenRule =
      'When thunder roars, go indoors. Wait 30 minutes after the last thunder before going back outside.';
  static const String disclaimer =
      'StormSafe provides offline distance estimation and established thunderstorm safety guidance. It does not provide live weather radar or replace official emergency alerts from your local meteorological authority.';
}
