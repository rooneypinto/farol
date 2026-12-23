import 'models.dart';

/// One fetched briefing plus a flag that tells the UI whether it is bundled
/// demo content or real data from an API.
class BriefingSnapshot {
  const BriefingSnapshot({required this.stories, required this.isDemo});

  final List<Story> stories;
  final bool isDemo;
}

/// Source of the stories shown in the daily briefing.
///
/// The demo implementation returns clearly labelled sample data. A future
/// production implementation will call the Farol API instead.
abstract interface class BriefingRepository {
  Future<BriefingSnapshot> fetchToday(String languageCode);
}
