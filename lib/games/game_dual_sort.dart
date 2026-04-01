// lib/games/game_dual_sort.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../screens/game_screen.dart';
import '../widgets/app_theme.dart';

class GameDualSort extends StatefulWidget {
  final Function(int) onScore;
  final Function(int) onLevel;
  final VoidCallback onEnd;
  final GameMode mode;
  const GameDualSort({super.key, required this.onScore, required this.onLevel, required this.onEnd, required this.mode});
  @override State<GameDualSort> createState() => _GameDualSortState();
}

class _GameDualSortState extends State<GameDualSort> {
  static const _colorValues = [Color(0xFF4F8CFF), Color(0xFFFF6B6B)];
  static const _colorNames = ['AZUL', 'ROJO'];
  static const _shapes = ['●', '■'];
  static const _shapeNames = ['CÍRCULO', 'CUADRADO'];

  int _colorIdx = 0;
  int _shapeIdx = 0;
  String _rule = 'COLOR';
  int _level = 1;
  double _tPct = 1.0;
  Timer? _t;
  int _streak = 0;
  int _ruleChanges = 0;

  @override
  void initState() { super.initState(); _next(changeRule: true); }

  @override
  void dispose() { _t?.cancel(); super.dispose(); }

  void _next({bool changeRule = false}) {
    _t?.cancel();
    if (changeRule || (_streak > 0 && _streak % (3 + Random().nextInt(3)) == 0)) {
      _rule = _rule == 'COLOR' ? 'FORMA' : 'COLOR';
      _ruleChanges++;
    }
    setState(() {
      _colorIdx = Random().nextInt(2);
      _shapeIdx = Random().nextInt(2);
      _tPct = 1.0;
    });
    if (widget.mode == GameMode.countdown) {
      double left = (6.0 - min(_level * 0.2, 4.0));
      final total = left;
      _t = Timer.periodic(const Duration(milliseconds: 100), (t) {
        if (!mounted) { t.cancel(); return; }
        left -= 0.1;
        setState(() => _tPct = (left / total).clamp(0.0, 1.0));
        if (left <= 0) { t.cancel(); widget.onEnd(); }
      });
    }
  }

  void _answer(bool isLeft) {
    _t?.cancel();
    bool correct;
    if (_rule == 'COLOR') {
      correct = isLeft ? (_colorIdx == 0) : (_colorIdx == 1);
    } else {
      correct = isLeft ? (_shapeIdx == 0) : (_shapeIdx == 1);
    }
    if (correct) {
      _streak++;
      widget.onScore(90 + _streak * 15 + (_tPct * 80).round());
      _level++; widget.onLevel(_level);
      Future.delayed(const Duration(milliseconds: 300), () { if (mounted) _next(); });
    } else {
      _streak = 0;
      widget.onEnd();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = _colorValues[_colorIdx];
    final cardShape = _shapes[_shapeIdx];
    final ruleColor = _rule == 'COLOR' ? AppTheme.accent : AppTheme.accent2;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        TimerBar(progress: _tPct),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: ruleColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ruleColor, width: 2),
          ),
          child: Column(children: [
            Text(
              _rule == 'COLOR' ? '🎨 Clasifica por COLOR' : '🔷 Clasifica por FORMA',
              style: TextStyle(color: ruleColor, fontWeight: FontWeight.w800, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              _rule == 'COLOR' ? '¿De qué color es la figura?' : '¿Qué forma tiene la figura?',
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Text('Racha: $_streak 🔥  |  Cambios de regla: $_ruleChanges',
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
        const SizedBox(height: 32),
        Container(
          width: 160, height: 160,
          decoration: BoxDecoration(
            color: const Color(0xFF131926),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white12, width: 2),
            boxShadow: [BoxShadow(color: cardColor.withOpacity(0.25), blurRadius: 30)],
          ),
          child: Center(child: Text(cardShape,
              style: TextStyle(color: cardColor, fontSize: 80, fontWeight: FontWeight.w700))),
        ),
        const SizedBox(height: 40),
        Row(children: [
          Expanded(child: _answerBtn(
            _rule == 'COLOR' ? '🔵\nAZUL' : '●\nCÍRCULO',
            _colorValues[0], () => _answer(true))),
          const SizedBox(width: 16),
          Expanded(child: _answerBtn(
            _rule == 'COLOR' ? '🔴\nROJO' : '■\nCUADRADO',
            _colorValues[1], () => _answer(false))),
        ]),
      ]),
    );
  }

  Widget _answerBtn(String label, Color color, VoidCallback onTap) =>
    GestureDetector(onTap: onTap, child: Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color, width: 2),
      ),
      child: Text(label, textAlign: TextAlign.center,
          style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 16, height: 1.4)),
    ));
}
