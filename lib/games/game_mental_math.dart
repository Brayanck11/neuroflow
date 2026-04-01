// lib/games/game_mental_math.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../screens/game_screen.dart';
import '../widgets/app_theme.dart';

class GameMentalMath extends StatefulWidget {
  final Function(int) onScore; final Function(int) onLevel; final VoidCallback onEnd; final GameMode mode;
  const GameMentalMath({super.key, required this.onScore, required this.onLevel, required this.onEnd, required this.mode});
  @override State<GameMentalMath> createState() => _GameMentalMathState();
}
class _GameMentalMathState extends State<GameMentalMath> {
  int _a = 0; int _b = 0; String _op = '+'; int _ans = 0; List<int> _opts = []; int _level = 1; double _tPct = 1.0; Timer? _t;
  @override void initState() { super.initState(); _next(); }
  @override void dispose() { _t?.cancel(); super.dispose(); }
  int _rand(int min, int max) => min + Random().nextInt(max - min + 1);
  void _next() {
    _t?.cancel();
    final ops = ['+', '-', '×'];
    _op = ops[min(_level ~/ 3, 2)];
    if (_op == '+') { _a = _rand(1, 20 + _level * 5); _b = _rand(1, 20 + _level * 5); _ans = _a + _b; }
    else if (_op == '-') { _a = _rand(10, 50); _b = _rand(1, _a); _ans = _a - _b; }
    else { _a = _rand(2, 12); _b = _rand(2, 12); _ans = _a * _b; }
    final opts = {_ans};
    while (opts.length < 4) opts.add(_ans + _rand(-max(5, (_ans * 0.3).round()), max(5, (_ans * 0.3).round())));
    _opts = opts.toList()..shuffle();
    final totalTime = (8 - min(_level, 5)).toDouble();
    double left = totalTime;
    _tPct = 1.0;
    if (widget.mode == GameMode.countdown) {
      _t = Timer.periodic(const Duration(milliseconds: 100), (t) {
        if (!mounted) { t.cancel(); return; }
        left -= 0.1; setState(() => _tPct = (left / totalTime).clamp(0, 1));
        if (left <= 0) { t.cancel(); widget.onEnd(); }
      });
    }
    setState(() {});
  }
  void _pick(int v) {
    _t?.cancel();
    if (v == _ans) {
      final bonus = (_tPct * 150).round();
      widget.onScore(100 + bonus); _level++; widget.onLevel(_level);
      Future.delayed(const Duration(milliseconds: 400), _next);
    } else widget.onEnd();
  }
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.all(24), child: Column(children: [
    TimerBar(progress: _tPct),
    const SizedBox(height: 32),
    Text('$_a $_op $_b = ?', style: const TextStyle(color: AppTheme.textPrimary, fontSize: 44, fontWeight: FontWeight.w800, letterSpacing: -1)),
    const SizedBox(height: 40),
    GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 2),
      itemCount: 4,
      itemBuilder: (_, i) => GestureDetector(onTap: () => _pick(_opts[i]), child: Container(
        decoration: BoxDecoration(color: AppTheme.surface2, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.border)),
        child: Center(child: Text('${_opts[i]}', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 22))),
      ))),
  ]));
}
