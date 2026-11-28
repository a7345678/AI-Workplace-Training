import '../models/assessment.dart';
import '../models/session.dart';

/// Assessment module — runs only after dialogue ends.
abstract class AssessmentService {
  Future<DebriefReport> evaluate(PracticeSession session, {required String engineMode});
}
