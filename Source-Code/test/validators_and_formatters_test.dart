import 'package:flutter_test/flutter_test.dart';
import 'package:stormsafe/core/enums/storm_enums.dart';
import 'package:stormsafe/utils/formatters.dart';
import 'package:stormsafe/utils/validators.dart';

void main() {
  group('AppFormatters', () {
    test('formats countdowns cleanly as MM:SS', () {
      expect(AppFormatters.formatCountdown(1800), '30:00');
      expect(AppFormatters.formatCountdown(245), '04:05');
      expect(AppFormatters.formatCountdown(0), '00:00');
      expect(AppFormatters.formatCountdown(-10), '00:00');
    });

    test('formats distances in km and miles', () {
      expect(AppFormatters.formatDistance(10.0, DistanceUnit.kilometers), '10.0 km');
      expect(AppFormatters.formatDistance(10.0, DistanceUnit.miles), '6.2 mi');
    });

    test('formats relative timestamps', () {
      final now = DateTime(2026, 12, 31, 12, 0);
      expect(AppFormatters.formatRelativeTime(now.subtract(const Duration(seconds: 5)), now: now), 'Just now');
      expect(AppFormatters.formatRelativeTime(now.subtract(const Duration(seconds: 45)), now: now), '45s ago');
      expect(AppFormatters.formatRelativeTime(now.subtract(const Duration(minutes: 12)), now: now), '12m ago');
      expect(AppFormatters.formatRelativeTime(now.subtract(const Duration(hours: 3)), now: now), '3h ago');
    });
  });

  group('AppValidators', () {
    test('validates required text and checklist titles', () {
      expect(AppValidators.requiredText(''), isNotNull);
      expect(AppValidators.requiredText('  '), isNotNull);
      expect(AppValidators.requiredText('Alex'), isNull);

      expect(AppValidators.checklistTitle('ab'), isNotNull);
      expect(AppValidators.checklistTitle('Torch'), isNull);
    });

    test('validates emergency helpline and phone numbers', () {
      expect(AppValidators.phoneNumber(''), isNotNull);
      expect(AppValidators.phoneNumber('12'), isNotNull);
      expect(AppValidators.phoneNumber('112'), isNull);
      expect(AppValidators.phoneNumber('+91 98765 43210'), isNull);
    });
  });
}
