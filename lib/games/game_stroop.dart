// lib/games/game_stroop.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../screens/game_screen.dart';
import '../widgets/app_theme.dart';

class GameStroop extends StatefulWidget {
  final Function(int) onScore; final Function(int) onLevel; final VoidCallback onEnd; final GameMode mode;
  const GameStroop({super.key, required this.onScore, required this.onLevel, required this.onEnd, required this.mode});
  @override State<GameStroop> createState() => _GameStroopState();
}
class _GameStroopState extends State<GameStroop> {
  static const _colorNames = ['ROJO', 'AZUL', 'VERDE', 'AMARILLO', 'MORADO'];
  static const _colors = [Color(0xFFFF6B6B), Color(0xFF4F8CFF), Color(0xFF00E5C3), Color(0xFFFFD166), Color(0xFFA259FF)];

  String _word = ''; Color _inkColor = Colors.white; int _correctIdx = 0;
  int _level = 1; double _tPct = 1.0; Timer? _t; int _streak = 0;

  @override void initState() { super.initState(); _next(); }
  @override void dispose() { _t?.cancel(); super.dispose(); }

  void _next() {
    _t?.cancel();
    final r = Random();
    final wordIdx = r.nextInt(_colorNames.length);
    _correctIdx = r.nextInt(_colorNames.length);
    // Make word and ink color different (that's the Stroop effect)
    int inkIdx = _correctIdx;
    while (inkIdx == wordIdx) inkIdx = r.nextInt(_colorNames.length);
    _word = _colorNames[wordIdx];
    _inkColor = _colors[inkIdx];

    double left = (5.0 - min(_level * 0.2, 3.0));
    _tPct = 1.0;
    if (widget.mode == GameMode.countdown) {
      _t = Timer.periodic(const Duration(milliseconds: 100), (t) {
        if (!mounted) { t.cancel(); return; }
        left -= 0.1;
        setState(() => _tPct = (left / 5).clamp(0, 1));
        if (left <= 0) { t.cancel(); widget.onEnd(); }
      });
    }
    setState(() {});
  }

  void _pick(int idx) {
    _t?.cancel();
    if (idx == _correctIdx) {
      _streak++;
      widget.onScore(100 + _streak * 10 + (_tPct * 100).round());
      _level++; widget.onLevel(_level);
      Future.delayed(const Duration(milliseconds: 300), _next);
    } else {
      _streak = 0;
      widget.onEnd();
    }
  }

  @override
  Widget build(BuildContext ctx) => Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    TimerBar(progress: _tPct), const SizedBox(height: 16),
    const Text('¿De qué color está escrita la palabra?', style: TextStyle(color: AppTheme.textMuted, fontSize: 13), textAlign: TextAlign.center),
    const SizedBox(height: 40),
    Text(_word, style: TextStyle(color: _inkColor, fontSize: 52, fontWeight: FontWeight.w800, letterSpacing: 2)),
    const SizedBox(height: 8),
    Text('Racha: $_streak 🔥', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
    const SizedBox(height: 40),
    GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 2.2),
      itemCount: _colorNames.length,
      itemBuilder: (_, i) => GestureDetector(onTap: () => _pick(i), child: Container(
        decoration: BoxDecoration(color: _colors[i].withOpacity(0.15), borderRadius: BorderRadius.circular(12), border: Border.all(color: _colors[i].withOpacity(0.5))),
        child: Center(child: Text(_colorNames[i], style: TextStyle(color: _colors[i], fontWeight: FontWeight.w700, fontSize: 12))),
      ))),
  ]));
}
