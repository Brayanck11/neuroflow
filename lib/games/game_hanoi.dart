// lib/games/game_hanoi.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../screens/game_screen.dart';
import '../widgets/app_theme.dart';

class GameHanoi extends StatefulWidget {
  final Function(int) onScore; final Function(int) onLevel; final VoidCallback onEnd; final GameMode mode;
  const GameHanoi({super.key, required this.onScore, required this.onLevel, required this.onEnd, required this.mode});
  @override State<GameHanoi> createState() => _GameHanoiState();
}
class _GameHanoiState extends State<GameHanoi> {
  List<List<int>> _pegs = [[], [], []];
  int _selected = -1; int _moves = 0; int _level = 1; double _tPct = 1.0; Timer? _t;

  static const _colors = [AppTheme.accent, AppTheme.accent2, AppTheme.accent3, AppTheme.accent4];

  @override void initState() { super.initState(); _setup(); }
  @override void dispose() { _t?.cancel(); super.dispose(); }

  void _setup() {
    final discs = 2 + _level;
    _pegs = [List.generate(discs, (i) => discs - i), [], []];
    _selected = -1; _moves = 0;
    double left = (60.0 + _level * 10).toDouble();
    _tPct = 1.0;
    if (widget.mode == GameMode.countdown) {
      _t?.cancel();
      _t = Timer.periodic(const Duration(milliseconds: 100), (t) {
        if (!mounted) { t.cancel(); return; }
        left -= 0.1;
        setState(() => _tPct = (left / (60.0 + _level * 10)).clamp(0, 1));
        if (left <= 0) { t.cancel(); widget.onEnd(); }
      });
    }
    setState(() {});
  }

  void _tapPeg(int peg) {
    if (_selected == -1) {
      if (_pegs[peg].isEmpty) return;
      setState(() => _selected = peg);
    } else {
      if (_selected == peg) { setState(() => _selected = -1); return; }
      final from = _pegs[_selected];
      final to = _pegs[peg];
      if (to.isEmpty || to.last > from.last) {
        setState(() {
          to.add(from.removeLast());
          _moves++;
          _selected = -1;
        });
        _checkWin();
      } else {
        setState(() => _selected = -1);
      }
    }
  }

  void _checkWin() {
    if (_pegs[2].length == 2 + _level) {
      _t?.cancel();
      final minMoves = (1 << (2 + _level)) - 1; // 2^n - 1
      final bonus = (_moves <= minMoves * 2) ? 200 : 50;
      widget.onScore(150 + bonus + _level * 30);
      _level++; widget.onLevel(_level);
      Future.delayed(const Duration(milliseconds: 800), _setup);
    }
  }

  @override
  Widget build(BuildContext ctx) => Padding(padding: const EdgeInsets.all(20), child: Column(children: [
    TimerBar(progress: _tPct), const SizedBox(height: 12),
    Text('Mueve todos los discos al tercer palo — $_moves movimientos', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12), textAlign: TextAlign.center),
    const SizedBox(height: 8),
    Text(_selected >= 0 ? 'Palo ${_selected+1} seleccionado → toca destino' : 'Toca un palo para seleccionar',
      style: TextStyle(color: _selected >= 0 ? AppTheme.accent : AppTheme.textMuted, fontSize: 11)),
    const SizedBox(height: 24),
    Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(3, (p) => GestureDetector(onTap: () => _tapPeg(p),
        child: AnimatedContainer(duration: const Duration(milliseconds: 200),
          width: 90,
          decoration: BoxDecoration(
            color: _selected == p ? AppTheme.accent.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _selected == p ? AppTheme.accent : Colors.transparent),
          ),
          padding: const EdgeInsets.all(8),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ..._pegs[p].reversed.map((disc) => Container(
              margin: const EdgeInsets.symmetric(vertical: 3),
              width: disc * 14.0 + 20, height: 20,
              decoration: BoxDecoration(
                color: _colors[disc - 1 < _colors.length ? disc - 1 : _colors.length - 1].withOpacity(0.8),
                borderRadius: BorderRadius.circular(10),
              ),
            )),
            Container(height: 4, width: 80, color: AppTheme.textMuted.withOpacity(0.3)),
            const SizedBox(height: 4),
            Text('${p+1}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
          ]),
        )))),
  ]));
}
