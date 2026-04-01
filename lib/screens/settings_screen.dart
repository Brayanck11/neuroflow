// lib/screens/settings_screen.dart
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';
import '../widgets/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  final UserProfile profile;
  final VoidCallback onSave;
  const SettingsScreen({super.key, required this.profile, required this.onSave});
  @override State<SettingsScreen> createState() => _SettingsScreenState();
}
class _SettingsScreenState extends State<SettingsScreen> {
  late bool _notifEnabled;
  late int _hour;
  late int _minute;

  @override void initState() {
    super.initState();
    _notifEnabled = widget.profile.notificationsEnabled;
    _hour = widget.profile.notificationHour;
    _minute = widget.profile.notificationMinute;
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _hour, minute: _minute),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(primary: AppTheme.accent, surface: AppTheme.surface),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() { _hour = picked.hour; _minute = picked.minute; });
  }

  Future<void> _save() async {
    widget.profile.notificationsEnabled = _notifEnabled;
    widget.profile.notificationHour = _hour;
    widget.profile.notificationMinute = _minute;
    await StorageService.saveProfile(widget.profile);
    if (_notifEnabled) {
      await NotificationService.scheduleDailyReminder(hour: _hour, minute: _minute);
    } else {
      await NotificationService.cancelAll();
    }
    widget.onSave();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Configuración guardada'), backgroundColor: AppTheme.accent3),
      );
    }
  }

  @override
  Widget build(BuildContext ctx) => SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('NOTIFICACIONES', style: TextStyle(color: AppTheme.textMuted, fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600)),
    const SizedBox(height: 12),
    GlassCard(child: Column(children: [
      Row(children: [
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Recordatorio diario', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
          SizedBox(height: 2),
          Text('Recibe una notificación para jugar cada día', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
        ])),
        Switch(value: _notifEnabled, onChanged: (v) => setState(() => _notifEnabled = v), activeColor: AppTheme.accent),
      ]),
      if (_notifEnabled) ...[
        const Divider(color: AppTheme.border, height: 24),
        GestureDetector(onTap: _pickTime, child: Row(children: [
          const Icon(Icons.access_time_rounded, color: AppTheme.accent, size: 20),
          const SizedBox(width: 12),
          const Expanded(child: Text('Hora del recordatorio', style: TextStyle(color: AppTheme.textPrimary))),
          Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(color: AppTheme.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.accent.withOpacity(0.4))),
            child: Text('${_hour.toString().padLeft(2,'0')}:${_minute.toString().padLeft(2,'0')}',
              style: const TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w700, fontSize: 16))),
        ])),
      ],
    ])),
    const SizedBox(height: 24),
    const Text('INFORMACIÓN', style: TextStyle(color: AppTheme.textMuted, fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600)),
    const SizedBox(height: 12),
    GlassCard(child: Column(children: [
      _infoRow('Versión', '1.0.0'),
      const Divider(color: AppTheme.border, height: 20),
      _infoRow('Partidas jugadas', '${widget.profile.gamesPlayed}'),
      const Divider(color: AppTheme.border, height: 20),
      _infoRow('Puntos totales', '${widget.profile.totalScore}'),
      const Divider(color: AppTheme.border, height: 20),
      _infoRow('Mejor racha', '${widget.profile.streak} días'),
    ])),
    const SizedBox(height: 32),
    NeonButton(label: '💾  Guardar configuración', width: double.infinity, onTap: _save),
  ]));

  Widget _infoRow(String lbl, String val) => Row(children: [
    Expanded(child: Text(lbl, style: const TextStyle(color: AppTheme.textMuted))),
    Text(val, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
  ]);
}
