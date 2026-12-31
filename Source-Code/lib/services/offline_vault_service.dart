import 'dart:convert';

import '../core/constants/app_constants.dart';
import '../core/constants/storm_safety_data.dart';
import 'local_storage_service.dart';

class OfflineVaultStatus {
  const OfflineVaultStatus({
    required this.guidesCount,
    required this.dosCount,
    required this.dontsCount,
    required this.emergencyNumbersCount,
    required this.checklistCount,
    required this.personalContactsCount,
    this.lastSyncedAt,
  });

  final int guidesCount;
  final int dosCount;
  final int dontsCount;
  final int emergencyNumbersCount;
  final int checklistCount;
  final int personalContactsCount;
  final DateTime? lastSyncedAt;

  bool get isReady => lastSyncedAt != null && guidesCount > 0;
}

/// Persists essential thunderstorm safety instructions, Do's & Don'ts,
/// official emergency numbers, and saved checklists locally on the device
/// so critical guidance stays available with zero internet connection.
class OfflineVaultService {
  const OfflineVaultService(this._storage);

  final LocalStorageService? _storage;

  static const List<Map<String, String>> coreDos = [
    {
      'title': 'Move Indoors Immediately',
      'detail': 'Enter a sturdy, fully enclosed building when thunder is heard.',
    },
    {
      'title': 'Follow the 30-30 Rule',
      'detail': 'Wait 30 minutes after the last thunder before going back outside.',
    },
    {
      'title': 'Stay Away from Windows & Doors',
      'detail': 'Use an interior room on a lower floor away from glass.',
    },
    {
      'title': 'Unplug Sensitive Electronics',
      'detail': 'Disconnect TVs, routers, and chargers before storms arrive.',
    },
    {
      'title': 'Use a Hard-Top Metal Vehicle',
      'detail': 'Stay inside with all windows rolled up if caught on the road.',
    },
    {
      'title': 'Keep Phones & Flashlights Charged',
      'detail': 'Use battery-powered LED lights during storm blackouts.',
    },
    {
      'title': 'Leave Water Areas Right Away',
      'detail': 'Exit beaches, lakes, pools, and boats when clouds darken.',
    },
    {
      'title': 'Call Help for Strike Victims',
      'detail': 'Victims carry no charge — begin CPR if unresponsive.',
    },
  ];

  static const List<Map<String, String>> coreDonts = [
    {
      'title': 'Do Not Shelter Under Tall Trees',
      'detail': 'Isolated trees attract lightning and drop dangerous branches.',
    },
    {
      'title': 'Do Not Use Running Water',
      'detail': 'Lightning can travel through metal plumbing and faucets.',
    },
    {
      'title': 'Do Not Use Corded Devices',
      'detail': 'Wall-plugged electronics and landlines can conduct surges.',
    },
    {
      'title': 'Do Not Stay in Open Fields or Water',
      'detail': 'Exposed shorelines and fields greatly raise strike risk.',
    },
    {
      'title': 'Do Not Walk or Drive in Floods',
      'detail': 'Hidden debris and energized cables may sit under floodwater.',
    },
    {
      'title': 'Do Not Touch Downed Power Lines',
      'detail': 'Keep at least 10 meters away from every fallen wire.',
    },
    {
      'title': 'Do Not Lie Flat on the Ground',
      'detail': 'Crouch low on the balls of your feet only as a last resort.',
    },
    {
      'title': 'Do Not Use Open-Flame Candles',
      'detail': 'Choose safe LED flashlights during power outages.',
    },
  ];

  Future<OfflineVaultStatus> syncEssentialData({
    int? checklistCountOverride,
    int? personalContactsCountOverride,
  }) async {
    final now = DateTime.now();
    final guidesJson = StormSafetyData.guides
        .map(
          (g) => {
            'id': g.id,
            'title': g.title,
            'category': g.category.name,
            'summary': g.summary,
            'doList': g.doList,
            'dontList': g.dontList,
          },
        )
        .toList();

    final helplinesJson =
        StormSafetyData.defaultContacts.map((c) => c.toJson()).toList();

    final storedChecklist = _storage?.readJsonList(AppConstants.keyChecklist) ?? const [];
    final storedContacts = _storage?.readJsonList(AppConstants.keyContacts) ?? const [];

    final checklistCount = checklistCountOverride ??
        (storedChecklist.isEmpty
            ? StormSafetyData.defaultChecklist.length
            : storedChecklist.length);
    final contactsCount = personalContactsCountOverride ?? storedContacts.length;

    final payload = {
      'version': AppConstants.appVersion,
      'lastSyncedAt': now.toIso8601String(),
      'guides': guidesJson,
      'dos': coreDos,
      'donts': coreDonts,
      'helplines': helplinesJson,
      'checklistCount': checklistCount,
      'personalContactsCount': contactsCount,
    };

    await _storage?.writeString(AppConstants.keyOfflineVault, jsonEncode(payload));

    return OfflineVaultStatus(
      guidesCount: guidesJson.length,
      dosCount: coreDos.length,
      dontsCount: coreDonts.length,
      emergencyNumbersCount: helplinesJson.length,
      checklistCount: checklistCount,
      personalContactsCount: contactsCount,
      lastSyncedAt: now,
    );
  }

  OfflineVaultStatus readStatus({
    int? checklistCountOverride,
    int? personalContactsCountOverride,
  }) {
    final raw = _storage?.readString(AppConstants.keyOfflineVault);
    if (raw == null || raw.isEmpty) {
      return OfflineVaultStatus(
        guidesCount: StormSafetyData.guides.length,
        dosCount: coreDos.length,
        dontsCount: coreDonts.length,
        emergencyNumbersCount: StormSafetyData.defaultContacts.length,
        checklistCount: checklistCountOverride ?? StormSafetyData.defaultChecklist.length,
        personalContactsCount: personalContactsCountOverride ?? 0,
      );
    }

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final guides = decoded['guides'] as List<dynamic>? ?? const [];
      final dos = decoded['dos'] as List<dynamic>? ?? const [];
      final donts = decoded['donts'] as List<dynamic>? ?? const [];
      final helplines = decoded['helplines'] as List<dynamic>? ?? const [];
      final lastSynced = DateTime.tryParse(decoded['lastSyncedAt'] as String? ?? '');

      return OfflineVaultStatus(
        guidesCount: guides.length,
        dosCount: dos.length,
        dontsCount: donts.length,
        emergencyNumbersCount: helplines.length,
        checklistCount: checklistCountOverride ??
            (decoded['checklistCount'] as num?)?.toInt() ??
            StormSafetyData.defaultChecklist.length,
        personalContactsCount: personalContactsCountOverride ??
            (decoded['personalContactsCount'] as num?)?.toInt() ??
            0,
        lastSyncedAt: lastSynced,
      );
    } on FormatException {
      return OfflineVaultStatus(
        guidesCount: StormSafetyData.guides.length,
        dosCount: coreDos.length,
        dontsCount: coreDonts.length,
        emergencyNumbersCount: StormSafetyData.defaultContacts.length,
        checklistCount: checklistCountOverride ?? StormSafetyData.defaultChecklist.length,
        personalContactsCount: personalContactsCountOverride ?? 0,
      );
    }
  }
}
