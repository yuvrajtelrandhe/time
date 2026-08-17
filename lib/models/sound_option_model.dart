/// A single selectable alert sound (shown in Settings > Alarm).
class SoundOption {
  final String id;
  final String label;
  final String asset; // path under assets/sounds/

  const SoundOption({required this.id, required this.label, required this.asset});
}

/// The sound clips bundled with the app. Add more by dropping an mp3 in
/// assets/sounds/, listing it in pubspec.yaml (already wildcarded), and
/// adding an entry here.
class SoundCatalog {
  SoundCatalog._();

  static const List<SoundOption> intervalSounds = [
    SoundOption(id: 'interval_1', label: 'Soft Chime', asset: 'sounds/interval_1.mp3'),
    SoundOption(id: 'interval_2', label: 'Digital Blip', asset: 'sounds/interval_2.mp3'),
    SoundOption(id: 'interval_3', label: 'Marimba Ping', asset: 'sounds/interval_3.mp3'),
    SoundOption(id: 'interval_4', label: 'Quick Tick', asset: 'sounds/interval_4.mp3'),
  ];

  static const List<SoundOption> endSounds = [
    SoundOption(id: 'end_1', label: 'Classic Alarm', asset: 'sounds/end_1.mp3'),
    SoundOption(id: 'end_2', label: 'Energetic Bell', asset: 'sounds/end_2.mp3'),
  ];

  static const SoundOption countdownSound =
      SoundOption(id: 'countdown_3sec', label: 'Final 3-Second Countdown', asset: 'sounds/countdown_3sec.mp3');

  static SoundOption intervalById(String id) =>
      intervalSounds.firstWhere((s) => s.id == id, orElse: () => intervalSounds.first);

  static SoundOption endById(String id) =>
      endSounds.firstWhere((s) => s.id == id, orElse: () => endSounds.first);
}
