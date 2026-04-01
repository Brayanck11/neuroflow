// lib/screens/stats_screen.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/models.dart';
import '../services/storage_service.dart';
import '../widgets/app_theme.dart';

class StatsScreen extends StatelessWidget {
  final UserProfile profile;
  const StatsScreen({super.key, required this.profile});

  int get _neuroIndex {
    if (profile.skillScores.isEmpty) return 0;
    final vals = profile.skillScores.values;
    return (vals.reduce((a, b) => a + b) / vals.length).round();
  }

  String _indexLabel(int idx) {
    if (idx < 20) return 'Principiante 🌱';
    if (idx < 40) return 'Aprendiz 📚';
    if (idx < 60) return 'Intermedio ⚡';
    if (idx < 80) return 'Avanzado 🔥';
    return 'Élite ⭐';
  }

  @override
  Widget build(BuildContext context) {
    final sessions = StorageService.getRecentSessions(limit: 10);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _buildNeuroIndex(),
        const SizedBox(height: 16),
        _buildGlobalStats(),
        const SizedBox(height: 16),
        _buildSkillChart(),
        const SizedBox(height: 16),
        _buildHistory(sessions),
        const SizedBox(height: 16),
        _buildBadges(),
        const SizedBox(height: 20),
      ]),
    );
  }

  Widget _buildNeuroIndex() => GlassCard(child: Column(children: [
    const Text('ÍNDICE NEUROFLOW', style: TextStyle(color: AppTheme.textMuted, fontSize: 11, letterSpacing: 1.2)),
    const SizedBox(height: 8),
    ShaderMask(
      shaderCallback: (b) => const LinearGradient(colors: [AppTheme.accent, AppTheme.accent2]).createShader(b),
      child: Text('$_neuroIndex', style: const TextStyle(color: Colors.white, fontSize: 64, fontWeight: FontWeight.w800)),
    ),
    Text(_indexLabel(_neuroIndex), style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
    if (profile.gamesPlayed == 0) ...[
      const SizedBox(height: 8),
      const Text('¡Juega tu primera partida para ver tu índice!',
          style: TextStyle(color: AppTheme.textMuted, fontSize: 12), textAlign: TextAlign.center),
    ],
  ]));

  Widget _buildGlobalStats() => GridView.count(
    shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
    crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.8,
    children: [
      _statCard('${profile.totalScore}', 'Puntos totales', AppTheme.accent),
      _statCard('${profile.gamesPlayed}', 'Partidas', AppTheme.accent2),
      _statCard('${profile.streak} 🔥', 'Racha actual', AppTheme.accent3),
      _statCard('${profile.bestScores.values.fold(0, (a, b) => a > b ? a : b)}', 'Mejor score', AppTheme.accent5),
    ]);

  Widget _statCard(String val, String lbl, Color color) => GlassCard(
    padding: const EdgeInsets.all(14),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(val, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w800)),
      const SizedBox(height: 4),
      Text(lbl, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
    ]),
  );

  Widget _buildSkillChart() {
    final cats = CognitiveCategory.values;
    // Si no hay datos mostramos estado vacío
    if (profile.skillScores.isEmpty) {
      return GlassCard(child: Column(children: [
        const Text('HABILIDADES', style: TextStyle(color: AppTheme.textMuted, fontSize: 11, letterSpacing: 1.2)),
        const SizedBox(height: 20),
        const Text('🎮', style: TextStyle(fontSize: 40)),
        const SizedBox(height: 8),
        const Text('Juega partidas para ver tu progreso', style: TextStyle(color: AppTheme.textMuted), textAlign: TextAlign.center),
        const SizedBox(height: 8),
      ]));
    }

    final bars = cats.map((c) {
      final val = (profile.skillScores[c.name] ?? 0.0).clamp(0.0, 100.0);
      return BarChartGroupData(x: cats.indexOf(c), barRods: [
        BarChartRodData(
          toY: val,
          color: AppTheme.categoryColor(c.name),
          width: 16,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        ),
      ]);
    }).toList();

    return GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('HABILIDADES', style: TextStyle(color: AppTheme.textMuted, fontSize: 11, letterSpacing: 1.2)),
      const SizedBox(height: 16),
      SizedBox(height: 160, child: BarChart(BarChartData(
        maxY: 100,
        minY: 0,
        barGroups: bars,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 25,
          getDrawingHorizontalLine: (_) => const FlLine(color: AppTheme.border, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28,
            getTitlesWidget: (v, _) {
              final idx = v.toInt();
              if (idx < 0 || idx >= cats.length) return const SizedBox();
              return Padding(padding: const EdgeInsets.only(top: 4),
                child: Text(cats[idx].emoji, style: const TextStyle(fontSize: 14)));
            })),
          leftTitles:  AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:   AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
      ))),
    ]));
  }

  Widget _buildHistory(List<GameSession> sessions) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('HISTORIAL RECIENTE', style: TextStyle(color: AppTheme.textMuted, fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      if (sessions.isEmpty)
        GlassCard(child: const Center(child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Text('Aún no hay partidas jugadas', style: TextStyle(color: AppTheme.textMuted)),
        )))
      else
        ...sessions.map((s) {
          final game = allGames.firstWhere((g) => g.id == s.gameId, orElse: () => allGames.first);
          final date = '${s.playedAt.day}/${s.playedAt.month} ${s.playedAt.hour.toString().padLeft(2,'0')}:${s.playedAt.minute.toString().padLeft(2,'0')}';
          return Container(margin: const EdgeInsets.only(bottom: 8), child: GlassCard(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Text(game.emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(game.title, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
                Text(date, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
              ])),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('${s.score}', style: const TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w800, fontSize: 16)),
                Text('Nv. ${s.level}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 10)),
              ]),
            ]),
          ));
        }),
    ]);
  }

  Widget _buildBadges() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('LOGROS', style: TextStyle(color: AppTheme.textMuted, fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      GridView.builder(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 0.85),
        itemCount: allBadges.length,
        itemBuilder: (_, i) {
          final badge = allBadges[i];
          final unlocked = profile.unlockedBadges.contains(badge.id);
          return GlassCard(padding: const EdgeInsets.all(10), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(badge.emoji, style: TextStyle(fontSize: 26, color: unlocked ? null : const Color(0x30FFFFFF))),
            const SizedBox(height: 5),
            Text(badge.title,
                style: TextStyle(color: unlocked ? AppTheme.textPrimary : AppTheme.textMuted, fontSize: 10, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (!unlocked) ...[
              const SizedBox(height: 3),
              const Icon(Icons.lock_outline, color: AppTheme.textMuted, size: 11),
            ],
          ]));
        }),
    ]);
  }
}
