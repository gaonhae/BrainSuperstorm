import 'package:brain_superstorm/features/home/models/submission_result.dart';
import 'package:brain_superstorm/models/idea.dart';
import 'package:brain_superstorm/models/match_result.dart';

abstract class IdeaRepository {
  Future<SubmissionResult> submitIdea(
    String text,
    String userId,
    String userIp,
  );

  Future<List<MatchResult>> searchSimilar(String ideaId, String userId);

  Future<List<Idea>> getUserIdeas(String userId, {int limit, int offset});

  Future<void> softDeleteIdea(String ideaId, String userId);
}
