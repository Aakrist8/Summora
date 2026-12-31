import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/social/repositories/social_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('search finds trekkers by name and place, including yourself', () {
    final c = AppController();
    final byName = SocialRepository.searchPeople('tenzin', c);
    expect(byName.length, 1);
    expect(byName.first.name, 'Tenzin Lama');

    final byPlace = SocialRepository.searchPeople('kyoto', c);
    expect(byPlace.single.id, 'yuki');

    final self = SocialRepository.searchPeople('alex', c);
    expect(self.single.id, 'you');

    final all = SocialRepository.searchPeople('', c);
    expect(all.first.id, 'you');
    expect(all.length, SocialRepository.samplePeople.length + 1);
  });

  test('club lookup by secret code is case-insensitive', () {
    final c = AppController();
    expect(SocialRepository.clubByCode('everest-101', c)?.name, 'Everest Chasers');
    expect(SocialRepository.clubByCode('  WALK-2049 ', c)?.leaderId, 'priya');
    expect(SocialRepository.clubByCode('NOPE-0000', c), isNull);
  });

  test('club stats sum member steps and kilometres', () {
    final c = AppController();
    final club = SocialRepository.clubById('everest-chasers', c)!;
    final stats = SocialRepository.clubStats(club, c);
    expect(stats.memberCount, 4);
    var expectedSteps = 0;
    var expectedKm = 0.0;
    for (final id in club.memberIds) {
      final p = SocialRepository.personById(id, c)!;
      expectedSteps += p.totalSteps;
      expectedKm += p.totalKm;
    }
    expect(stats.totalSteps, expectedSteps);
    expect(stats.totalKm, expectedKm);
  });

  test('leaderboard is sorted by total steps descending', () {
    final c = AppController();
    final board = SocialRepository.leaderboardIndividuals(c);
    for (int i = 1; i < board.length; i++) {
      expect(board[i].totalSteps, lessThanOrEqualTo(board[i - 1].totalSteps));
    }
    final clubs = SocialRepository.leaderboardClubs(c);
    for (int i = 1; i < clubs.length; i++) {
      expect(SocialRepository.clubStats(clubs[i], c).totalSteps,
          lessThanOrEqualTo(SocialRepository.clubStats(clubs[i - 1], c).totalSteps));
    }
  });

  test('creating a club makes you leader, generates a code, and kick works', () async {
    final c = AppController();
    await c.init();
    final club = c.createClub(name: 'Test Trekkers', inviteIds: ['priya'], reservedCodes: SocialRepository.allClubCodes(c));
    expect(club.leaderId, 'you');
    expect(club.code, matches(RegExp(r'^[A-Z]{4}-\d{4}$')));
    expect(club.memberIds, containsAll(['you', 'priya']));

    c.kickMember(club.id, 'priya');
    expect(club.memberIds, ['you']);
    // Leader cannot kick themselves out via kickMember.
    c.kickMember(club.id, 'you');
    expect(club.memberIds, ['you']);
  });
}
