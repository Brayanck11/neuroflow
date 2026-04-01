// lib/games/game_visual_memory.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../screens/game_screen.dart';
import '../widgets/app_theme.dart';

class GameVisualMemory extends StatefulWidget {
  final Function(int) onScore; final Function(int) onLevel; final VoidCallback onEnd; final GameMode mode;
  const GameVisualMemory({super.key, required this.onScore, required this.onLevel, required this.onEnd, required this.mode});
  @override State<GameVisualMemory> createState() => _GameVisualMemoryState();
}
class _GameVisualMemoryState extends State<GameVisualMemory> {
  List<int> _pattern = []; List<int> _userPicks = []; bool _showing = true; int _level = 1; Timer? _t;
  @override void initState() { super.initState(); _next(); }
  @override void dispose() { _t?.cancel(); super.dispose(); }
  void _next() {
    final count = 2 + (_level * 1.2).floor();
    final cells = List.generate(16, (i) => i)..shuffle();
    _pattern = cells.take(count.clamp(1, 16)).toList(); _userPicks = [];
    setState(() => _showing = true);
    _t = Timer(Duration(milliseconds: 800 + _level * 200), () { if (mounted) setState(() => _showing = false); });
  }
  void _tap(int idx) {
    if (_showing) return;
    if (_userPicks.contains(idx)) return;
    _userPicks.add(idx);
    if (!_pattern.contains(idx)) { widget.onEnd(); return; }
    if (_userPicks.length == _pattern.length) {
      widget.onScore(120 + _level * 15); _level++; widget.onLevel(_level);
      Future.delayed(const Duration(milliseconds: 500), _next);
    }
    setState(() {});
  }
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.all(20), child: Column(children: [
    Text(_showing ? 'Memoriza el patrón' : 'Toca las celdas iluminadas', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
    const SizedBox(height: 24),
    GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 8, crossAxisSpacing: 8),
      itemCount: 16,
      itemBuilder: (_, i) {
        final lit = _showing && _pattern.contains(i);
        final picked = !_showing && _userPicks.contains(i);
        return GestureDetector(onTap: () => _tap(i), child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: lit ? AppTheme.accent5.withOpacity(0.3) : (picked ? AppTheme.accent.withOpacity(0.3) : AppTheme.surface2),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: lit ? AppTheme.accent5 : (picked ? AppTheme.accent : AppTheme.border)),
          ),
        ));
      }),
  ]));
}
