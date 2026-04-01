// lib/screens/game_select_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/models.dart';
import '../services/storage_service.dart';
import '../widgets/app_theme.dart';
import 'game_screen.dart';

class GameSelectScreen extends StatefulWidget {
  final VoidCallback onBack;
  final Function(String gameId) onGameEnd; // ahora recibe el gameId

  const GameSelectScreen({super.key, required this.onBack, required this.onGameEnd});

  @override
  State<GameSelectScreen> createState() => _GameSelectScreenState();
}

class _GameSelectScreenState extends State<GameSelectScreen> {
  CognitiveCategory? _selectedCat;
  late UserProfile _profile;

  @override
  void initState() { super.initState(); _profile = StorageService.getProfile(); }

  List<GameDefinition> get _filteredGames {
    if (_selectedCat == null) return allGames;
    return allGames.where((g) => g.category == _selectedCat).toList();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('ELIGE UN JUEGO',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        _buildCategoryFilter(),
        const SizedBox(height: 20),
        ..._filteredGames.asMap().entries.map((e) =>
            _buildGameCard(e.value)
                .animate()
                .fadeIn(delay: (e.key * 50).ms, duration: 300.ms)
                .slideX(begin: 0.1)),
      ]),
    );
  }

  Widget _buildCategoryFilter() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(children: [
      _filterChip(null, 'Todos'),
      ...CognitiveCategory.values.map((c) => _filterChip(c, '${c.emoji} ${c.label}')),
    ]),
  );

  Widget _filterChip(CognitiveCategory? cat, String label) {
    final selected = _selectedCat == cat;
    return GestureDetector(
      onTap: () => setState(() => _selectedCat = cat),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.accent.withOpacity(0.15) : AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppTheme.accent : AppTheme.border),
        ),
        child: Text(label, style: TextStyle(
            color: selected ? AppTheme.accent : AppTheme.textMuted,
            fontSize: 12, fontWeight: selected ? FontWeight.w600 : FontWeight.normal)),
      ),
    );
  }

  Widget _buildGameCard(GameDefinition game) {
    final best     = _profile.bestScores[game.id] ?? 0;
    final level    = _profile.skillLevels[game.id] ?? 1;
    final catColor = AppTheme.categoryColor(game.category.name);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _startGame(game),
          child: GlassCard(
            child: Row(children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  color: catColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: catColor.withOpacity(0.3)),
                ),
                child: Center(child: Text(game.emoji, style: const TextStyle(fontSize: 24))),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(game.title,
                    style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 3),
                Text(game.description,
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                const SizedBox(height: 8),
                Row(children: [
                  _tag(game.category.label, catColor),
                  const SizedBox(width: 8),
                  _tag('Nv. $level', AppTheme.accent2),
                ]),
              ])),
              const SizedBox(width: 10),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                const Icon(Icons.play_circle_filled_rounded, color: AppTheme.accent, size: 32),
                const SizedBox(height: 4),
                Text('Mejor: $best',
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 10)),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _tag(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
  );

  void _startGame(GameDefinition game) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => GameScreen(
        game: game,
        onComplete: (score, level) {
          widget.onGameEnd(game.id); // pasa el gameId para marcar reto
        },
      ),
    ));
  }
}
