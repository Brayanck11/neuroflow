// lib/games/game_color_memory.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../screens/game_screen.dart';
import '../widgets/app_theme.dart';

class GameColorMemory extends StatefulWidget {
  final Function(int) onScore; final Function(int) onLevel; final VoidCallback onEnd; final GameMode mode;
  const GameColorMemory({super.key, required this.onScore, required this.onLevel, required this.onEnd, required this.mode});
  @override State<GameColorMemory> createState() => _GameColorMemoryState();
}
class _GameColorMemoryState extends State<GameColorMemory> {
  static const _colors = [AppTheme.accent, AppTheme.accent2, AppTheme.accent3, AppTheme.accent4, AppTheme.accent5];
  static const _labels = ['Azul','Morado','Verde','Rojo','Amarillo'];
  List<int> _seq = []; List<int> _user = []; bool _showing = true; int _showIdx = -1; int _level = 1; Timer? _t;
  @override void initState() { super.initState(); _next(); }
  @override void dispose() { _t?.cancel(); super.dispose(); }
  void _next() {
    _seq = List.generate(3 + _level, (_) => Random().nextInt(_colors.length));
    _user = []; setState(() { _showing = true; _showIdx = -1; });
    int i = 0;
    _t = Timer.periodic(const Duration(milliseconds: 800), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() => _showIdx = i < _seq.length ? i : -1);
      i++;
      if (i > _seq.length) { t.cancel(); setState(() => _showing = false); }
    });
  }
  void _pick(int c) {
    if (_showing) return;
    _user.add(c);
    if (c != _seq[_user.length - 1]) { widget.onEnd(); return; }
    if (_user.length == _seq.length) {
      widget.onScore(100 + _level * 20); _level++; widget.onLevel(_level);
      Future.delayed(const Duration(milliseconds: 500), _next);
    }
    setState(() {});
  }
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.all(20), child: Column(children: [
    Text(_showing ? 'Memoriza la secuencia de colores' : 'Repite la secuencia', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
    const SizedBox(height: 24),
    if (_showing && _showIdx >= 0 && _showIdx < _seq.length)
      AnimatedContainer(duration: const Duration(milliseconds: 200), width: 100, height: 100,
        decoration: BoxDecoration(color: _colors[_seq[_showIdx]], borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: _colors[_seq[_showIdx]].withOpacity(0.5), blurRadius: 30)]))
    else const SizedBox(height: 100),
    const SizedBox(height: 32),
    if (!_showing) GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.5),
      itemCount: _colors.length,
      itemBuilder: (_, i) => GestureDetector(onTap: () => _pick(i), child: Container(
        decoration: BoxDecoration(color: _colors[i].withOpacity(0.2), borderRadius: BorderRadius.circular(12), border: Border.all(color: _colors[i])),
        child: Center(child: Text(_labels[i], style: TextStyle(color: _colors[i], fontWeight: FontWeight.w700))),
      ))),
  ]));
}
