// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/models.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';
import '../widgets/app_theme.dart';
import 'game_select_screen.dart';
import 'stats_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late UserProfile _profile;
  late List<DailyChallenge> _challenges;
  late List<bool> _weekActivity;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _load();
    // Pedir permiso de notificaciones después del primer frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkFirstTime();
    });
  }

  void _load() {
    setState(() {
      _profile      = StorageService.getProfile();
      _challenges   = StorageService.getTodayChallenges();
      _weekActivity = StorageService.getWeekActivity();
    });
  }

  // ── Primera vez: mostrar tutorial y pedir permiso ─────────────────────────
  Future<void> _checkFirstTime() async {
    if (_profile.gamesPlayed == 0) {
      await _showWelcome();
    }
    await _requestNotificationPermission();
  }

  Future<void> _showWelcome() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('🧠', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            ShaderMask(
              shaderCallback: (b) => const LinearGradient(
                  colors: [AppTheme.accent, AppTheme.accent2]).createShader(b),
              child: const Text('¡Bienvenido a NeuroFlow!',
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                  textAlign: TextAlign.center),
            ),
            const SizedBox(height: 16),
            _welcomeItem('🎮', '15 juegos cognitivos', 'Memoria, velocidad, lógica y más'),
            _welcomeItem('📈', 'Niveles infinitos', 'La dificultad se adapta a ti'),
            _welcomeItem('🔥', 'Retos diarios', 'Mantén tu racha cada día'),
            _welcomeItem('📊', 'Estadísticas', 'Monitorea tu progreso'),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: const Text('¡Empezar a entrenar!',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _welcomeItem(String emoji, String title, String subtitle) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [
      Text(emoji, style: const TextStyle(fontSize: 22)),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 13)),
        Text(subtitle, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
      ]),
    ]),
  );

  // ── Permiso notificaciones Android 13+ ────────────────────────────────────
  Future<void> _requestNotificationPermission() async {
    final status = await Permission.notification.status;
    if (status.isDenied) {
      final result = await Permission.notification.request();
      if (result.isGranted && _profile.notificationsEnabled) {
        await NotificationService.scheduleDailyReminder(
          hour: _profile.notificationHour,
          minute: _profile.notificationMinute,
        );
      }
    }
  }

  int get _neuroIndex {
    if (_profile.skillScores.isEmpty) return 0;
    return (_profile.skillScores.values.reduce((a, b) => a + b) / _profile.skillScores.length).round();
  }

  // ── Marcar reto como completado ───────────────────────────────────────────
  void _onGameEnd(String gameId) {
    final challenges = StorageService.getTodayChallenges();
    for (int i = 0; i < challenges.length; i++) {
      if (challenges[i].gameId == gameId && !challenges[i].completed) {
        StorageService.markChallengeCompleted(i);
        break;
      }
    }
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(child: Column(children: [
        _buildTopBar(),
        Expanded(child: IndexedStack(index: _selectedTab, children: [
          _buildHomeTab(),
          GameSelectScreen(
            onBack: () => setState(() => _selectedTab = 0),
            onGameEnd: _onGameEnd,
          ),
          StatsScreen(profile: _profile),
          SettingsScreen(profile: _profile, onSave: _load),
        ])),
        _buildBottomNav(),
      ])),
    );
  }

  Widget _buildTopBar() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    decoration: BoxDecoration(
      color: AppTheme.surface,
      border: Border(bottom: BorderSide(color: AppTheme.border)),
    ),
    child: Row(children: [
      ShaderMask(
        shaderCallback: (b) => const LinearGradient(
            colors: [AppTheme.accent, AppTheme.accent2]).createShader(b),
        child: const Text('NeuroFlow',
            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
      ),
      const Spacer(),
      _topStat('${_profile.totalScore}', 'pts', AppTheme.accent),
      const SizedBox(width: 16),
      _topStat('${_profile.streak}', 'racha 🔥', AppTheme.accent3),
    ]),
  );

  Widget _topStat(String val, String lbl, Color color) => Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
    Text(val, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 16)),
    Text(lbl, style: const TextStyle(color: AppTheme.textMuted, fontSize: 10)),
  ]);

  Widget _buildHomeTab() => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _buildHero().animate().fadeIn(duration: 400.ms).slideY(begin: 0.15),
      const SizedBox(height: 20),
      _buildNeuroCard().animate().fadeIn(delay: 100.ms),
      const SizedBox(height: 20),
      _buildWeekStreak().animate().fadeIn(delay: 150.ms),
      const SizedBox(height: 20),
      _buildSkillRings().animate().fadeIn(delay: 200.ms),
      const SizedBox(height: 20),
      _buildDailyChallenges().animate().fadeIn(delay: 250.ms),
      const SizedBox(height: 24),
      _buildPlayButton().animate().fadeIn(delay: 300.ms),
    ]),
  );

  Widget _buildHero() {
    final h = DateTime.now().hour;
    final greeting = h < 12 ? 'Buenos días' : h < 18 ? 'Buenas tardes' : 'Buenas noches';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$greeting 👋', style: const TextStyle(color: AppTheme.textMuted, fontSize: 14)),
      const SizedBox(height: 6),
      const Text('Entrena tu mente',
          style: TextStyle(color: AppTheme.textPrimary, fontSize: 30, fontWeight: FontWeight.w800, height: 1.1)),
      const SizedBox(height: 4),
      Text(_profile.gamesPlayed == 0
          ? 'Comienza tu primera partida hoy'
          : '${_profile.gamesPlayed} partidas jugadas hasta ahora',
          style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
    ]);
  }

  Widget _buildNeuroCard() => GlassCard(child: Row(children: [
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Índice NeuroFlow', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
      const SizedBox(height: 4),
      ShaderMask(
        shaderCallback: (b) => const LinearGradient(
            colors: [AppTheme.accent, AppTheme.accent2]).createShader(b),
        child: Text('$_neuroIndex',
            style: const TextStyle(color: Colors.white, fontSize: 44, fontWeight: FontWeight.w800)),
      ),
      Text(_indexLabel(_neuroIndex), style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
    ]),
    const Spacer(),
    SizedBox(width: 80, height: 80, child: Stack(fit: StackFit.expand, children: [
      CircularProgressIndicator(value: 1.0, strokeWidth: 7, color: Colors.white.withOpacity(0.07)),
      CircularProgressIndicator(
        value: (_neuroIndex / 100).clamp(0.0, 1.0),
        strokeWidth: 7, color: AppTheme.accent, strokeCap: StrokeCap.round),
      Center(child: Text('$_neuroIndex%',
          style: const TextStyle(color: AppTheme.accent, fontSize: 13, fontWeight: FontWeight.w800))),
    ])),
  ]));

  String _indexLabel(int idx) {
    if (idx < 20) return 'Principiante 🌱';
    if (idx < 40) return 'Aprendiz 📚';
    if (idx < 60) return 'Intermedio ⚡';
    if (idx < 80) return 'Avanzado 🔥';
    return 'Élite ⭐';
  }

  Widget _buildWeekStreak() {
    const days = ['L','M','M','J','V','S','D'];
    final today = DateTime.now().weekday - 1;
    return GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('RACHA SEMANAL', style: TextStyle(color: AppTheme.textMuted, fontSize: 11, letterSpacing: 1)),
      const SizedBox(height: 14),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: List.generate(7, (i) {
        final isToday = i == today;
        final played  = i < _weekActivity.length && _weekActivity[i];
        return Column(children: [
          AnimatedContainer(duration: const Duration(milliseconds: 300),
            width: 38, height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: played ? AppTheme.accent3.withOpacity(0.2) : AppTheme.surface2,
              border: Border.all(
                color: isToday ? AppTheme.accent : (played ? AppTheme.accent3 : AppTheme.border),
                width: isToday ? 2 : 1),
            ),
            child: Center(child: Text(played ? '✓' : days[i],
                style: TextStyle(
                  color: played ? AppTheme.accent3 : (isToday ? AppTheme.accent : AppTheme.textMuted),
                  fontSize: 12, fontWeight: FontWeight.w700)))),
          const SizedBox(height: 4),
          Text(days[i], style: const TextStyle(color: AppTheme.textMuted, fontSize: 10)),
        ]);
      })),
    ]));
  }

  Widget _buildSkillRings() {
    final cats = CognitiveCategory.values;
    return GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('HABILIDADES', style: TextStyle(color: AppTheme.textMuted, fontSize: 11, letterSpacing: 1)),
      const SizedBox(height: 16),
      Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: cats.map((c) {
        final score = _profile.skillScores[c.name] ?? 0.0;
        return SkillRing(
          value: score / 100,
          color: AppTheme.categoryColor(c.name),
          label: c.label.length > 3 ? c.label.substring(0, 3) : c.label,
          score: score.round().toString(),
        );
      }).toList()),
    ]));
  }

  Widget _buildDailyChallenges() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('RETOS DE HOY', style: TextStyle(color: AppTheme.textMuted, fontSize: 11, letterSpacing: 1, fontWeight: FontWeight.w600)),
    const SizedBox(height: 12),
    ..._challenges.asMap().entries.map((e) => _challengeCard(e.key, e.value)),
  ]);

  Widget _challengeCard(int idx, DailyChallenge c) {
    final game = allGames.firstWhere((g) => g.id == c.gameId, orElse: () => allGames.first);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: c.completed ? null : () => setState(() => _selectedTab = 1),
          child: GlassCard(
            borderColor: c.completed ? AppTheme.accent3.withOpacity(0.4) : AppTheme.border,
            child: Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(color: AppTheme.surface2, borderRadius: BorderRadius.circular(14)),
                child: Center(child: Text(game.emoji, style: const TextStyle(fontSize: 22))),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c.title, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 2),
                Text(c.description, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
              ])),
              const SizedBox(width: 10),
              c.completed
                  ? const Icon(Icons.check_circle_rounded, color: AppTheme.accent3, size: 28)
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppTheme.accent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
                      ),
                      child: Text('+${c.bonusPoints}',
                          style: const TextStyle(color: AppTheme.accent, fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayButton() => Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => setState(() => _selectedTab = 1),
      child: Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppTheme.accent, AppTheme.accent2]),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: AppTheme.accent.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('🎮', style: TextStyle(fontSize: 22)),
            SizedBox(width: 10),
            Text('Jugar ahora',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
          ]),
        ),
      ),
    ),
  );

  Widget _buildBottomNav() {
    final items = [
      (Icons.home_rounded, 'Inicio'),
      (Icons.sports_esports_rounded, 'Jugar'),
      (Icons.bar_chart_rounded, 'Stats'),
      (Icons.settings_rounded, 'Ajustes'),
    ];
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: AppTheme.border)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: items.asMap().entries.map((e) {
          final selected = _selectedTab == e.key;
          return Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => setState(() => _selectedTab = e.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? AppTheme.accent.withOpacity(0.12) : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(e.value.$1, color: selected ? AppTheme.accent : AppTheme.textMuted, size: 24),
                  const SizedBox(height: 2),
                  Text(e.value.$2, style: TextStyle(
                      color: selected ? AppTheme.accent : AppTheme.textMuted,
                      fontSize: 10, fontWeight: selected ? FontWeight.w700 : FontWeight.normal)),
                ]),
              ),
            ),
          );
        }).toList()),
    );
  }
}
