import '../core/material.dart';
import '../domain/models.dart';
import 'demo_translations.dart';
import 'translations.dart';

/// Six-language string table and formatting helpers for Farol.
///
/// The product copy is authored in European Portuguese and translated into
/// English, French, Spanish, German and Luxembourgish. Keys are shared by all
/// languages and verified by tests.
class FarolStrings {
  FarolStrings(String code)
    : languageCode = supportedCodes.contains(code) ? code : 'pt';

  static const List<String> supportedCodes = [
    'pt',
    'en',
    'fr',
    'es',
    'de',
    'lb',
  ];

  static const Map<String, String> languageNames = {
    'pt': 'Português',
    'en': 'English',
    'fr': 'Français',
    'es': 'Español',
    'de': 'Deutsch',
    'lb': 'Lëtzebuergesch',
  };

  static final List<Locale> supportedLocales = supportedCodes
      .map(Locale.new)
      .toList(growable: false);

  final String languageCode;

  static FarolStrings of(BuildContext context) {
    return FarolStrings(Localizations.localeOf(context).languageCode);
  }

  String t(String key, [Map<String, String>? args]) {
    var value =
        uiTranslations[languageCode]?[key] ??
        demoTranslations[languageCode]?[key] ??
        uiTranslations['en']?[key] ??
        demoTranslations['en']?[key] ??
        key;
    if (args != null) {
      for (final entry in args.entries) {
        value = value.replaceAll('{${entry.key}}', entry.value);
      }
    }
    return value;
  }

  String topicLabel(String internalTopic) {
    const keys = {
      'Mundo': 'topic_mundo',
      'Política': 'topic_politica',
      'Economia': 'topic_economia',
      'Tecnologia': 'topic_tecnologia',
      'Inteligência Artificial': 'topic_inteligencia_artificial',
      'Ciência': 'topic_ciencia',
      'Saúde': 'topic_saude',
      'Saúde Mental': 'topic_saude_mental',
      'Ambiente': 'topic_ambiente',
      'Cultura': 'topic_cultura',
      'Música': 'topic_musica',
      'Entretenimento': 'topic_entretenimento',
      'Jogos': 'topic_jogos',
      'História': 'topic_historia',
      'LGBTQ': 'topic_lgbtq',
      'Sociedade': 'topic_sociedade',
      'Desporto': 'topic_desporto',
    };
    final key = keys[internalTopic];
    return key == null ? internalTopic : t(key);
  }

  String riskLabel(RiskLevel risk) => switch (risk) {
    RiskLevel.low => t('risk_low'),
    RiskLevel.uncertain => t('risk_uncertain'),
    RiskLevel.high => t('risk_high'),
    RiskLevel.unassessed => t('risk_unassessed'),
  };

  String statusLabel(FactCheckStatus status) => switch (status) {
    FactCheckStatus.verified => t('status_verified'),
    FactCheckStatus.unverified => t('status_unverified'),
    FactCheckStatus.disputed => t('status_disputed'),
    FactCheckStatus.opinion => t('status_opinion'),
  };

  String readTime(int minutes) => t('read_time', {'minutes': '$minutes'});

  static const Map<String, Map<String, String>> _countries = {
    'pt': {
      'PT': 'Portugal',
      'BR': 'Brasil',
      'GB': 'Reino Unido',
      'US': 'Estados Unidos',
      'FR': 'França',
      'ES': 'Espanha',
      'DE': 'Alemanha',
      'LU': 'Luxemburgo',
      'QA': 'Catar',
    },
    'en': {
      'PT': 'Portugal',
      'BR': 'Brazil',
      'GB': 'United Kingdom',
      'US': 'United States',
      'FR': 'France',
      'ES': 'Spain',
      'DE': 'Germany',
      'LU': 'Luxembourg',
      'QA': 'Qatar',
    },
    'fr': {
      'PT': 'Portugal',
      'BR': 'Brésil',
      'GB': 'Royaume-Uni',
      'US': 'États-Unis',
      'FR': 'France',
      'ES': 'Espagne',
      'DE': 'Allemagne',
      'LU': 'Luxembourg',
      'QA': 'Qatar',
    },
    'es': {
      'PT': 'Portugal',
      'BR': 'Brasil',
      'GB': 'Reino Unido',
      'US': 'Estados Unidos',
      'FR': 'Francia',
      'ES': 'España',
      'DE': 'Alemania',
      'LU': 'Luxemburgo',
      'QA': 'Catar',
    },
    'de': {
      'PT': 'Portugal',
      'BR': 'Brasilien',
      'GB': 'Vereinigtes Königreich',
      'US': 'Vereinigte Staaten',
      'FR': 'Frankreich',
      'ES': 'Spanien',
      'DE': 'Deutschland',
      'LU': 'Luxemburg',
      'QA': 'Katar',
    },
    'lb': {
      'PT': 'Portugal',
      'BR': 'Brasilien',
      'GB': 'Vereenegt Kinnekräich',
      'US': 'Vereenegt Staaten',
      'FR': 'Frankräich',
      'ES': 'Spuenien',
      'DE': 'Däitschland',
      'LU': 'Lëtzebuerg',
      'QA': 'Katar',
    },
  };

  String countryName(String code) {
    final key = code.toUpperCase();
    return _countries[languageCode]?[key] ?? _countries['en']?[key] ?? key;
  }

  /// Source name with its editorial country, as requested for live sources.
  String sourceLabel(NewsSource source) {
    final code = source.countryCode?.trim();
    if (code == null || code.isEmpty) return source.name;
    return '${source.name} - ${countryName(code)}';
  }

  String formatSpeed(double rate) {
    final raw = rate.toStringAsFixed(2);
    return '${languageCode == 'en' ? raw : raw.replaceAll('.', ',')}×';
  }

  String greeting(DateTime now) {
    if (now.hour < 12) return t('greeting_morning');
    if (now.hour < 20) return t('greeting_afternoon');
    return t('greeting_evening');
  }

  String relativeTime(DateTime date, {DateTime? now}) {
    final difference = (now ?? DateTime.now()).difference(date);
    if (difference.inMinutes < 1) return t('relative_now');
    if (difference.inMinutes < 60) {
      return t('relative_minutes', {'minutes': '${difference.inMinutes}'});
    }
    if (difference.inHours < 24) {
      return t('relative_hours', {'hours': '${difference.inHours}'});
    }
    if (difference.inDays == 1) return t('relative_yesterday');
    return t('relative_days', {'days': '${difference.inDays}'});
  }

  static const Map<String, List<String>> _weekdays = {
    'pt': [
      'segunda-feira',
      'terça-feira',
      'quarta-feira',
      'quinta-feira',
      'sexta-feira',
      'sábado',
      'domingo',
    ],
    'en': [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ],
    'fr': [
      'lundi',
      'mardi',
      'mercredi',
      'jeudi',
      'vendredi',
      'samedi',
      'dimanche',
    ],
    'es': [
      'lunes',
      'martes',
      'miércoles',
      'jueves',
      'viernes',
      'sábado',
      'domingo',
    ],
    'de': [
      'Montag',
      'Dienstag',
      'Mittwoch',
      'Donnerstag',
      'Freitag',
      'Samstag',
      'Sonntag',
    ],
    'lb': [
      'Méindeg',
      'Dënschdeg',
      'Mettwoch',
      'Donneschdeg',
      'Freideg',
      'Samschdeg',
      'Sonndeg',
    ],
  };

  static const Map<String, List<String>> _months = {
    'pt': [
      'janeiro',
      'fevereiro',
      'março',
      'abril',
      'maio',
      'junho',
      'julho',
      'agosto',
      'setembro',
      'outubro',
      'novembro',
      'dezembro',
    ],
    'en': [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ],
    'fr': [
      'janvier',
      'février',
      'mars',
      'avril',
      'mai',
      'juin',
      'juillet',
      'août',
      'septembre',
      'octobre',
      'novembre',
      'décembre',
    ],
    'es': [
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre',
    ],
    'de': [
      'Januar',
      'Februar',
      'März',
      'April',
      'Mai',
      'Juni',
      'Juli',
      'August',
      'September',
      'Oktober',
      'November',
      'Dezember',
    ],
    'lb': [
      'Januar',
      'Februar',
      'Mäerz',
      'Abrëll',
      'Mee',
      'Juni',
      'Juli',
      'August',
      'September',
      'Oktober',
      'November',
      'Dezember',
    ],
  };

  String longDate(DateTime date) {
    final weekdays = _weekdays[languageCode] ?? _weekdays['en']!;
    final months = _months[languageCode] ?? _months['en']!;
    final weekday = weekdays[date.weekday - 1];
    final month = months[date.month - 1];
    switch (languageCode) {
      case 'pt':
      case 'es':
        return '$weekday, ${date.day} de $month';
      case 'fr':
        return '$weekday ${date.day} $month';
      case 'de':
      case 'lb':
        return '$weekday, ${date.day}. $month';
      default:
        return '$weekday, ${date.day} $month';
    }
  }

  String shortWeekday(DateTime date) {
    final weekdays = _weekdays[languageCode] ?? _weekdays['en']!;
    final name = weekdays[date.weekday - 1];
    final short = name.length > 3 ? name.substring(0, 3) : name;
    return '${short[0].toUpperCase()}${short.substring(1)}';
  }
}

extension FarolStringsContext on BuildContext {
  FarolStrings get l10n => FarolStrings.of(this);
}
