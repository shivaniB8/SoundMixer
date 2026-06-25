class Preset {
  final String id;
  final String name;
  final String emoji;
  final Map<String, double> volumes;
  final bool isBuiltIn;

  const Preset({
    required this.id,
    required this.name,
    required this.emoji,
    required this.volumes,
    this.isBuiltIn = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'volumes': volumes,
        'isBuiltIn': isBuiltIn,
      };

  factory Preset.fromJson(Map<String, dynamic> json) => Preset(
        id: json['id'] as String,
        name: json['name'] as String,
        emoji: json['emoji'] as String,
        volumes: Map<String, double>.from(
          (json['volumes'] as Map<String, dynamic>).map(
            (k, v) => MapEntry(k, (v as num).toDouble()),
          ),
        ),
        isBuiltIn: (json['isBuiltIn'] as bool?) ?? false,
      );
}

final kBuiltInPresets = [
  Preset(
    id: 'deep_focus',
    name: 'Deep Focus',
    emoji: '🎯',
    isBuiltIn: true,
    volumes: {'rain': 0.6, 'fan': 0.3, 'cafe': 0.2},
  ),
  Preset(
    id: 'sleep_mode',
    name: 'Sleep Mode',
    emoji: '😴',
    isBuiltIn: true,
    volumes: {'rain': 0.5, 'night': 0.4, 'wind': 0.2},
  ),
  Preset(
    id: 'forest_walk',
    name: 'Forest Walk',
    emoji: '🌿',
    isBuiltIn: true,
    volumes: {'forest': 0.7, 'birds': 0.5, 'wind': 0.3},
  ),
  Preset(
    id: 'cozy_night',
    name: 'Cozy Night',
    emoji: '🕯️',
    isBuiltIn: true,
    volumes: {'fire': 0.6, 'rain': 0.4, 'night': 0.3},
  ),
  Preset(
    id: 'ocean_breeze',
    name: 'Ocean Breeze',
    emoji: '🌅',
    isBuiltIn: true,
    volumes: {'ocean': 0.7, 'wind': 0.4, 'birds': 0.3},
  ),
];
