// lib/games/game_true_false.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../screens/game_screen.dart';
import '../widgets/app_theme.dart';

class GameTrueFalse extends StatefulWidget {
  final Function(int) onScore; final Function(int) onLevel; final VoidCallback onEnd; final GameMode mode;
  const GameTrueFalse({super.key, required this.onScore, required this.onLevel, required this.onEnd, required this.mode});
  @override State<GameTrueFalse> createState() => _GameTrueFalseState();
}
class _GameTrueFalseState extends State<GameTrueFalse> {
  int _a=0,_b=0,_displayed=0; String _op='+'; bool _isTrue=true; int _level=1; double _tPct=1.0; Timer? _t; int _streak=0;
  @override void initState() { super.initState(); _next(); }
  @override void dispose() { _t?.cancel(); super.dispose(); }
  void _next() {
    _t?.cancel();
    final r = Random();
    final ops=['+','-','×'];
    _op = ops[min(_level~/4, 2)];
    _a = r.nextInt(20)+1; _b = r.nextInt(20)+1;
    int correct;
    if (_op=='+') correct=_a+_b; else if (_op=='-') correct=(_a-_b).abs(); else correct=_a*_b;
    _isTrue = r.nextBool();
    _displayed = _isTrue ? correct : correct + r.nextInt(5)+1;
    double left = (5.0 - min(_level*0.2, 3.0));
    _tPct = 1.0;
    if (widget.mode==GameMode.countdown) {
      _t = Timer.periodic(const Duration(milliseconds: 100), (t) {
        if (!mounted){t.cancel();return;} left-=0.1; setState(()=>_tPct=(left/5).clamp(0,1)); if(left<=0){t.cancel();widget.onEnd();}
      });
    }
    setState((){}); 
  }
  void _answer(bool ans) {
    _t?.cancel();
    if (ans==_isTrue) { _streak++; widget.onScore(80+_streak*10+(_tPct*100).round()); _level++; widget.onLevel(_level); Future.delayed(const Duration(milliseconds:300),_next); }
    else { _streak=0; widget.onEnd(); }
  }
  @override
  Widget build(BuildContext ctx) => Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    TimerBar(progress: _tPct), const SizedBox(height: 40),
    Text('$_a $_op $_b = $_displayed', style: const TextStyle(color: AppTheme.textPrimary, fontSize: 38, fontWeight: FontWeight.w800)),
    const SizedBox(height: 12),
    Text('Racha: $_streak 🔥', style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
    const SizedBox(height: 40),
    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      _btn('✓ Verdadero', AppTheme.accent3, () => _answer(true)),
      const SizedBox(width: 16),
      _btn('✗ Falso', AppTheme.accent4, () => _answer(false)),
    ]),
  ]));
  Widget _btn(String l, Color c, VoidCallback f) => GestureDetector(onTap: f, child: Container(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    decoration: BoxDecoration(color: c.withOpacity(0.15), borderRadius: BorderRadius.circular(16), border: Border.all(color: c)),
    child: Text(l, style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 15)),
  ));
}
