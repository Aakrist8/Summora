import 'package:summora/core/constants/app_assets.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/data/repositories/expedition_repository.dart';
import 'package:summora/features/social/models/club_model.dart';
import 'package:summora/features/social/models/social_models.dart';

class ClubStats {
  final int totalSteps;
  final double totalKm;
  final int memberCount;
  const ClubStats({required this.totalSteps, required this.totalKm, required this.memberCount});
}

/// Phase-1 social data: built-in sample trekkers/clubs (no backend yet)
/// plus the signed-in user, built live from AppController.
class SocialRepository {
  static const int pineColor = 0xFF1E3F35;

  static PersonProfile me(AppController c) {
    final myClubIds = [...c.userClubs.map((e) => e.id), ...c.joinedSampleClubIds];
    return PersonProfile(
      id: 'you',
      name: c.userName,
      location: c.contactLocation.isEmpty ? 'On the trail' : c.contactLocation,
      bio: c.bio,
      email: c.email.isEmpty ? null : c.email,
      photoPath: c.profilePhotoPath,
      avatarColor: pineColor,
      totalSteps: c.lifetimeSteps,
      totalKm: c.lifetimeKm,
      expeditionsCompleted: c.totalExpeditionsCompleted,
      checkpointsUnlocked: c.totalCheckpointsUnlocked,
      clubId: myClubIds.isEmpty ? null : myClubIds.first,
      achievementIds: c.achievements.keys.toList(),
      postcard: PostcardConfig(
        themeId: c.postcardThemeId,
        quote: c.postcardQuote,
        coverUrl: c.postcardCoverUrl.isEmpty ? expeditionById('ebc').coverUrl : c.postcardCoverUrl,
        showStats: c.postcardShowStats,
        showAchievements: c.postcardShowAchievements,
      ),
      memberSinceLabel: fmtDate(c.joinedDate),
    );
  }

  static final List<PersonProfile> samplePeople = [
    PersonProfile(
      id: 'tenzin',
      name: 'Tenzin Lama',
      location: 'Namche Bazaar, Nepal',
      bio: 'Sherpa guide, born at 3,440 m. Summited Island Peak twice — now I walk people to Everest Base Camp in my dreams and in real life.',
      avatarColor: 0xFF1E3F35,
      totalSteps: 2840000,
      totalKm: 2040,
      expeditionsCompleted: 14,
      checkpointsUnlocked: 62,
      clubId: 'everest-chasers',
      achievementIds: ['first_steps', 'first_expedition', 'first_checkpoint', 'km10', 'km50', 'km100', 'km250', 'first_finish'],
      postcard: PostcardConfig(themeId: 'pine', quote: 'The mountain decides.', coverUrl: img(everestCover)),
      memberSinceLabel: 'Jan 2025',
    ),
    PersonProfile(
      id: 'priya',
      name: 'Priya Nair',
      location: 'Bengaluru, India',
      bio: 'Weekend walker, weekday engineer. Completed Annapurna virtually during lockdown — hooked since.',
      avatarColor: 0xFFB0542F,
      totalSteps: 1980000,
      totalKm: 1420,
      expeditionsCompleted: 11,
      checkpointsUnlocked: 58,
      clubId: 'weekend-walkers',
      achievementIds: ['first_steps', 'first_expedition', 'first_checkpoint', 'km10', 'km50', 'km100', 'km250', 'first_finish'],
      postcard: PostcardConfig(themeId: 'terracotta', quote: 'One day, one pass at a time.', coverUrl: img(annapurnaCover)),
      memberSinceLabel: 'Mar 2025',
    ),
    PersonProfile(
      id: 'anisha',
      name: 'Anisha Gurung',
      location: 'Pokhara, Nepal',
      bio: 'Gurung from Pokhara. I collect passes the way others collect stamps.',
      avatarColor: 0xFF5B7A99,
      totalSteps: 2210000,
      totalKm: 1590,
      expeditionsCompleted: 12,
      checkpointsUnlocked: 66,
      clubId: 'himalayan-hearts',
      achievementIds: ['first_steps', 'first_expedition', 'first_checkpoint', 'km10', 'km50', 'km100', 'km250', 'first_finish'],
      postcard: PostcardConfig(themeId: 'terracotta', quote: 'Trail first, everything else later.', coverUrl: img(manasluCover)),
      memberSinceLabel: 'Feb 2025',
    ),
    PersonProfile(
      id: 'aarav',
      name: 'Aarav Sharma',
      location: 'Kathmandu, Nepal',
      bio: 'Desk job, mountain heart. Chasing the 250 km Explorer Journey one lunch walk at a time.',
      avatarColor: 0xFF7A5C2E,
      totalSteps: 1620000,
      totalKm: 1160,
      expeditionsCompleted: 8,
      checkpointsUnlocked: 44,
      clubId: 'everest-chasers',
      achievementIds: ['first_steps', 'first_expedition', 'first_checkpoint', 'km10', 'km50', 'km100', 'km250', 'first_finish'],
      postcard: PostcardConfig(themeId: 'slate', quote: 'Walk more, scroll less.', coverUrl: img(langtangCover)),
      memberSinceLabel: 'May 2025',
    ),
    PersonProfile(
      id: 'yuki',
      name: 'Yuki Tanaka',
      location: 'Kyoto, Japan',
      bio: 'Pilgrim at heart — walked the Kumano Kodo, now climbing the Himalayas from my living room.',
      avatarColor: 0xFF6E5A7E,
      totalSteps: 1340000,
      totalKm: 965,
      expeditionsCompleted: 7,
      checkpointsUnlocked: 39,
      clubId: 'himalayan-hearts',
      achievementIds: ['first_steps', 'first_expedition', 'first_checkpoint', 'km10', 'km50', 'km100', 'first_finish'],
      postcard: PostcardConfig(themeId: 'slate', quote: 'Slow is smooth, smooth is fast.', coverUrl: img(mistCover)),
      memberSinceLabel: 'Jun 2025',
    ),
    PersonProfile(
      id: 'david',
      name: 'David Kim',
      location: 'Seoul, South Korea',
      bio: 'Marathoner turned trekker. EBC is the goal; every 10k day is a step north.',
      avatarColor: 0xFF8A6D3B,
      totalSteps: 1120000,
      totalKm: 805,
      expeditionsCompleted: 6,
      checkpointsUnlocked: 34,
      clubId: 'everest-chasers',
      achievementIds: ['first_steps', 'first_expedition', 'first_checkpoint', 'km10', 'km50', 'km100', 'first_finish'],
      postcard: PostcardConfig(themeId: 'sunset', quote: 'Seoul to summit — someday soon.', coverUrl: img(nightCover)),
      memberSinceLabel: 'Jul 2025',
    ),
    PersonProfile(
      id: 'sarah',
      name: 'Sarah Mitchell',
      location: 'Melbourne, Australia',
      bio: 'Trail runner, weekend walker. Langtang completist, Annapurna dreamer.',
      avatarColor: 0xFFB0413E,
      totalSteps: 980000,
      totalKm: 705,
      expeditionsCompleted: 5,
      checkpointsUnlocked: 31,
      clubId: 'weekend-walkers',
      achievementIds: ['first_steps', 'first_expedition', 'first_checkpoint', 'km10', 'km50', 'km100', 'first_finish'],
      postcard: PostcardConfig(themeId: 'sunset', quote: 'Chasing ridgelines at golden hour.', coverUrl: img(ridgeCover)),
      memberSinceLabel: 'Aug 2025',
    ),
    PersonProfile(
      id: 'marco',
      name: 'Marco Rossi',
      location: 'Milan, Italy',
      bio: 'Alps local, Himalayas hopeful. La montagna chiama — and I must go (virtually, for now).',
      avatarColor: 0xFF3E6B5B,
      totalSteps: 760000,
      totalKm: 545,
      expeditionsCompleted: 4,
      checkpointsUnlocked: 22,
      clubId: 'weekend-walkers',
      achievementIds: ['first_steps', 'first_expedition', 'km10', 'km50', 'km100', 'first_finish'],
      postcard: PostcardConfig(themeId: 'pine', quote: 'Piano piano, si arriva in cima.', coverUrl: img(alpsCover)),
      memberSinceLabel: 'Sep 2025',
    ),
  ];

  static final List<Club> sampleClubs = [
    Club(id: 'everest-chasers', name: 'Everest Chasers', code: 'EVEREST-101', leaderId: 'tenzin', memberIds: ['tenzin', 'aarav', 'david', 'marco'], createdAtIso: '2025-01-15'),
    Club(id: 'weekend-walkers', name: 'Weekend Walkers', code: 'WALK-2049', leaderId: 'priya', memberIds: ['priya', 'sarah', 'marco', 'yuki'], createdAtIso: '2025-03-02'),
    Club(id: 'himalayan-hearts', name: 'Himalayan Hearts', code: 'HEART-7788', leaderId: 'anisha', memberIds: ['anisha', 'yuki', 'sarah'], createdAtIso: '2025-02-20'),
  ];

  static List<PersonProfile> peopleWithMe(AppController c) => [me(c), ...samplePeople];

  static PersonProfile? personById(String id, AppController c) {
    if (id == 'you') return me(c);
    for (final p in samplePeople) {
      if (p.id == id) return p;
    }
    return null;
  }

  static List<PersonProfile> searchPeople(String query, AppController c) {
    final q = query.trim().toLowerCase();
    final all = peopleWithMe(c);
    if (q.isEmpty) return all;
    return all.where((p) => p.name.toLowerCase().contains(q) || p.location.toLowerCase().contains(q) || p.bio.toLowerCase().contains(q)).toList();
  }

  static Club? clubById(String clubId, AppController c) {
    final mine = c.userClubById(clubId);
    if (mine != null) return mine;
    for (final club in sampleClubs) {
      if (club.id == clubId) return club;
    }
    return null;
  }

  static Club? clubByCode(String code, AppController c) {
    final normalized = code.trim().toUpperCase();
    for (final club in [...c.userClubs, ...sampleClubs]) {
      if (club.code.toUpperCase() == normalized) return club;
    }
    return null;
  }

  /// Clubs the signed-in user leads, created, or joined by secret code.
  static List<Club> myClubs(AppController c) => [
        ...c.userClubs,
        ...sampleClubs.where((club) => c.joinedSampleClubIds.contains(club.id)),
      ];

  static bool isMyClub(Club club, AppController c) =>
      c.userClubs.any((e) => e.id == club.id) || c.joinedSampleClubIds.contains(club.id);

  static List<Club> allClubs(AppController c) => [...sampleClubs, ...c.userClubs];

  static List<PersonProfile> clubMembers(Club club, AppController c) {
    final result = <PersonProfile>[];
    for (final id in club.memberIds) {
      final p = personById(id, c);
      if (p != null) result.add(p);
    }
    return result;
  }

  static ClubStats clubStats(Club club, AppController c) {
    var steps = 0;
    var km = 0.0;
    for (final p in clubMembers(club, c)) {
      steps += p.totalSteps;
      km += p.totalKm;
    }
    return ClubStats(totalSteps: steps, totalKm: km, memberCount: club.memberIds.length);
  }

  static List<PersonProfile> leaderboardIndividuals(AppController c) {
    final all = peopleWithMe(c);
    all.sort((a, b) => b.totalSteps.compareTo(a.totalSteps));
    return all;
  }

  static List<Club> leaderboardClubs(AppController c) {
    final all = allClubs(c);
    all.sort((a, b) => clubStats(b, c).totalSteps.compareTo(clubStats(a, c).totalSteps));
    return all;
  }

  static List<String> allClubCodes(AppController c) => allClubs(c).map((e) => e.code).toList();
}
