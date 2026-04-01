// lib/games/game_tap_target.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../screens/game_screen.dart';
import '../widgets/app_theme.dart';

class GameTapTarget extends StatefulWidget {
  final Function(int) onScore; final Function(int) onLevel; final VoidCallback onEnd; final GameMode mode;
  const GameTapTarget({super.key, required this.onScore, required this.onLevel, required this.onEnd, required this.mode});
  @override State<GameTapTarget> createState() => _GameTapTargetState();
}
class _GameTapTargetState extends State<GameTapTarget> {
  double _x = 0.5; double _y = 0.5; bool _visible = false; int _hits = 0; int _misses = 0; int _level = 1; Timer? _t;
  @override void initState() { super.initState(); _spawn(); }
  @override void dispose() { _t?.cancel(); super.dispose(); }
  void _spawn() {
    final r = Random();
    setState(() { _x = 0.1 + r.nextDouble() * 0.8; _y = 0.1 + r.nextDouble() * 0.8; _visible = true; });
    final dur = (1200 - _level * 50).clamp(400, 1200);
    _t = Timer(Duration(milliseconds: dur), () {
      if (!mounted) return; if (_visible) { _misses++; if (_misses >= 3) { widget.onEnd(); return; } }
      _spawn();
    });
  }
  void _hit() { _t?.cancel(); _hits++; widget.onScore(50 + _level * 10); if (_hits % 5 == 0) { _level++; widget.onLevel(_level); } _spawn(); }
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (ctx, c) {
    final size = (60.0 - _level * 2).clamp(30.0, 60.0);
    return GestureDetector(onTap: () { if (!_visible) { _misses++; if (_misses >= 3) widget.onEnd(); } },
      child: Container(color: AppTheme.bg, child: Stack(children: [
        Padding(padding: const EdgeInsets.all(20), child: Column(children: [
          Text('Toca: $_hits  |  Fallos: $_misses/3', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
        ])),
        if (_visible) Positioned(
          left: _x * c.maxWidth - size / 2, top: _y * c.maxHeight - size / 2,
          child: GestureDetector(onTap: _hit, child: Container(width: size, height: size,
            decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.accent3.withOpacity(0.2), border: Border.all(color: AppTheme.accent3, width: 2),
              boxShadow: [BoxShadow(color: AppTheme.accent3.withOpacity(0.4), blurRadius: 20)]),
            child: const Center(child: Text('⚡', style: TextStyle(fontSize: 16))))),
        ),
      ])));
  });
}
