/// A trekking club. Members are person ids ('you' for the signed-in user,
/// sample-person ids for built-in members). Clubs you create are persisted
/// on-device; built-in sample clubs live in the social repository and are
/// joined/left by id.
class Club {
  final String id;
  final String name;
  final String code; // secret join code, e.g. EVEREST-4821
  final String leaderId;
  final List<String> memberIds;
  final String createdAtIso;

  Club({
    required this.id,
    required this.name,
    required this.code,
    required this.leaderId,
    required this.memberIds,
    required this.createdAtIso,
  });

  bool get isUserClub => id.startsWith('user_');
  bool isLeader(String personId) => leaderId == personId;
  bool isMember(String personId) => memberIds.contains(personId);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'code': code,
        'leaderId': leaderId,
        'memberIds': memberIds,
        'createdAtIso': createdAtIso,
      };

  factory Club.fromJson(Map<String, dynamic> j) => Club(
        id: j['id'] as String,
        name: j['name'] as String? ?? 'Club',
        code: j['code'] as String? ?? '',
        leaderId: j['leaderId'] as String? ?? 'you',
        memberIds: (j['memberIds'] as List?)?.map((e) => e.toString()).toList() ?? <String>[],
        createdAtIso: j['createdAtIso'] as String? ?? '',
      );
}
