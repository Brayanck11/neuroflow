// lib/games/game_categories.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../screens/game_screen.dart';
import '../widgets/app_theme.dart';

class GameCategories extends StatefulWidget {
  final Function(int) onScore; final Function(int) onLevel; final VoidCallback onEnd; final GameMode mode;
  const GameCategories({super.key, required this.onScore, required this.onLevel, required this.onEnd, required this.mode});
  @override State<GameCategories> createState() => _GameCategoriesState();
}
class _GameCategoriesState extends State<GameCategories> {
  static const _data = {
    'Frutas': ['Manzana','Pera','Mango','Uva','Sandía','Kiwi','Durazno'],
    'Animales': ['Perro','León','Delfín','Águila','Tortuga','Elefante','Koala'],
    'Colores': ['Rojo','Azul','Verde','Amarillo','Morado','Naranja','Rosa'],
    'Países': ['Colombia','Francia','Japón','Brasil','Egipto','Australia','Canadá'],
    'Deportes': ['Fútbol','Tenis','Natación','Ciclismo','Boxeo','Golf','Voleibol'],
    'Instrumentos': ['Guitarra','Piano','Violín','Batería','Trompeta','Flauta','Arpa'],
  };
  String _category = ''; String _word = ''; bool _belongs = true; int _level = 1; double _tPct = 1.0; Timer? _t; int _streak = 0;
  @override void initState() { super.initState(); _next(); }
  @override void dispose() { _t?.cancel(); super.dispose(); }
  void _next() {
    _t?.cancel();
    final cats = _data.keys.toList()..shuffle();
    _category = cats.first;
    _belongs = Random().nextBool();
    if (_belongs) {
      final words = _data[_category]!;
      _word = words[Random().nextInt(words.length)];
    } else {
      final otherCat = cats.firstWhere((c) => c != _category);
      final words = _data[otherCat]!;
      _word = words[Random().nextInt(words.length)];
    }
    double left = (6.0 - min(_level * 0.3, 4.0));
    _tPct = 1.0;
    if (widget.mode == GameMode.countdown) {
      _t = Timer.periodic(const Duration(milliseconds: 100), (t) {
        if (!mounted) { t.cancel(); return; }
        left -= 0.1;
        setState(() => _tPct = (left / 6).clamp(0, 1));
        if (left <= 0) { t.cancel(); widget.onEnd(); }
      });
    }
    setState(() {});
  }
  void _answer(bool ans) {
    _t?.cancel();
    if (ans == _belongs) {
      _streak++;
      widget.onScore(80 + _streak * 15 + (_tPct * 80).round());
      _level++; widget.onLevel(_level);
      Future.delayed(const Duration(milliseconds: 300), _next);
    } else {
      _streak = 0;
      widget.onEnd();
    }
  }
  @override
  Widget build(BuildContext ctx) => Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    TimerBar(progress: _tPct), const SizedBox(height: 32),
    Text('Categoría:', style: const TextStyle(color: AppTheme.textMuted, fontSize: 13, letterSpacing: 0.8)),
    const SizedBox(height: 8),
    Container(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(color: AppTheme.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppTheme.accent.withOpacity(0.4))),
      child: Text(_category, style: const TextStyle(color: AppTheme.accent, fontSize: 18, fontWeight: FontWeight.w700))),
    const SizedBox(height: 32),
    Text(_word, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 42, fontWeight: FontWeight.w800)),
    const SizedBox(height: 8),
    Text('Racha: $_streak 🔥', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
    const SizedBox(height: 40),
    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      _btn('✓ Pertenece', AppTheme.accent3, () => _answer(true)),
      const SizedBox(width: 16),
      _btn('✗ No pertenece', AppTheme.accent4, () => _answer(false)),
    ]),
  ]));
  Widget _btn(String l, Color c, VoidCallback f) => GestureDetector(onTap: f, child: Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    decoration: BoxDecoration(color: c.withOpacity(0.15), borderRadius: BorderRadius.circular(14), border: Border.all(color: c)),
    child: Text(l, style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 14)),
  ));
}
