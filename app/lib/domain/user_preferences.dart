import '../core/material.dart';

/// User-controlled personalization for the daily briefing.
class UserPreferences {
  const UserPreferences({
    required this.topics,
    required this.mutedSourceIds,
    required this.speechRate,
    required this.themeMode,
    this.languageCode,
  });

  factory UserPreferences.defaults() => const UserPreferences(
    topics: {
      'Mundo',
      'Política',
      'Economia',
      'Tecnologia',
      'Ciência',
      'Saúde',
      'Ambiente',
      'Cultura',
      'Sociedade',
      'Desporto',
    },
    mutedSourceIds: {},
    speechRate: 0.5,
    themeMode: ThemeMode.system,
    languageCode: null,
  );

  final Set<String> topics;
  final Set<String> mutedSourceIds;

  /// Preferred text-to-speech rate passed to the native TTS engine.
  final double speechRate;
  final ThemeMode themeMode;

  /// Null follows the device language (when supported); otherwise one of
  /// `pt`, `en`, `fr`, `es`, `de` or `lb`.
  final String? languageCode;

  UserPreferences copyWith({
    Set<String>? topics,
    Set<String>? mutedSourceIds,
    double? speechRate,
    ThemeMode? themeMode,
    String? languageCode,
  }) {
    return UserPreferences(
      topics: topics ?? this.topics,
      mutedSourceIds: mutedSourceIds ?? this.mutedSourceIds,
      speechRate: speechRate ?? this.speechRate,
      themeMode: themeMode ?? this.themeMode,
      languageCode: languageCode ?? this.languageCode,
    );
  }

  Map<String, dynamic> toJson() => {
    'topics': topics.toList()..sort(),
    'mutedSourceIds': mutedSourceIds.toList()..sort(),
    'speechRate': speechRate,
    'themeMode': themeMode.name,
    'languageCode': languageCode,
  };

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    final defaults = UserPreferences.defaults();
    return UserPreferences(
      topics:
          (json['topics'] as List?)?.cast<String>().toSet() ?? defaults.topics,
      mutedSourceIds:
          (json['mutedSourceIds'] as List?)?.cast<String>().toSet() ??
          defaults.mutedSourceIds,
      speechRate:
          (json['speechRate'] as num?)?.toDouble() ?? defaults.speechRate,
      themeMode: ThemeMode.values.firstWhere(
        (mode) => mode.name == json['themeMode'],
        orElse: () => defaults.themeMode,
      ),
      languageCode: json['languageCode'] as String?,
    );
  }
}
