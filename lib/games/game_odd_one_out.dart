// lib/games/game_odd_one_out.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../screens/game_screen.dart';
import '../widgets/app_theme.dart';

class GameOddOneOut extends StatefulWidget {
  final Function(int) onScore; final Function(int) onLevel; final VoidCallback onEnd; final GameMode mode;
  const GameOddOneOut({super.key, required this.onScore, required this.onLevel, required this.onEnd, required this.mode});
  @override State<GameOddOneOut> createState() => _GameOddOneOutState();
}
class _GameOddOneOutState extends State<GameOddOneOut> {
  static const _sets = [
    {'items': ['★','★','★','★','★','☆','★','★','★'], 'odd': 5},
    {'items': ['●','●','●','○','●','●','●','●','●'], 'odd': 3},
    {'items': ['▲','▲','▲','▲','▲','▲','△','▲','▲'], 'odd': 6},
    {'items': ['■','■','□','■','■','■','■','■','■'], 'odd': 2},
    {'items': ['A','A','A','A','A','A','A','4','A'], 'odd': 7},
    {'items': ['#','#','#','#','%','#','#','#','#'], 'odd': 4},
    {'items': ['♥','♥','♥','♥','♥','♥','♦','♥','♥'], 'odd': 6},
    {'items': ['0','0','0','0','0','O','0','0','0'], 'odd': 5},
    {'items': ['Z','Z','Z','Z','2','Z','Z','Z','Z'], 'odd': 4},
    {'items': ['M','M','M','M','M','M','M','M','N'], 'odd': 8},
  ];

  List<String> _items = []; int _oddIdx = 0; int _level = 1; double _tPct = 1.0; Timer? _t; int _streak = 0;

  @override void initState() { super.initState(); _next(); }
  @override void dispose() { _t?.cancel(); super.dispose(); }

  void _next() {
    _t?.cancel();
    final entry = _sets[Random().nextInt(_sets.length)];
    _items = List<String>.from(entry['items'] as List);
    _oddIdx = entry['odd'] as int;

    // Increase difficulty: shuffle positions at higher levels
    if (_level > 5) {
      final shuffled = List.generate(_items.length, (i) => i)..shuffle();
      final newItems = List<String>.filled(_items.length, '');
      int newOdd = 0;
      for (int i = 0; i < shuffled.length; i++) {
        newItems[i] = _items[shuffled[i]];
        if (shuffled[i] == _oddIdx) newOdd = i;
      }
      _items = newItems; _oddIdx = newOdd;
    }

    double left = (8.0 - min(_level * 0.3, 5.0));
    _tPct = 1.0;
    if (widget.mode == GameMode.countdown) {
      _t = Timer.periodic(const Duration(milliseconds: 100), (t) {
        if (!mounted) { t.cancel(); return; }
        left -= 0.1;
        setState(() => _tPct = (left / 8).clamp(0, 1));
        if (left <= 0) { t.cancel(); widget.onEnd(); }
      });
    }
    setState(() {});
  }

  void _pick(int idx) {
    _t?.cancel();
    if (idx == _oddIdx) {
      _streak++;
      widget.onScore(100 + _streak * 20 + (_tPct * 100).round());
      _level++; widget.onLevel(_level);
      Future.delayed(const Duration(milliseconds: 400), _next);
    } else {
      _streak = 0;
      widget.onEnd();
    }
  }

  @override
  Widget build(BuildContext ctx) => Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    TimerBar(progress: _tPct), const SizedBox(height: 16),
    const Text('Encuentra el símbolo diferente', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
    Text('Racha: $_streak 🔥', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
    const SizedBox(height: 32),
    GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 12, crossAxisSpacing: 12),
      itemCount: _items.length,
      itemBuilder: (_, i) => GestureDetector(onTap: () => _pick(i), child: Container(
        height: 70,
        decoration: BoxDecoration(color: AppTheme.surface2, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.border)),
        child: Center(child: Text(_items[i], style: const TextStyle(color: AppTheme.textPrimary, fontSize: 28, fontWeight: FontWeight.w700))),
      ))),
  ]));
}
