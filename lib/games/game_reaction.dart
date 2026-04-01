// lib/games/game_reaction.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../screens/game_screen.dart';
import '../widgets/app_theme.dart';

class GameReaction extends StatefulWidget {
  final Function(int) onScore; final Function(int) onLevel; final VoidCallback onEnd; final GameMode mode;
  const GameReaction({super.key, required this.onScore, required this.onLevel, required this.onEnd, required this.mode});
  @override State<GameReaction> createState() => _GameReactionState();
}
class _GameReactionState extends State<GameReaction> {
  String _phase = 'wait'; // wait, go, tooEarly, result
  DateTime? _start; int _round = 0; List<int> _times = []; Timer? _t;
  @override void initState() { super.initState(); _next(); }
  @override void dispose() { _t?.cancel(); super.dispose(); }
  void _next() {
    if (_round >= 5) { widget.onEnd(); return; }
    setState(() { _phase = 'wait'; });
    final delay = 1500 + Random().nextInt(2500);
    _t = Timer(Duration(milliseconds: delay), () {
      if (!mounted) return;
      setState(() { _phase = 'go'; _start = DateTime.now(); });
      _t = Timer(const Duration(seconds: 2), () {
        if (!mounted || _phase != 'go') return;
        _round++;
        setState(() => _phase = 'wait');
        Future.delayed(const Duration(milliseconds: 800), _next);
      });
    });
  }
  void _tap() {
    if (_phase == 'wait') { _t?.cancel(); setState(() => _phase = 'tooEarly'); _round++; Future.delayed(const Duration(milliseconds: 800), _next); return; }
    if (_phase == 'go') {
      _t?.cancel();
      final ms = DateTime.now().difference(_start!).inMilliseconds;
      _times.add(ms);
      final pts = (600 - ms * 0.4).clamp(50, 600).round();
      widget.onScore(pts); widget.onLevel(_round + 1);
      _round++;
      setState(() => _phase = 'result');
      Future.delayed(const Duration(milliseconds: 1000), _next);
    }
  }
  @override
  Widget build(BuildContext context) {
    Color color = _phase == 'go' ? AppTheme.accent3 : (_phase == 'tooEarly' ? AppTheme.accent4 : AppTheme.surface2);
    String txt = _phase == 'go' ? '👆' : (_phase == 'tooEarly' ? '❌' : (_phase == 'result' && _times.isNotEmpty ? '${_times.last}ms' : '⏳'));
    return GestureDetector(onTap: _tap, child: Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(_phase == 'go' ? '¡Toca AHORA!' : (_phase == 'wait' ? 'Espera el cambio de color...' : ''), style: const TextStyle(color: AppTheme.textMuted, fontSize: 14)),
      const SizedBox(height: 32),
      AnimatedContainer(duration: const Duration(milliseconds: 200), width: 160, height: 160,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color.withOpacity(0.2), border: Border.all(color: color, width: 3),
          boxShadow: _phase == 'go' ? [BoxShadow(color: color.withOpacity(0.4), blurRadius: 40)] : null),
        child: Center(child: Text(txt, style: const TextStyle(fontSize: 32)))),
      const SizedBox(height: 24),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (i) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 4), width: 12, height: 12,
        decoration: BoxDecoration(shape: BoxShape.circle, color: i < _round ? AppTheme.accent3 : AppTheme.surface2, border: Border.all(color: i < _round ? AppTheme.accent3 : AppTheme.border)),
      ))),
    ])));
  }
}
