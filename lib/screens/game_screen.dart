// lib/screens/game_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/models.dart';
import '../services/storage_service.dart';
import '../widgets/app_theme.dart';
import '../games/game_memory_sequence.dart';
import '../games/game_visual_memory.dart';
import '../games/game_card_pairs.dart';
import '../games/game_color_memory.dart';
import '../games/game_reaction.dart';
import '../games/game_tap_target.dart';
import '../games/game_mental_math.dart';
import '../games/game_true_false.dart';
import '../games/game_word_scramble.dart';
import '../games/game_categories.dart';
import '../games/game_stroop.dart';
import '../games/game_odd_one_out.dart';
import '../games/game_next_sequence.dart';
import '../games/game_hanoi.dart';
import '../games/game_dual_sort.dart';

typedef GameCompleteCallback = void Function(int score, int level);

enum GameMode { countdown, zen }

class GameScreen extends StatefulWidget {
  final GameDefinition game;
  final GameCompleteCallback onComplete;

  const GameScreen({super.key, required this.game, required this.onComplete});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  int _score    = 0;
  int _level    = 1;
  bool _gameOver    = false;
  bool _started     = false;
  bool _showResults = false;
  bool _paused      = false;
  GameMode _mode = GameMode.countdown;
  Key _gameKey   = UniqueKey();
  final DateTime _startTime = DateTime.now();

  // Zen mode: rondas completadas para terminar el juego
  int _zenRounds = 0;
  static const int _zenMaxRounds = 10;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Detecta cuando la app va a segundo plano → pausa el juego
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && !_gameOver && _started) {
      setState(() => _paused = true);
    }
    if (state == AppLifecycleState.resumed && _paused) {
      setState(() => _paused = false);
    }
  }

  void _addScore(int pts) {
    if (!mounted || _gameOver || _paused) return;
    setState(() {
      _score += pts;
      if (_mode == GameMode.zen) {
        _zenRounds++;
        // En modo Zen terminamos después de X rondas
        if (_zenRounds >= _zenMaxRounds) _endGame();
      }
    });
  }

  void _setLevel(int l) {
    if (mounted && !_gameOver) setState(() => _level = l);
  }

  void _endGame() {
    if (_gameOver || !mounted) return;
    setState(() => _gameOver = true);
    _saveSession();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _showResults = true);
    });
  }

  void _saveSession() {
    final profile = StorageService.getProfile();
    final duration = DateTime.now().difference(_startTime).inSeconds;
    StorageService.saveSession(GameSession(
      gameId: widget.game.id,
      score: _score, level: _level,
      playedAt: DateTime.now(),
      durationSeconds: duration,
    ));
    StorageService.updateStreak(profile);
    profile.totalScore  += _score;
    profile.gamesPlayed += 1;
    if ((profile.bestScores[widget.game.id] ?? 0) < _score) {
      profile.bestScores[widget.game.id] = _score;
    }
    final currentElo = profile.skillLevels[widget.game.id] ?? 1000;
    profile.skillLevels[widget.game.id] =
        StorageService.computeNewElo(currentElo, _score > 100, _score);
    StorageService.updateSkillScore(profile, widget.game.category, _score);
    _checkBadges(profile);
    StorageService.saveProfile(profile);
    widget.onComplete(_score, _level);
  }

  void _checkBadges(UserProfile profile) {
    if (profile.gamesPlayed == 1)    profile.unlockedBadges.add('first_game');
    if (profile.streak >= 3)         profile.unlockedBadges.add('streak_3');
    if (profile.streak >= 7)         profile.unlockedBadges.add('streak_7');
    if (profile.streak >= 30)        profile.unlockedBadges.add('streak_30');
    if (profile.totalScore >= 1000)  profile.unlockedBadges.add('score_1000');
    if (profile.totalScore >= 10000) profile.unlockedBadges.add('score_10000');
    final played = StorageService.getRecentSessions(limit: 200).map((s) => s.gameId).toSet();
    if (played.length >= allGames.length) profile.unlockedBadges.add('all_games');
    profile.unlockedBadges = profile.unlockedBadges.toSet().toList();
  }

  void _replay() {
    setState(() {
      _score = 0; _level = 1; _gameOver = false;
      _showResults = false; _started = false;
      _paused = false; _zenRounds = 0;
      _gameKey = UniqueKey();
    });
  }

  void _goBack() {
    if (Navigator.canPop(context)) Navigator.pop(context);
  }

  Future<bool> _onWillPop() async {
    if (_showResults || !_started || _gameOver) return true;
    final exit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('¿Salir del juego?',
            style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
        content: const Text('Perderás el progreso de esta partida.',
            style: TextStyle(color: AppTheme.textMuted)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar', style: TextStyle(color: AppTheme.textMuted))),
          TextButton(onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Salir', style: TextStyle(color: AppTheme.accent4))),
        ],
      ),
    );
    return exit ?? false;
  }

  Widget _buildGame() {
    switch (widget.game.id) {
      case 'seq_numbers':   return GameMemorySequence(key: _gameKey, onScore: _addScore, onLevel: _setLevel, onEnd: _endGame, mode: _mode);
      case 'visual_memory': return GameVisualMemory(key: _gameKey, onScore: _addScore, onLevel: _setLevel, onEnd: _endGame, mode: _mode);
      case 'card_pairs':    return GameCardPairs(key: _gameKey, onScore: _addScore, onLevel: _setLevel, onEnd: _endGame, mode: _mode);
      case 'color_memory':  return GameColorMemory(key: _gameKey, onScore: _addScore, onLevel: _setLevel, onEnd: _endGame, mode: _mode);
      case 'reaction':      return GameReaction(key: _gameKey, onScore: _addScore, onLevel: _setLevel, onEnd: _endGame, mode: _mode);
      case 'tap_target':    return GameTapTarget(key: _gameKey, onScore: _addScore, onLevel: _setLevel, onEnd: _endGame, mode: _mode);
      case 'mental_math':   return GameMentalMath(key: _gameKey, onScore: _addScore, onLevel: _setLevel, onEnd: _endGame, mode: _mode);
      case 'true_false':    return GameTrueFalse(key: _gameKey, onScore: _addScore, onLevel: _setLevel, onEnd: _endGame, mode: _mode);
      case 'word_scramble': return GameWordScramble(key: _gameKey, onScore: _addScore, onLevel: _setLevel, onEnd: _endGame, mode: _mode);
      case 'categories':    return GameCategories(key: _gameKey, onScore: _addScore, onLevel: _setLevel, onEnd: _endGame, mode: _mode);
      case 'stroop':        return GameStroop(key: _gameKey, onScore: _addScore, onLevel: _setLevel, onEnd: _endGame, mode: _mode);
      case 'odd_one_out':   return GameOddOneOut(key: _gameKey, onScore: _addScore, onLevel: _setLevel, onEnd: _endGame, mode: _mode);
      case 'next_sequence': return GameNextSequence(key: _gameKey, onScore: _addScore, onLevel: _setLevel, onEnd: _endGame, mode: _mode);
      case 'hanoi':         return GameHanoi(key: _gameKey, onScore: _addScore, onLevel: _setLevel, onEnd: _endGame, mode: _mode);
      case 'dual_sort':     return GameDualSort(key: _gameKey, onScore: _addScore, onLevel: _setLevel, onEnd: _endGame, mode: _mode);
      default: return const Center(child: Text('Juego no encontrado'));
    }
  }

  @override
  Widget build(BuildContext context) {
    _started = true;
    final catColor = AppTheme.categoryColor(widget.game.category.name);

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: AppTheme.bg,
        body: SafeArea(
          child: _showResults
              ? _buildResultsView()
              : Stack(children: [
                  Column(children: [
                    _buildHeader(catColor),
                    _buildModeBar(),
                    Expanded(child: _buildGame()),
                  ]),
                  // Overlay de pausa
                  if (_paused) _buildPauseOverlay(),
                ]),
        ),
      ),
    );
  }

  Widget _buildPauseOverlay() => Container(
    color: Colors.black87,
    child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('⏸', style: TextStyle(fontSize: 56)),
      const SizedBox(height: 12),
      const Text('Juego pausado', style: TextStyle(color: AppTheme.textPrimary, fontSize: 22, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      const Text('Volviste a la app', style: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
      const SizedBox(height: 24),
      ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accent, foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
        onPressed: () => setState(() => _paused = false),
        child: const Text('▶  Continuar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
      const SizedBox(height: 12),
      TextButton(
        onPressed: _goBack,
        child: const Text('Salir del juego', style: TextStyle(color: AppTheme.textMuted)),
      ),
    ])),
  );

  Widget _buildHeader(Color catColor) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: AppTheme.surface,
      border: Border(bottom: BorderSide(color: AppTheme.border)),
    ),
    child: Row(children: [
      Material(
        color: AppTheme.surface2,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () async { if (await _onWillPop()) _goBack(); },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.arrow_back_ios_rounded, color: AppTheme.textPrimary, size: 14),
              SizedBox(width: 4),
              Text('Salir', style: TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Text(widget.game.emoji, style: const TextStyle(fontSize: 20)),
      const SizedBox(width: 6),
      Expanded(child: Text(widget.game.title,
          style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 15),
          overflow: TextOverflow.ellipsis)),
      _scorePill(_score.toString(), 'Score', catColor),
      const SizedBox(width: 8),
      _scorePill('Nv.$_level', 'Nivel', AppTheme.accent2),
    ]),
  );

  Widget _buildModeBar() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    color: AppTheme.surface,
    child: Row(children: [
      const Text('Modo:', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
      const SizedBox(width: 10),
      _modeBtn(GameMode.countdown, '⏱ Contrarreloj'),
      const SizedBox(width: 8),
      _modeBtn(GameMode.zen, '🧘 Zen (10 rondas)'),
    ]),
  );

  Widget _scorePill(String val, String lbl, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: AppTheme.surface2, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.border)),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(val, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13)),
      Text(lbl, style: const TextStyle(color: AppTheme.textMuted, fontSize: 9)),
    ]),
  );

  Widget _modeBtn(GameMode mode, String label) {
    final selected = _mode == mode;
    return GestureDetector(
      onTap: () {
        if (_mode == mode) return;
        setState(() { _mode = mode; _score = 0; _level = 1; _gameOver = false; _zenRounds = 0; _gameKey = UniqueKey(); });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppTheme.accent.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppTheme.accent : AppTheme.border),
        ),
        child: Text(label, style: TextStyle(
            color: selected ? AppTheme.accent : AppTheme.textMuted,
            fontSize: 11, fontWeight: selected ? FontWeight.w600 : FontWeight.normal)),
      ),
    );
  }

  Widget _buildResultsView() {
    final tier   = (_score / 200).floor().clamp(0, 4);
    final emojis = ['😐','😊','😄','🤩','🏆'];
    final msgs   = ['Sigue practicando','Bien hecho','¡Muy bien!','¡Excelente!','¡Increíble!'];
    final profile = StorageService.getProfile();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        const SizedBox(height: 20),
        Text(emojis[tier], style: const TextStyle(fontSize: 72))
            .animate().scale(duration: 500.ms, curve: Curves.elasticOut),
        const SizedBox(height: 16),
        GradientText(msgs[tier],
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800))
            .animate().fadeIn(delay: 150.ms),
        const SizedBox(height: 4),
        Text(widget.game.title, style: const TextStyle(color: AppTheme.textMuted, fontSize: 14))
            .animate().fadeIn(delay: 200.ms),
        const SizedBox(height: 28),
        GlassCard(child: Column(children: [
          ShaderMask(
            shaderCallback: (b) => const LinearGradient(
                colors: [AppTheme.accent, AppTheme.accent2]).createShader(b),
            child: Text(_score.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 60, fontWeight: FontWeight.w800)),
          ),
          const Text('PUNTOS', style: TextStyle(color: AppTheme.textMuted, fontSize: 11, letterSpacing: 1)),
          const SizedBox(height: 20),
          Row(children: [
            _statItem('Nivel',  _level.toString(),                                    AppTheme.accent2),
            _statItem('Mejor',  (profile.bestScores[widget.game.id] ?? 0).toString(), AppTheme.accent3),
            _statItem('Racha',  profile.streak.toString(),                            AppTheme.accent5),
            _statItem('Total',  profile.totalScore.toString(),                        AppTheme.accent),
          ]),
        ])).animate().fadeIn(delay: 300.ms).slideY(begin: 0.15),
        const SizedBox(height: 28),
        SizedBox(width: double.infinity, child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            backgroundColor: AppTheme.accent, foregroundColor: Colors.white, elevation: 4,
          ),
          onPressed: _replay,
          child: const Text('🔄  Jugar de nuevo', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        )).animate().fadeIn(delay: 400.ms),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            foregroundColor: AppTheme.textPrimary,
            side: const BorderSide(color: AppTheme.border),
          ),
          onPressed: _goBack,
          child: const Text('← Volver al inicio', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        )).animate().fadeIn(delay: 500.ms),
        const SizedBox(height: 20),
      ]),
    );
  }

  Widget _statItem(String lbl, String val, Color color) => Expanded(child: Column(children: [
    Text(val, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 18)),
    const SizedBox(height: 2),
    Text(lbl, style: const TextStyle(color: AppTheme.textMuted, fontSize: 10)),
  ]));
}
