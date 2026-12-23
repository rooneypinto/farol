import '../domain/models.dart';

/// Portuguese labels and dates. Kept dependency-free so the demo stays small.
class Labels {
  const Labels._();

  static const _weekdays = [
    'segunda-feira',
    'terça-feira',
    'quarta-feira',
    'quinta-feira',
    'sexta-feira',
    'sábado',
    'domingo',
  ];

  static const _months = [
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
  ];

  static String longDate(DateTime date) {
    final weekday = _weekdays[date.weekday - 1];
    final month = _months[date.month - 1];
    return '$weekday, ${date.day} de $month';
  }

  static String greeting(DateTime now) {
    if (now.hour < 12) return 'Bom dia';
    if (now.hour < 20) return 'Boa tarde';
    return 'Boa noite';
  }

  static String relativeTime(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final difference = reference.difference(date);
    if (difference.inMinutes < 1) return 'agora';
    if (difference.inMinutes < 60) return 'há ${difference.inMinutes} min';
    if (difference.inHours < 24) return 'há ${difference.inHours} h';
    if (difference.inDays == 1) return 'ontem';
    return 'há ${difference.inDays} dias';
  }

  static String risk(RiskLevel level) => switch (level) {
    RiskLevel.low => 'Risco baixo',
    RiskLevel.uncertain => 'Incerto',
    RiskLevel.high => 'Risco elevado',
    RiskLevel.unassessed => 'Não avaliado',
  };

  static String status(FactCheckStatus status) => switch (status) {
    FactCheckStatus.verified => 'Factos corroborados',
    FactCheckStatus.unverified => 'Sem verificação independente',
    FactCheckStatus.disputed => 'Contestado por fact-checkers',
    FactCheckStatus.opinion => 'Opinião',
  };

  static String readTime(int minutes) => '$minutes min de leitura';
}
