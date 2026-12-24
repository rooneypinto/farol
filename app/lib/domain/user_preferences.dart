import '../core/material.dart';
import 'topics.dart';

/// User-controlled personalization for the daily briefing.
class UserPreferences {
  const UserPreferences({
    required this.topics,
    required this.mutedSourceIds,
    required this.speechRate,
    required this.themeMode,
    this.languageCode,
    this.voiceName,
    this.voiceLocale,
    this.useFahrenheit = false,
  });

  factory UserPreferences.defaults() => const UserPreferences(
    topics: canonicalTopicSet,
    mutedSourceIds: {},
    speechRate: 1.0,
    themeMode: ThemeMode.system,
    languageCode: null,
    voiceName: null,
    voiceLocale: null,
    useFahrenheit: false,
  );

  /// Selectable voice speed multipliers. 1.0× is normal reading speed.
  static const List<double> speechRateOptions = [
    0.75,
    1.0,
    1.25,
    1.5,
    1.75,
    2.0,
  ];

  final Set<String> topics;
  final Set<String> mutedSourceIds;

  /// Preferred text-to-speech speed multiplier (1.0 = normal). Native
  /// engines get their own 0.5-based normalisation in the speech service;
  /// the browser SpeechSynthesis API uses the multiplier directly.
  final double speechRate;
  final ThemeMode themeMode;

  /// Null follows the device language (when supported); otherwise one of
  /// `pt`, `en`, `fr`, `es`, `de` or `lb`.
  final String? languageCode;

  /// Optional device voice chosen in Preferences (name + locale identify the
  /// same voice across engine restarts). Null means automatic best-quality
  /// local voice.
  final String? voiceName;
  final String? voiceLocale;

  /// Temperature display preference for the weather sidebar and sheet.
  final bool useFahrenheit;

  UserPreferences copyWith({
    Set<String>? topics,
    Set<String>? mutedSourceIds,
    double? speechRate,
    ThemeMode? themeMode,
    String? languageCode,
    String? voiceName,
    String? voiceLocale,
    bool clearVoice = false,
    bool? useFahrenheit,
  }) {
    return UserPreferences(
      topics: topics ?? this.topics,
      mutedSourceIds: mutedSourceIds ?? this.mutedSourceIds,
      speechRate: speechRate ?? this.speechRate,
      themeMode: themeMode ?? this.themeMode,
      languageCode: languageCode ?? this.languageCode,
      voiceName: clearVoice ? null : (voiceName ?? this.voiceName),
      voiceLocale: clearVoice ? null : (voiceLocale ?? this.voiceLocale),
      useFahrenheit: useFahrenheit ?? this.useFahrenheit,
    );
  }

  Map<String, dynamic> toJson() => {
    'topics': topics.toList()..sort(),
    'mutedSourceIds': mutedSourceIds.toList()..sort(),
    'speechRate': speechRate,
    'themeMode': themeMode.name,
    'languageCode': languageCode,
    'voiceName': voiceName,
    'voiceLocale': voiceLocale,
    'useFahrenheit': useFahrenheit,
  };

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    final defaults = UserPreferences.defaults();
    final storedTopics = (json['topics'] as List?)?.cast<String>().toSet();
    final topics = storedTopics == null
        ? <String>{...defaults.topics}
        : storedTopics.isEmpty
        ? <String>{}
        : storedTopics.containsAll(legacyDefaultTopics)
        ? <String>{...storedTopics, ...topicsAddedInCurrentEdition}
        : storedTopics;
    return UserPreferences(
      topics: topics,
      mutedSourceIds:
          (json['mutedSourceIds'] as List?)?.cast<String>().toSet() ??
          defaults.mutedSourceIds,
      speechRate: _normalizeSpeechRate(
        (json['speechRate'] as num?)?.toDouble() ?? defaults.speechRate,
      ),
      themeMode: ThemeMode.values.firstWhere(
        (mode) => mode.name == json['themeMode'],
        orElse: () => defaults.themeMode,
      ),
      languageCode: json['languageCode'] as String?,
      voiceName: json['voiceName'] as String?,
      voiceLocale: json['voiceLocale'] as String?,
      useFahrenheit: json['useFahrenheit'] as bool? ?? false,
    );
  }

  /// Converts the pre-0.5 engine-normalised values (0.4/0.5/0.6) to speed
  /// multipliers (0.75×/1.0×/1.25×) and snaps any other value to the nearest
  /// selectable speed.
  static double _normalizeSpeechRate(double raw) {
    if ((raw - 0.4).abs() < 0.01) return 0.75;
    if ((raw - 0.5).abs() < 0.01) return 1.0;
    if ((raw - 0.6).abs() < 0.01) return 1.25;
    var best = speechRateOptions.first;
    var bestDistance = (best - raw).abs();
    for (final option in speechRateOptions.skip(1)) {
      final distance = (option - raw).abs();
      if (distance < bestDistance) {
        best = option;
        bestDistance = distance;
      }
    }
    return best;
  }
}
