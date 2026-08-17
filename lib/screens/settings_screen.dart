import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sound_option_model.dart';
import '../providers/settings_provider.dart';
import '../repositories/alert_repository.dart';
import '../repositories/settings_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import 'account_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AlertRepository _previewPlayer = AlertRepository();

  @override
  void dispose() {
    _previewPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    if (!settings.loaded) {
      return const Center(child: CircularProgressIndicator());
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          const Text('Settings',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),

          const _SectionLabel('Account'),
          GlassCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: AppColors.surfaceElevated,
                child: Icon(Icons.person_rounded, color: AppColors.neonPurple),
              ),
              title: const Text('Manage account', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
              subtitle: const Text('Edit profile, sign out', style: TextStyle(color: AppColors.textSecondary)),
              trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AccountScreen())),
            ),
          ),
          const SizedBox(height: 24),

          const _SectionLabel('Theme'),
          GlassCard(
            child: RadioGroup<AppThemeStyle>(
              groupValue: settings.theme,
              onChanged: (v) => settings.setTheme(v!),
              child: Column(
                children: AppThemeStyle.values.map((style) {
                  final selected = settings.theme == style;
                  return RadioListTile<AppThemeStyle>(
                    contentPadding: EdgeInsets.zero,
                    value: style,
                    activeColor: AppColors.neonPurple,
                    title: Row(
                      children: [
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(gradient: style.gradient, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 10),
                        Text(style.label,
                            style: TextStyle(
                                color: selected ? AppColors.textPrimary : AppColors.textSecondary,
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 24),

          const _SectionLabel('Alarm'),
          GlassCard(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.neonPurple,
                  value: settings.intervalSoundEnabled,
                  onChanged: settings.setIntervalSound,
                  title: const Text('Timer interval sound', style: TextStyle(color: AppColors.textPrimary)),
                  subtitle: const Text('Beep every interval while a timer runs', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ),
                if (settings.intervalSoundEnabled)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _SoundPicker(
                      options: SoundCatalog.intervalSounds,
                      selectedId: settings.intervalSoundId,
                      onSelect: settings.setIntervalSoundId,
                      onPreview: (asset) => _previewPlayer.preview(asset),
                    ),
                  ),
                const Divider(height: 1),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.neonPurple,
                  value: settings.endSoundEnabled,
                  onChanged: settings.setEndSound,
                  title: const Text('Timer end sound', style: TextStyle(color: AppColors.textPrimary)),
                  subtitle: const Text('Loud alarm when a timer finishes', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ),
                if (settings.endSoundEnabled)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _SoundPicker(
                      options: SoundCatalog.endSounds,
                      selectedId: settings.endSoundId,
                      onSelect: settings.setEndSoundId,
                      onPreview: (asset) => _previewPlayer.preview(asset),
                    ),
                  ),
                const Divider(height: 1),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.neonPurple,
                  value: settings.countdownEnabled,
                  onChanged: settings.setCountdownEnabled,
                  title: const Text('Final 3-second countdown', style: TextStyle(color: AppColors.textPrimary)),
                  subtitle: const Text('Plays a countdown clip 3 seconds before a timer ends', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ),
                if (settings.countdownEnabled)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => _previewPlayer.preview(SoundCatalog.countdownSound.asset),
                        icon: const Icon(Icons.play_circle_outline_rounded, size: 18, color: AppColors.neonGreen),
                        label: const Text('Preview countdown sound', style: TextStyle(color: AppColors.neonGreen, fontSize: 12)),
                        style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 0)),
                      ),
                    ),
                  ),
                const Divider(height: 1),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.neonPurple,
                  value: settings.snoozeEnabled,
                  onChanged: settings.setSnoozeEnabled,
                  title: const Text('Snooze on end alarm', style: TextStyle(color: AppColors.textPrimary)),
                  subtitle: Text('Snooze duration: ${settings.snoozeMinutes} min',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ),
                if (settings.snoozeEnabled)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 8),
                    child: Slider(
                      value: settings.snoozeMinutes.toDouble(),
                      min: 1,
                      max: 15,
                      divisions: 14,
                      activeColor: AppColors.neonPurple,
                      label: '${settings.snoozeMinutes} min',
                      onChanged: (v) => settings.setSnoozeMinutes(v.round()),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const _SectionLabel('Feedback'),
          GlassCard(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.neonPurple,
              value: settings.vibrationEnabled,
              onChanged: settings.setVibration,
              title: const Text('Vibration', style: TextStyle(color: AppColors.textPrimary)),
              subtitle: const Text('Vibrate on interval beeps and alarms', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ),
          ),
          const SizedBox(height: 24),

          const _SectionLabel('Stopwatch & Data'),
          GlassCard(
            child: Column(
              children: [
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Stopwatch precision', style: TextStyle(color: AppColors.textPrimary)),
                  subtitle: Text('Display seconds or milliseconds', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ),
                Row(
                  children: [
                    Expanded(
                      child: _ChoiceChip(
                        label: 'Seconds',
                        selected: settings.precision == StopwatchPrecision.seconds,
                        onTap: () => settings.setPrecision(StopwatchPrecision.seconds),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ChoiceChip(
                        label: 'Milliseconds',
                        selected: settings.precision == StopwatchPrecision.milliseconds,
                        onTap: () => settings.setPrecision(StopwatchPrecision.milliseconds),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 12),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Data & CSV export', style: TextStyle(color: AppColors.textPrimary)),
                  subtitle: Text('Choose what gets included in exports', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ),
                Row(
                  children: [
                    Expanded(
                      child: _ChoiceChip(
                        label: 'CSV only',
                        selected: settings.csvMode == CsvExportMode.csvOnly,
                        onTap: () => settings.setCsvMode(CsvExportMode.csvOnly),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ChoiceChip(
                        label: 'CSV + Summary',
                        selected: settings.csvMode == CsvExportMode.csvWithSummary,
                        onTap: () => settings.setCsvMode(CsvExportMode.csvWithSummary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const _SectionLabel('Notifications & Display'),
          GlassCard(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.neonPurple,
                  value: settings.timerNotifications,
                  onChanged: settings.setTimerNotifications,
                  title: const Text('Timer notifications', style: TextStyle(color: AppColors.textPrimary)),
                  subtitle: const Text('Show a notification while a timer runs', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.neonPurple,
                  value: settings.showOnLockScreen,
                  onChanged: settings.setShowOnLockScreen,
                  title: const Text('Show timer on lock screen', style: TextStyle(color: AppColors.textPrimary)),
                  subtitle: const Text('Display live countdown on the lock screen', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.neonPurple,
                  value: settings.floatingActive,
                  onChanged: settings.setFloatingActive,
                  title: const Text('Floating window during use', style: TextStyle(color: AppColors.textPrimary)),
                  subtitle: const Text('Keep a mini timer floating over other apps', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: Text(text,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.6)),
    );
  }
}

class _SoundPicker extends StatelessWidget {
  final List<SoundOption> options;
  final String selectedId;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onPreview;

  const _SoundPicker({
    required this.options,
    required this.selectedId,
    required this.onSelect,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: options.map((option) {
        final selected = option.id == selectedId;
        return InkWell(
          onTap: () => onSelect(option.id),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? AppColors.neonPurple.withValues(alpha: 0.14) : AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: selected ? AppColors.neonPurple : Colors.white10),
            ),
            child: Row(
              children: [
                Icon(
                  selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                  size: 18,
                  color: selected ? AppColors.neonPurple : AppColors.textMuted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(option.label,
                      style: TextStyle(
                          color: selected ? AppColors.textPrimary : AppColors.textSecondary,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 13)),
                ),
                IconButton(
                  onPressed: () => onPreview(option.asset),
                  icon: const Icon(Icons.play_circle_outline_rounded, size: 20, color: AppColors.neonGreen),
                  splashRadius: 18,
                  tooltip: 'Preview',
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ChoiceChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.neonPurple.withValues(alpha: 0.2) : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppColors.neonPurple : Colors.white10),
        ),
        child: Text(label,
            style: TextStyle(
                color: selected ? AppColors.neonPurple : AppColors.textSecondary,
                fontWeight: FontWeight.w700,
                fontSize: 12)),
      ),
    );
  }
}
