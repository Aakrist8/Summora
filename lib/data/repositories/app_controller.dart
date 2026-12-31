import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:pedometer/pedometer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:summora/data/local/storage_keys.dart';
import 'package:summora/features/activity/services/step_service.dart';
import 'package:summora/features/social/models/club_model.dart';
import 'package:summora/features/activity/services/background_step_sync.dart';

import 'package:summora/data/repositories/expedition_repository.dart';
import 'package:summora/data/models/models.dart';

class AppController extends ChangeNotifier {
  static const _key = StorageKeys.appState;

  SharedPreferences? _prefs;
  StreamSubscription<StepCount>? _stepSub;

  bool loaded = false;
  bool onboardingSeen = false;
  bool pedometerAvailable = false;
  String? pedometerStatus;

  String userName = 'Alex Carter';
  DateTime joinedDate = DateTime.now();
  int dailyGoal = 10000;
  double strideCm = 75;

  int? _lastRawSteps;
  final Map<String, int> dailySteps = {};
  final List<RunRecord> runs = [];
  final Map<String, String> achievements = {}; // id -> iso date
  final Map<String, String> checkpointUnlockDates = {}; // runId/cpId -> iso

  // ----- profile details (Phase 1 polish, mirrors YatraAhead profile) -----
  String email = '';
  String phone = '';
  String contactLocation = '';
  String bio = '';
  String? profilePhotoPath;

  // ----- own postcard customisation (shown in Social + Profile) -----
  String postcardThemeId = 'pine';
  String postcardQuote = 'Every step is a summit in progress.';
  String postcardCoverUrl = '';
  bool postcardShowStats = true;
  bool postcardShowAchievements = true;

  // ----- social / clubs (local Phase 1) -----
  final List<String> followedPersonIds = [];
  final List<Club> userClubs = [];
  final List<String> joinedSampleClubIds = [];

  // ----- Phase 2: background sync + notifications -----
  bool backgroundSyncEnabled = true;
  bool notificationsEnabled = true;
  bool dailyReminderEnabled = false;
  String? bgStatus;
  DateTime? bgLastSyncAt;
  Timer? _bgMergeTimer;
  void Function(Expedition, Checkpoint)? onCheckpointUnlocked;
  void Function(Expedition)? onExpeditionCompleted;

  final List<PendingUnlock> pendingUnlocks = [];
  Expedition? pendingCompletion;
  RunRecord? pendingCompletionRun;

  // ---------- derived getters ----------

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  RunRecord? get activeRun {
    for (final r in runs) {
      if (r.isActive) return r;
    }
    return null;
  }

  Expedition? get activeExpedition {
    final r = activeRun;
    return r == null ? null : expeditionById(r.expeditionId);
  }

  double get activeKm => activeRun?.kmCovered ?? 0;

  int get todaySteps => dailySteps[dayKey(DateTime.now())] ?? 0;

  double get todayKm => stepsToKm(todaySteps);

  double stepsToKm(int steps) => steps * strideCm / 100000;

  int get lifetimeSteps => dailySteps.values.fold(0, (a, b) => a + b);

  double get lifetimeKm => stepsToKm(lifetimeSteps);

  double get expeditionKmTotal => runs.fold(0.0, (a, r) => a + r.kmCovered);

  int get totalExpeditionsCompleted => runs.where((r) => r.isCompleted).length;

  int get totalCheckpointsUnlocked =>
      runs.fold(0, (a, r) => a + r.unlockedCheckpointIds.length);

  String get initials {
    final parts = userName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'S';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  PendingUnlock? get lastUnlock {
    if (runs.isEmpty) return null;
    // most recently unlocked = last run (active/history) with unlocks, last checkpoint in its list
    for (final r in runs.reversed) {
      if (r.unlockedCheckpointIds.isEmpty) continue;
      final exp = expeditionById(r.expeditionId);
      final cpId = r.unlockedCheckpointIds.last;
      final cp = exp.checkpoints.firstWhere((c) => c.id == cpId);
      return PendingUnlock(expedition: exp, checkpoint: cp, runId: r.id);
    }
    return null;
  }

  String? unlockDateOf(String runId, String cpId) => checkpointUnlockDates['$runId/$cpId'];

  // ---------- lifecycle ----------

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_key);
    if (raw != null) {
      try {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        userName = j['userName'] as String? ?? userName;
        if (j['joinedDate'] != null) joinedDate = DateTime.parse(j['joinedDate'] as String);
        dailyGoal = j['dailyGoal'] as int? ?? dailyGoal;
        strideCm = (j['strideCm'] as num?)?.toDouble() ?? strideCm;
        _lastRawSteps = j['lastRawSteps'] as int?;
        onboardingSeen = j['onboardingSeen'] as bool? ?? false;
        (j['dailySteps'] as Map?)?.forEach((k, v) {
          dailySteps[k.toString()] = (v as num).toInt();
        });
        (j['runs'] as List?)?.forEach((r) {
          runs.add(RunRecord.fromJson(r as Map<String, dynamic>));
        });
        (j['achievements'] as Map?)?.forEach((k, v) {
          achievements[k.toString()] = v.toString();
        });
        (j['checkpointUnlockDates'] as Map?)?.forEach((k, v) {
          checkpointUnlockDates[k.toString()] = v.toString();
        });
        email = j['email'] as String? ?? '';
        phone = j['phone'] as String? ?? '';
        contactLocation = j['contactLocation'] as String? ?? '';
        bio = j['bio'] as String? ?? '';
        profilePhotoPath = j['profilePhotoPath'] as String?;
        postcardThemeId = j['postcardThemeId'] as String? ?? postcardThemeId;
        postcardQuote = j['postcardQuote'] as String? ?? postcardQuote;
        postcardCoverUrl = j['postcardCoverUrl'] as String? ?? '';
        postcardShowStats = j['postcardShowStats'] as bool? ?? true;
        postcardShowAchievements = j['postcardShowAchievements'] as bool? ?? true;
        followedPersonIds
          ..clear()
          ..addAll((j['followedPersonIds'] as List?)?.map((e) => e.toString()) ?? []);
        userClubs
          ..clear()
          ..addAll((j['userClubs'] as List?)
                  ?.map((e) => Club.fromJson(e as Map<String, dynamic>)) ??
              []);
        joinedSampleClubIds
          ..clear()
          ..addAll((j['joinedSampleClubIds'] as List?)?.map((e) => e.toString()) ?? []);
        backgroundSyncEnabled = j['backgroundSyncEnabled'] as bool? ?? true;
        notificationsEnabled = j['notificationsEnabled'] as bool? ?? true;
        dailyReminderEnabled = j['dailyReminderEnabled'] as bool? ?? false;
      } catch (_) {
        // corrupted state: start fresh
      }
    }
    loaded = true;
    _evaluateAchievements();
    await _save();
    notifyListeners();
    unawaited(refreshBackgroundStatus());
    unawaited(mergeBackgroundPending());
    _bgMergeTimer = Timer.periodic(const Duration(seconds: 20), (_) => unawaited(mergeBackgroundPending()));
    unawaited(_startPedometer());
  }

  Future<void> _startPedometer() async {
    final service = StepService();
    pedometerStatus = await service.ensurePermission();
    if (pedometerStatus != null) notifyListeners();
    try {
      _stepSub = service.steps.listen(
        (event) {
          pedometerAvailable = true;
          unawaited(_onRawSteps(event.steps));
        },
        onError: (Object e) {
          pedometerAvailable = false;
          pedometerStatus = 'Step sensor unavailable on this device';
          notifyListeners();
        },
      );
    } catch (e) {
      pedometerAvailable = false;
      pedometerStatus = 'Step sensor unavailable on this device';
    }
  }

  Future<void> _onRawSteps(int raw) async {
    _lastRawSteps = raw;
    // Claim against the shared persisted baseline so foreground stream and
    // background syncs never count the same steps twice (Phase 2).
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final delta = await BackgroundStepSync.claimDelta(raw, prefs: prefs);
    if (delta > 0) addSteps(delta);
  }

  // ---------- core actions ----------

  void addSteps(int delta) => _applySteps(delta, dayKey(DateTime.now()));

  void _applySteps(int delta, String day) {
    if (delta <= 0) return;
    dailySteps[day] = (dailySteps[day] ?? 0) + delta;

    final run = activeRun;
    if (run != null) {
      final exp = expeditionById(run.expeditionId);
      final oldKm = run.kmCovered;
      final newKm = math.min(oldKm + stepsToKm(delta), exp.totalKm);
      run.kmCovered = newKm;
      for (final cp in exp.checkpoints) {
        if (cp.km > oldKm && cp.km <= newKm && !run.unlockedCheckpointIds.contains(cp.id)) {
          run.unlockedCheckpointIds.add(cp.id);
          checkpointUnlockDates['${run.id}/${cp.id}'] = DateTime.now().toIso8601String();
          pendingUnlocks.add(PendingUnlock(expedition: exp, checkpoint: cp, runId: run.id));
          onCheckpointUnlocked?.call(exp, cp);
        }
      }
      if (newKm >= exp.totalKm && run.isActive) {
        run.status = 'completed';
        run.endDate = DateTime.now();
        pendingCompletion = exp;
        pendingCompletionRun = run;
        onExpeditionCompleted?.call(exp);
      }
    }
    _evaluateAchievements();
    unawaited(_save());
    notifyListeners();
  }

  void simulateSteps(int delta) => addSteps(delta);

  void completeOnboarding({String? name}) {
    onboardingSeen = true;
    if (name != null && name.trim().isNotEmpty) userName = name.trim();
    _evaluateAchievements();
    unawaited(_save());
    notifyListeners();
  }

  void startExpedition(Expedition exp) {
    final current = activeRun;
    if (current != null && current.expeditionId == exp.id) return;
    if (current != null) {
      current.status = 'abandoned';
      current.endDate = DateTime.now();
    }
    final now = DateTime.now();
    final run = RunRecord(
      id: '${exp.id}_${now.millisecondsSinceEpoch}',
      expeditionId: exp.id,
      startDate: now,
      kmCovered: 0,
    );
    // start checkpoint (0 km) is unlocked immediately, without a celebration modal
    for (final cp in exp.checkpoints) {
      if (cp.km <= 0) {
        run.unlockedCheckpointIds.add(cp.id);
        checkpointUnlockDates['${run.id}/${cp.id}'] = now.toIso8601String();
      }
    }
    runs.add(run);
    _evaluateAchievements();
    unawaited(_save());
    notifyListeners();
  }

  void acknowledgeUnlock(PendingUnlock u) {
    pendingUnlocks.remove(u);
    notifyListeners();
  }

  void acknowledgeCompletion() {
    pendingCompletion = null;
    pendingCompletionRun = null;
    notifyListeners();
  }

  void _evaluateAchievements() {
    void award(String id, bool cond) {
      if (cond && !achievements.containsKey(id)) {
        achievements[id] = DateTime.now().toIso8601String();
      }
    }

    award('first_steps', lifetimeSteps >= 1000);
    award('first_expedition', runs.isNotEmpty);
    award('first_checkpoint', totalCheckpointsUnlocked >= 2 || runs.any((r) => r.unlockedCheckpointIds.length > 1));
    award('km10', expeditionKmTotal >= 10);
    award('km50', expeditionKmTotal >= 50);
    award('km100', expeditionKmTotal >= 100);
    award('km250', expeditionKmTotal >= 250);
    award('first_finish', totalExpeditionsCompleted >= 1);
  }

  // ---------- settings ----------

  void setUserName(String name) {
    if (name.trim().isEmpty) return;
    userName = name.trim();
    unawaited(_save());
    notifyListeners();
  }

  void setDailyGoal(int goal) {
    dailyGoal = goal.clamp(1000, 50000);
    unawaited(_save());
    notifyListeners();
  }

  void setStrideCm(double cm) {
    strideCm = cm.clamp(40, 120);
    unawaited(_save());
    notifyListeners();
  }

  // ---------- profile / postcard / social / clubs ----------

  void updateProfile({String? name, String? email, String? phone, String? location, String? bio, String? photoPath}) {
    if (name != null && name.trim().isNotEmpty) userName = name.trim();
    if (email != null) this.email = email.trim();
    if (phone != null) this.phone = phone.trim();
    if (location != null) contactLocation = location.trim();
    if (bio != null) this.bio = bio.trim();
    if (photoPath != null) profilePhotoPath = photoPath;
    unawaited(_save());
    notifyListeners();
  }

  void clearProfilePhoto() {
    profilePhotoPath = null;
    unawaited(_save());
    notifyListeners();
  }

  void setPostcardConfig({
    required String themeId,
    required String quote,
    required String coverUrl,
    required bool showStats,
    required bool showAchievements,
  }) {
    postcardThemeId = themeId;
    postcardQuote = quote.trim();
    postcardCoverUrl = coverUrl;
    postcardShowStats = showStats;
    postcardShowAchievements = showAchievements;
    unawaited(_save());
    notifyListeners();
  }

  bool isFollowing(String personId) => followedPersonIds.contains(personId);

  void toggleFollowPerson(String personId) {
    if (followedPersonIds.contains(personId)) {
      followedPersonIds.remove(personId);
    } else {
      followedPersonIds.add(personId);
    }
    unawaited(_save());
    notifyListeners();
  }

  Club createClub({required String name, List<String> inviteIds = const [], List<String> reservedCodes = const []}) {
    final letters = name.replaceAll(RegExp(r'[^A-Za-z]'), '').toUpperCase();
    final prefix = (letters.length >= 4 ? letters.substring(0, 4) : ('${letters}CLUB')).substring(0, 4);
    final rnd = math.Random();
    String code;
    do {
      code = '$prefix-${1000 + rnd.nextInt(9000)}';
    } while (reservedCodes.contains(code) || userClubs.any((c) => c.code == code));
    final club = Club(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim().isEmpty ? 'My Club' : name.trim(),
      code: code,
      leaderId: 'you',
      memberIds: ['you', ...inviteIds.where((e) => e != 'you')],
      createdAtIso: DateTime.now().toIso8601String(),
    );
    userClubs.add(club);
    unawaited(_save());
    notifyListeners();
    return club;
  }

  Club? userClubById(String clubId) {
    for (final c in userClubs) {
      if (c.id == clubId) return c;
    }
    return null;
  }

  void joinSampleClub(String clubId) {
    if (!joinedSampleClubIds.contains(clubId)) joinedSampleClubIds.add(clubId);
    unawaited(_save());
    notifyListeners();
  }

  void joinUserClub(String clubId) {
    final club = userClubById(clubId);
    if (club == null) return;
    if (!club.memberIds.contains('you')) club.memberIds.add('you');
    unawaited(_save());
    notifyListeners();
  }

  void leaveClub(String clubId) {
    final idx = userClubs.indexWhere((c) => c.id == clubId);
    if (idx >= 0) {
      final club = userClubs[idx];
      if (club.leaderId == 'you') {
        userClubs.removeAt(idx);
      } else {
        club.memberIds.remove('you');
      }
    } else {
      joinedSampleClubIds.remove(clubId);
    }
    unawaited(_save());
    notifyListeners();
  }

  /// Only the leader of one of your own clubs can kick members out.
  void kickMember(String clubId, String personId) {
    final club = userClubById(clubId);
    if (club == null || club.leaderId != 'you' || personId == 'you') return;
    club.memberIds.remove(personId);
    unawaited(_save());
    notifyListeners();
  }

  // ---------- background sync + notifications (Phase 2) ----------

  Future<void> refreshBackgroundStatus() async {
    try {
      final prefs = _prefs ?? await SharedPreferences.getInstance();
      bgStatus = prefs.getString(BackgroundStepSync.keyStatus);
      final iso = prefs.getString(BackgroundStepSync.keyLastSync);
      bgLastSyncAt = iso == null ? null : DateTime.tryParse(iso);
      notifyListeners();
    } catch (_) {}
  }

  /// Merge steps claimed by background syncs (while the app was closed)
  /// into today's log and the active expedition. Safe to call often.
  Future<void> mergeBackgroundPending() async {
    try {
      final prefs = _prefs ?? await SharedPreferences.getInstance();
      final raw = prefs.getString(BackgroundStepSync.keyPending);
      if (raw == null || raw.isEmpty) return;
      final pending = BackgroundStepSync.decodePending(raw);
      if (pending.isEmpty) return;
      await prefs.remove(BackgroundStepSync.keyPending);
      pending.forEach((day, steps) => _applySteps(steps, day));
    } catch (_) {}
  }

  Future<void> syncBackgroundNowAndMerge() async {
    await BackgroundStepSync.run();
    await refreshBackgroundStatus();
    await mergeBackgroundPending();
    notifyListeners();
  }

  void setBackgroundSyncEnabled(bool v) {
    backgroundSyncEnabled = v;
    unawaited(_save());
    notifyListeners();
  }

  void setNotificationsEnabled(bool v) {
    notificationsEnabled = v;
    unawaited(_save());
    notifyListeners();
  }

  void setDailyReminderEnabled(bool v) {
    dailyReminderEnabled = v;
    unawaited(_save());
    notifyListeners();
  }

  Future<void> resetAll() async {
    dailySteps.clear();
    runs.clear();
    achievements.clear();
    checkpointUnlockDates.clear();
    email = '';
    phone = '';
    contactLocation = '';
    bio = '';
    profilePhotoPath = null;
    postcardThemeId = 'pine';
    postcardQuote = 'Every step is a summit in progress.';
    postcardCoverUrl = '';
    postcardShowStats = true;
    postcardShowAchievements = true;
    followedPersonIds.clear();
    userClubs.clear();
    joinedSampleClubIds.clear();
    backgroundSyncEnabled = true;
    notificationsEnabled = true;
    dailyReminderEnabled = false;
    pendingUnlocks.clear();
    pendingCompletion = null;
    pendingCompletionRun = null;
    joinedDate = DateTime.now();
    _evaluateAchievements();
    await _save();
    notifyListeners();
  }

  // ---------- persistence ----------

  Future<void> _save() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final j = <String, dynamic>{
      'userName': userName,
      'joinedDate': joinedDate.toIso8601String(),
      'dailyGoal': dailyGoal,
      'strideCm': strideCm,
      'lastRawSteps': _lastRawSteps,
      'onboardingSeen': onboardingSeen,
      'dailySteps': dailySteps,
      'runs': runs.map((r) => r.toJson()).toList(),
      'achievements': achievements,
      'checkpointUnlockDates': checkpointUnlockDates,
      'email': email,
      'phone': phone,
      'contactLocation': contactLocation,
      'bio': bio,
      'profilePhotoPath': profilePhotoPath,
      'postcardThemeId': postcardThemeId,
      'postcardQuote': postcardQuote,
      'postcardCoverUrl': postcardCoverUrl,
      'postcardShowStats': postcardShowStats,
      'postcardShowAchievements': postcardShowAchievements,
      'followedPersonIds': followedPersonIds,
      'userClubs': userClubs.map((c) => c.toJson()).toList(),
      'joinedSampleClubIds': joinedSampleClubIds,
      'backgroundSyncEnabled': backgroundSyncEnabled,
      'notificationsEnabled': notificationsEnabled,
      'dailyReminderEnabled': dailyReminderEnabled,
    };
    await prefs.setString(_key, jsonEncode(j));
  }

  @override
  void dispose() {
    _bgMergeTimer?.cancel();
    unawaited(_stepSub?.cancel() ?? Future.value());
    super.dispose();
  }
}
