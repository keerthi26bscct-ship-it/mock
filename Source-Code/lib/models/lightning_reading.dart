import '../core/enums/storm_enums.dart';

class LightningReading {
  const LightningReading({
    required this.id,
    required this.delaySeconds,
    required this.distanceKm,
    required this.riskLevel,
    required this.recordedAt,
    this.note,
  });

  final String id;
  final double delaySeconds;
  final double distanceKm;
  final StormRiskLevel riskLevel;
  final DateTime recordedAt;
  final String? note;

  Map<String, dynamic> toJson() => {
        'id': id,
        'delaySeconds': delaySeconds,
        'distanceKm': distanceKm,
        'riskLevel': riskLevel.name,
        'recordedAt': recordedAt.toIso8601String(),
        'note': note,
      };

  factory LightningReading.fromJson(Map<String, dynamic> json) {
    final riskName = json['riskLevel'] as String? ?? StormRiskLevel.safe.name;
    final riskLevel = StormRiskLevel.values.firstWhere(
      (level) => level.name == riskName,
      orElse: () => StormRiskLevel.safe,
    );

    return LightningReading(
      id: json['id'] as String? ?? '',
      delaySeconds: (json['delaySeconds'] as num?)?.toDouble() ?? 0.0,
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0.0,
      riskLevel: riskLevel,
      recordedAt: DateTime.tryParse(json['recordedAt'] as String? ?? '') ?? DateTime.now(),
      note: json['note'] as String?,
    );
  }
}
