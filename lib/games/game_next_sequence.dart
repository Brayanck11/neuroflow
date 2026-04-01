// lib/games/game_next_sequence.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../screens/game_screen.dart';
import '../widgets/app_theme.dart';

class GameNextSequence extends StatefulWidget {
  final Function(int) onScore; final Function(int) onLevel; final VoidCallback onEnd; final GameMode mode;
  const GameNextSequence({super.key, required this.onScore, required this.onLevel, required this.onEnd, required this.mode});
  @override State<GameNextSequence> createState() => _GameNextSequenceState();
}
class _GameNextSequenceState extends State<GameNextSequence> {
  List<int> _visible = []; int _answer = 0; List<int> _opts = [];
  int _level = 1; double _tPct = 1.0; Timer? _t;

  @override void initState() { super.initState(); _next(); }
  @override void dispose() { _t?.cancel(); super.dispose(); }

  void _next() {
    _t?.cancel();
    final r = Random();
    // Generate sequence pattern based on level
    final type = r.nextInt(min(_level, 4));
    final start = r.nextInt(10) + 1;
    List<int> seq;
    switch (type) {
      case 0: // Arithmetic
        final diff = r.nextInt(5) + 1;
        seq = List.generate(5, (i) => start + i * diff);
        break;
      case 1: // Geometric
        final ratio = r.nextInt(2) + 2;
        seq = List.generate(5, (i) => start * pow(ratio, i).toInt());
        break;
      case 2: // Fibonacci-like
        seq = [start, start + 1];
        while (seq.length < 5) seq.add(seq[seq.length - 1] + seq[seq.length - 2]);
        break;
      default: // Square numbers offset
        seq = List.generate(5, (i) => (i + start) * (i + start));
    }
    _visible = seq.take(4).toList();
    _answer = seq[4];
    final opts = {_answer};
    while (opts.length < 4) {
      opts.add(_answer + r.nextInt(10) - 5);
    }
    _opts = opts.toList()..shuffle();

    double left = (10.0 - min(_level * 0.4, 6.0));
    _tPct = 1.0;
    if (widget.mode == GameMode.countdown) {
      _t = Timer.periodic(const Duration(milliseconds: 100), (t) {
        if (!mounted) { t.cancel(); return; }
        left -= 0.1;
        setState(() => _tPct = (left / 10).clamp(0, 1));
        if (left <= 0) { t.cancel(); widget.onEnd(); }
      });
    }
    setState(() {});
  }

  void _pick(int v) {
    _t?.cancel();
    if (v == _answer) {
      widget.onScore(120 + _level * 20 + (_tPct * 100).round());
      _level++; widget.onLevel(_level);
      Future.delayed(const Duration(milliseconds: 400), _next);
    } else widget.onEnd();
  }

  @override
  Widget build(BuildContext ctx) => Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    TimerBar(progress: _tPct), const SizedBox(height: 24),
    const Text('¿Qué número sigue?', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
    const SizedBox(height: 32),
    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      ..._visible.map((n) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: AppTheme.surface2, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
        child: Text('$n', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w800, fontSize: 22)),
      )),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: AppTheme.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.accent)),
        child: const Text('?', style: TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w800, fontSize: 22)),
      ),
    ]),
    const SizedBox(height: 40),
    GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 2.5),
      itemCount: 4,
      itemBuilder: (_, i) => GestureDetector(onTap: () => _pick(_opts[i]), child: Container(
        decoration: BoxDecoration(color: AppTheme.surface2, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.border)),
        child: Center(child: Text('${_opts[i]}', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 20))),
      ))),
  ]));
}
