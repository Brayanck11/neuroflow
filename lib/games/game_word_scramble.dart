// lib/games/game_word_scramble.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../screens/game_screen.dart';
import '../widgets/app_theme.dart';

class GameWordScramble extends StatefulWidget {
  final Function(int) onScore; final Function(int) onLevel; final VoidCallback onEnd; final GameMode mode;
  const GameWordScramble({super.key, required this.onScore, required this.onLevel, required this.onEnd, required this.mode});
  @override State<GameWordScramble> createState() => _GameWordScrambleState();
}
class _GameWordScrambleState extends State<GameWordScramble> {
  static const _words = [
    {'w':'CASA','h':'Lugar donde vivimos'},{'w':'LIBRO','h':'Fuente de conocimiento'},
    {'w':'PLAYA','h':'Arena y mar'},{'w':'CIUDAD','h':'Lugar urbano'},
    {'w':'MUSICA','h':'Arte de los sonidos'},{'w':'TIEMPO','h':'Clima o duración'},
    {'w':'FUEGO','h':'Llamas y calor'},{'w':'PUENTE','h':'Une dos orillas'},
    {'w':'NOCHE','h':'Opuesto al día'},{'w':'VUELO','h':'Acción de volar'},
    {'w':'QUESO','h':'Derivado de la leche'},{'w':'SILLA','h':'Mueble para sentarse'},
    {'w':'RELOJ','h':'Mide el tiempo'},{'w':'SABOR','h':'Lo que siente el gusto'},
    {'w':'BOSQUE','h':'Conjunto de árboles'},{'w':'MANZANA','h':'Fruta roja o verde'},
    {'w':'ESTRELLA','h':'Brilla en el cielo nocturno'},{'w':'TORTUGA','h':'Animal lento con caparazón'},
  ];
  List<Map<String,String>> _shuffled = []; int _idx = 0; String _scrambled = ''; String _hint = ''; String _target = '';
  final _ctrl = TextEditingController(); bool _wrong = false; double _tPct = 1.0; Timer? _t; int _level = 1;
  @override void initState() { super.initState(); _shuffled = List.from(_words)..shuffle(); _next(); }
  @override void dispose() { _t?.cancel(); _ctrl.dispose(); super.dispose(); }
  String _scramble(String w) { final a = w.split('')..shuffle(); return a.join(); }
  void _next() {
    _t?.cancel();
    if (_idx >= _shuffled.length) { widget.onEnd(); return; }
    final entry = _shuffled[_idx];
    _target = entry['w']!; _hint = entry['h']!;
    String sc; do { sc = _scramble(_target); } while (sc == _target);
    _scrambled = sc; _ctrl.clear(); _wrong = false;
    double left = 12.0; _tPct = 1.0;
    if (widget.mode==GameMode.countdown) {
      _t = Timer.periodic(const Duration(milliseconds:100), (t) {
        if (!mounted){t.cancel();return;} left-=0.1; setState(()=>_tPct=(left/12).clamp(0,1)); if(left<=0){t.cancel();_idx++;_next();}
      });
    }
    setState((){});
  }
  void _check() {
    _t?.cancel();
    if (_ctrl.text.trim().toUpperCase() == _target) {
      widget.onScore(100 + (_tPct*120).round()); _level++; widget.onLevel(_level); _idx++;
      Future.delayed(const Duration(milliseconds:400), _next);
    } else { setState(()=>_wrong=true); Future.delayed(const Duration(milliseconds:600), () { if(mounted) setState(()=>_wrong=false); _t = Timer(const Duration(seconds:8), () { if(mounted){_idx++;_next();}}); }); }
  }
  @override
  Widget build(BuildContext ctx) => Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    TimerBar(progress: _tPct), const SizedBox(height: 32),
    Text(_scrambled, style: const TextStyle(color: AppTheme.accent2, fontSize: 36, fontWeight: FontWeight.w800, letterSpacing: 6)),
    const SizedBox(height: 8),
    Text('💡 $_hint', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
    const SizedBox(height: 28),
    Row(children: [
      Expanded(child: TextField(controller: _ctrl, textCapitalization: TextCapitalization.characters, textAlign: TextAlign.center,
        style: TextStyle(color: _wrong ? AppTheme.accent4 : AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 18),
        decoration: InputDecoration(hintText: 'Tu respuesta...', hintStyle: const TextStyle(color: AppTheme.textMuted),
          filled: true, fillColor: AppTheme.surface2,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: _wrong ? AppTheme.accent4 : AppTheme.border)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: _wrong ? AppTheme.accent4 : AppTheme.border)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.accent))),
        onSubmitted: (_)=>_check())),
      const SizedBox(width: 12),
      GestureDetector(onTap: _check, child: Container(padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppTheme.accent, AppTheme.accent2]), borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.check_rounded, color: Colors.white))),
    ]),
  ]));
}
