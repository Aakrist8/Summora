import 'package:summora/data/models/expedition_model.dart';

class RunRecord {
  final String id;
  final String expeditionId;
  final DateTime startDate;
  DateTime? endDate;
  String status; // active | completed | abandoned
  double kmCovered;
  final List<String> unlockedCheckpointIds;

  RunRecord({
    required this.id,
    required this.expeditionId,
    required this.startDate,
    this.endDate,
    this.status = 'active',
    this.kmCovered = 0,
    List<String>? unlockedCheckpointIds,
  }) : unlockedCheckpointIds = unlockedCheckpointIds ?? <String>[];

  bool get isActive => status == 'active';
  bool get isCompleted => status == 'completed';

  Map<String, dynamic> toJson() => {
        'id': id,
        'expeditionId': expeditionId,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'status': status,
        'kmCovered': kmCovered,
        'unlockedCheckpointIds': unlockedCheckpointIds,
      };

  factory RunRecord.fromJson(Map<String, dynamic> j) => RunRecord(
        id: j['id'] as String,
        expeditionId: j['expeditionId'] as String,
        startDate: DateTime.parse(j['startDate'] as String),
        endDate: j['endDate'] == null ? null : DateTime.parse(j['endDate'] as String),
        status: j['status'] as String? ?? 'active',
        kmCovered: (j['kmCovered'] as num?)?.toDouble() ?? 0,
        unlockedCheckpointIds: (j['unlockedCheckpointIds'] as List?)?.map((e) => e.toString()).toList(),
      );
}


class PendingUnlock {
  final Expedition expedition;
  final Checkpoint checkpoint;
  final String runId;
  const PendingUnlock({required this.expedition, required this.checkpoint, required this.runId});
}
