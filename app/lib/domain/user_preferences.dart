import 'package:flutter/material.dart';

/// User-controlled personalization for the daily briefing.
class UserPreferences {
  const UserPreferences({
    required this.topics,
    required this.mutedSourceIds,
    required this.speechRate,
    required this.themeMode,
  });

  factory UserPreferences.defaults() => const UserPreferences(
    topics: {
      'Mundo',
      'Tecnologia',
      'Economia',
      'Ciência',
      'Cultura',
      'Ambiente',
    },
    mutedSourceIds: {},
    speechRate: 0.5,
    themeMode: ThemeMode.system,
  );

  final Set<String> topics;
  final Set<String> mutedSourceIds;

  /// Preferred text-to-speech rate passed to the native TTS engine.
  final double speechRate;
  final ThemeMode themeMode;

  UserPreferences copyWith({
    Set<String>? topics,
    Set<String>? mutedSourceIds,
    double? speechRate,
    ThemeMode? themeMode,
  }) {
    return UserPreferences(
      topics: topics ?? this.topics,
      mutedSourceIds: mutedSourceIds ?? this.mutedSourceIds,
      speechRate: speechRate ?? this.speechRate,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  Map<String, dynamic> toJson() => {
    'topics': topics.toList()..sort(),
    'mutedSourceIds': mutedSourceIds.toList()..sort(),
    'speechRate': speechRate,
    'themeMode': themeMode.name,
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
    );
  }
}
