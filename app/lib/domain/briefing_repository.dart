import 'models.dart';

/// Source of the stories shown in the daily briefing.
///
/// The demo implementation returns clearly labelled sample data. A future
/// production implementation will call the Farol API instead.
abstract interface class BriefingRepository {
  Future<List<Story>> fetchToday();
}
