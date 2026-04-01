// lib/games/game_card_pairs.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../screens/game_screen.dart';
import '../widgets/app_theme.dart';

class GameCardPairs extends StatefulWidget {
  final Function(int) onScore; final Function(int) onLevel; final VoidCallback onEnd; final GameMode mode;
  const GameCardPairs({super.key, required this.onScore, required this.onLevel, required this.onEnd, required this.mode});
  @override State<GameCardPairs> createState() => _GameCardPairsState();
}
class _GameCardPairsState extends State<GameCardPairs> {
  static const _emojis = ['🐶','🐱','🦊','🐻','🐼','🦁','🐸','🦋','🌟','🍎','🚀','🎸'];
  List<String> _cards = []; List<bool> _flipped = []; List<bool> _matched = [];
  int _first = -1; int _level = 1; int _moves = 0; bool _locked = false;
  @override void initState() { super.initState(); _setup(); }
  void _setup() {
    final count = (2 + _level).clamp(2, 6);
    final pairs = (_emojis..shuffle()).take(count).toList();
    _cards = [...pairs, ...pairs]..shuffle();
    _flipped = List.filled(_cards.length, false);
    _matched = List.filled(_cards.length, false);
    _first = -1; _moves = 0; _locked = false;
    setState(() {});
  }
  void _tap(int i) {
    if (_locked || _flipped[i] || _matched[i]) return;
    setState(() => _flipped[i] = true);
    if (_first == -1) { _first = i; return; }
    _moves++;
    if (_cards[_first] == _cards[i]) {
      setState(() { _matched[_first] = true; _matched[i] = true; _first = -1; });
      if (_matched.every((m) => m)) {
        widget.onScore(200 + _level * 30 - _moves * 5);
        _level++; widget.onLevel(_level);
        Future.delayed(const Duration(milliseconds: 600), _setup);
      }
    } else {
      final prev = _first; _first = -1; _locked = true;
      Timer(const Duration(milliseconds: 800), () {
        if (!mounted) return;
        setState(() { _flipped[prev] = false; _flipped[i] = false; _locked = false; });
      });
    }
  }
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.all(20), child: Column(children: [
    Text('Encuentra los pares — $_moves movimientos', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
    const SizedBox(height: 20),
    GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 10, crossAxisSpacing: 10),
      itemCount: _cards.length,
      itemBuilder: (_, i) => GestureDetector(onTap: () => _tap(i), child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: _matched[i] ? AppTheme.accent3.withOpacity(0.15) : (_flipped[i] ? AppTheme.accent.withOpacity(0.1) : AppTheme.surface2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _matched[i] ? AppTheme.accent3 : (_flipped[i] ? AppTheme.accent : AppTheme.border)),
        ),
        child: Center(child: Text(_flipped[i] || _matched[i] ? _cards[i] : '?', style: const TextStyle(fontSize: 22))),
      ))),
  ]));
}
