/// Public profile + postcard data for a person in Social.
///
/// For sample people this is built-in demo data (Phase 1 has no backend).
/// For the signed-in user ('you') it is built live from AppController, so
/// customisations made in Profile show up here exactly as searched.
class PostcardConfig {
  final String themeId; // pine | terracotta | slate | sunset
  final String quote;
  final String coverUrl;
  final bool showStats;
  final bool showAchievements;

  const PostcardConfig({
    required this.themeId,
    required this.quote,
    required this.coverUrl,
    this.showStats = true,
    this.showAchievements = true,
  });

  PostcardConfig copyWith({String? themeId, String? quote, String? coverUrl, bool? showStats, bool? showAchievements}) {
    return PostcardConfig(
      themeId: themeId ?? this.themeId,
      quote: quote ?? this.quote,
      coverUrl: coverUrl ?? this.coverUrl,
      showStats: showStats ?? this.showStats,
      showAchievements: showAchievements ?? this.showAchievements,
    );
  }
}

class PersonProfile {
  final String id; // 'you' or sample id
  final String name;
  final String location;
  final String bio;
  final String? email;
  final String? photoPath; // local file for the signed-in user only
  final int avatarColor; // ARGB
  final int totalSteps;
  final double totalKm;
  final int expeditionsCompleted;
  final int checkpointsUnlocked;
  final String? clubId;
  final List<String> achievementIds;
  final PostcardConfig postcard;
  final String memberSinceLabel;

  const PersonProfile({
    required this.id,
    required this.name,
    required this.location,
    required this.bio,
    this.email,
    this.photoPath,
    required this.avatarColor,
    required this.totalSteps,
    required this.totalKm,
    required this.expeditionsCompleted,
    required this.checkpointsUnlocked,
    this.clubId,
    required this.achievementIds,
    required this.postcard,
    required this.memberSinceLabel,
  });

  bool get isYou => id == 'you';

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
