// lib/games/game_memory_sequence.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../screens/game_screen.dart';
import '../widgets/app_theme.dart';

class GameMemorySequence extends StatefulWidget {
  final Function(int) onScore;
  final Function(int) onLevel;
  final VoidCallback onEnd;
  final GameMode mode;
  const GameMemorySequence({super.key, required this.onScore, required this.onLevel, required this.onEnd, required this.mode});
  @override State<GameMemorySequence> createState() => _GameMemorySequenceState();
}

class _GameMemorySequenceState extends State<GameMemorySequence> {
  List<int> _seq = [];
  List<int> _userSeq = [];
  bool _showing = true;
  int _showIdx = -1;
  int _level = 1;
  Timer? _timer;
  double _timerPct = 1.0;
  Timer? _countTimer;

  @override void initState() { super.initState(); _nextRound(); }
  @override void dispose() { _timer?.cancel(); _countTimer?.cancel(); super.dispose(); }

  void _nextRound() {
    final len = 3 + (_level * 1.5).floor();
    _seq = List.generate(len, (_) => Random().nextInt(9) + 1);
    _userSeq = [];
    setState(() { _showing = true; _showIdx = -1; });
    _showSequence();
  }

  void _showSequence() {
    int i = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 700), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() => _showIdx = i < _seq.length ? i : -1);
      i++;
      if (i > _seq.length) {
        t.cancel();
        setState(() => _showing = false);
        if (widget.mode == GameMode.countdown) _startCountdown();
      }
    });
  }

  void _startCountdown() {
    final total = _seq.length * 3.0;
    double left = total;
    _countTimer = Timer.periodic(const Duration(milliseconds: 100), (t) {
      if (!mounted) { t.cancel(); return; }
      left -= 0.1;
      setState(() => _timerPct = (left / total).clamp(0, 1));
      if (left <= 0) { t.cancel(); widget.onEnd(); }
    });
  }

  void _pick(int n) {
    if (_showing) return;
    final idx = _userSeq.length;
    _userSeq.add(n);
    if (n != _seq[idx]) { widget.onEnd(); return; }
    if (_userSeq.length == _seq.length) {
      _countTimer?.cancel();
      widget.onScore(100 + _level * 20);
      _level++;
      widget.onLevel(_level);
      Future.delayed(const Duration(milliseconds: 500), _nextRound);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          if (widget.mode == GameMode.countdown) TimerBar(progress: _timerPct),
          const SizedBox(height: 20),
          Text(_showing ? 'Memoriza la secuencia' : 'Repite la secuencia',
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12, letterSpacing: 0.8)),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8, runSpacing: 8, alignment: WrapAlignment.center,
            children: _seq.asMap().entries.map((e) {
              final active = _showing && _showIdx == e.key;
              final answered = !_showing && e.key < _userSeq.length;
              final correct = answered && _userSeq[e.key] == _seq[e.key];
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: active ? AppTheme.accent.withOpacity(0.2) : (correct ? AppTheme.accent3.withOpacity(0.15) : AppTheme.surface2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: active ? AppTheme.accent : (correct ? AppTheme.accent3 : AppTheme.border)),
                  boxShadow: active ? [BoxShadow(color: AppTheme.accent.withOpacity(0.3), blurRadius: 12)] : null,
                ),
                child: Center(child: Text(
                  _showing ? (active ? _seq[e.key].toString() : '?') : (answered ? _userSeq[e.key].toString() : '?'),
                  style: TextStyle(color: active ? AppTheme.accent : AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 16),
                )),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          if (!_showing) ...[
            Wrap(
              spacing: 10, runSpacing: 10, alignment: WrapAlignment.center,
              children: List.generate(9, (i) => GestureDetector(
                onTap: () => _pick(i + 1),
                child: Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(color: AppTheme.surface2, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
                  child: Center(child: Text('${i+1}', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 18))),
                ),
              )),
            ),
          ],
        ],
      ),
    );
  }
}
