// lib/services/storage_service.dart
import 'package:hive_flutter/hive_flutter.dart';
import '../models/models.dart';

class StorageService {
  static const String _profileBox = 'profile';
  static const String _sessionsBox = 'sessions';
  static const String _dailyBox = 'daily';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(GameSessionAdapter());
    Hive.registerAdapter(UserProfileAdapter());
    await Hive.openBox<UserProfile>(_profileBox);
    await Hive.openBox<GameSession>(_sessionsBox);
    await Hive.openBox(_dailyBox);
  }

  // ─── Perfil ───────────────────────────────────────────────────────────────
  static UserProfile getProfile() {
    final box = Hive.box<UserProfile>(_profileBox);
    if (box.isEmpty) {
      final profile = UserProfile();
      box.put('user', profile);
      return profile;
    }
    return box.get('user')!;
  }

  static Future<void> saveProfile(UserProfile profile) async {
    await profile.save();
  }

  // ─── Sesiones ─────────────────────────────────────────────────────────────
  static Future<void> saveSession(GameSession session) async {
    final box = Hive.box<GameSession>(_sessionsBox);
    await box.add(session);
  }

  static List<GameSession> getRecentSessions({int limit = 10}) {
    final box = Hive.box<GameSession>(_sessionsBox);
    final sessions = box.values.toList();
    sessions.sort((a, b) => b.playedAt.compareTo(a.playedAt));
    return sessions.take(limit).toList();
  }

  static List<GameSession> getSessionsForWeek(DateTime weekStart) {
    final box = Hive.box<GameSession>(_sessionsBox);
    final end = weekStart.add(const Duration(days: 7));
    return box.values
        .where((s) => s.playedAt.isAfter(weekStart) && s.playedAt.isBefore(end))
        .toList();
  }

  // ─── Racha ────────────────────────────────────────────────────────────────
  static void updateStreak(UserProfile profile) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (profile.lastPlayedDate == null) {
      profile.streak = 1;
    } else {
      final last = DateTime(
        profile.lastPlayedDate!.year,
        profile.lastPlayedDate!.month,
        profile.lastPlayedDate!.day,
      );
      final diff = today.difference(last).inDays;
      if (diff == 1) {
        profile.streak += 1;
      } else if (diff > 1) {
        profile.streak = 1;
      }
      // diff == 0 → mismo día, no cambia racha
    }
    profile.lastPlayedDate = now;
  }

  // ─── ELO adaptativo ──────────────────────────────────────────────────────
  static int computeNewElo(int currentElo, bool won, int roundScore) {
    const k = 32;
    final expected = 1 / (1 + pow10(-(currentElo - 1000) / 400));
    final actual = won ? 1.0 : 0.0;
    final delta = (k * (actual - expected)).round();
    return (currentElo + delta).clamp(100, 9999);
  }

  static double pow10(double x) => x >= 0 ? _pow(10, x) : 1 / _pow(10, -x);
  static double _pow(double base, double exp) {
    if (exp == 0) return 1;
    double result = 1;
    for (int i = 0; i < exp.floor(); i++) result *= base;
    return result;
  }

  // ─── Skill score (0-100) ─────────────────────────────────────────────────
  static void updateSkillScore(UserProfile profile, CognitiveCategory cat, int score) {
    final key = cat.name;
    final current = profile.skillScores[key] ?? 0.0;
    // Media móvil exponencial
    profile.skillScores[key] = (current * 0.7 + (score / 10.0).clamp(0, 100) * 0.3);
  }

  // ─── Retos diarios ───────────────────────────────────────────────────────
  static String get _todayKey {
    final now = DateTime.now();
    return 'daily_${now.year}_${now.month}_${now.day}';
  }

  static List<DailyChallenge> getTodayChallenges() {
    final box = Hive.box(_dailyBox);
    final key = _todayKey;
    if (!box.containsKey(key)) {
      final challenges = _generateDailyChallenges();
      box.put(key, challenges.map((c) => {
        'gameId': c.gameId,
        'title': c.title,
        'description': c.description,
        'targetValue': c.targetValue,
        'rewardBadge': c.rewardBadge,
        'bonusPoints': c.bonusPoints,
        'completed': false,
      }).toList());
      return challenges;
    }
    final raw = (box.get(key) as List).cast<Map>();
    return raw.map((m) => DailyChallenge(
      gameId: m['gameId'],
      title: m['title'],
      description: m['description'],
      targetValue: m['targetValue'],
      rewardBadge: m['rewardBadge'],
      bonusPoints: m['bonusPoints'],
      completed: m['completed'] ?? false,
    )).toList();
  }

  static void markChallengeCompleted(int index) {
    final box = Hive.box(_dailyBox);
    final key = _todayKey;
    final raw = (box.get(key) as List).cast<Map>();
    raw[index]['completed'] = true;
    box.put(key, raw);
  }

  static List<DailyChallenge> _generateDailyChallenges() {
    final now = DateTime.now();
    final seed = now.day + now.month * 31;
    final gameIds = allGames.map((g) => g.id).toList();
    // Seleccionar 3 juegos distintos de forma determinista por día
    final idx1 = seed % gameIds.length;
    final idx2 = (seed * 3 + 7) % gameIds.length;
    final idx3 = (seed * 7 + 13) % gameIds.length;
    final selected = [gameIds[idx1], gameIds[idx2 == idx1 ? (idx2 + 1) % gameIds.length : idx2], gameIds[idx3 == idx1 || idx3 == idx2 ? (idx3 + 2) % gameIds.length : idx3]];

    return [
      DailyChallenge(gameId: selected[0], title: '🎯 Reto de Precisión', description: 'Alcanza 300 puntos sin errores', targetValue: 300, rewardBadge: 'precision', bonusPoints: 150),
      DailyChallenge(gameId: selected[1], title: '⚡ Reto de Velocidad', description: 'Completa 5 rondas en menos de 60s', targetValue: 5, rewardBadge: 'speed', bonusPoints: 200),
      DailyChallenge(gameId: selected[2], title: '🔥 Reto Sin Fallos', description: 'Llega al nivel 5 sin cometer errores', targetValue: 5, rewardBadge: 'flawless', bonusPoints: 250),
    ];
  }

  // ─── Días jugados esta semana ─────────────────────────────────────────────
  static List<bool> getWeekActivity() {
    final now = DateTime.now();
    final weekday = now.weekday; // 1=Lun, 7=Dom
    final monday = now.subtract(Duration(days: weekday - 1));
    final box = Hive.box<GameSession>(_sessionsBox);
    return List.generate(7, (i) {
      final day = DateTime(monday.year, monday.month, monday.day + i);
      return box.values.any((s) {
        final d = DateTime(s.playedAt.year, s.playedAt.month, s.playedAt.day);
        return d == day;
      });
    });
  }
}
