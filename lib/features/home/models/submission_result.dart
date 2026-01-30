import 'package:brain_superstorm/models/idea.dart';
import 'package:brain_superstorm/models/match_result.dart';

class SubmissionResult {
  final Idea submittedIdea;
  final List<MatchResult> matches;

  const SubmissionResult({
    required this.submittedIdea,
    required this.matches,
  });

  factory SubmissionResult.fromJson(Map<String, dynamic> json) {
    return SubmissionResult(
      submittedIdea: Idea.fromJson(json['idea'] as Map<String, dynamic>),
      matches: (json['matches'] as List<dynamic>)
          .map((dynamic e) => MatchResult.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  SubmissionResult copyWith({
    Idea? submittedIdea,
    List<MatchResult>? matches,
  }) {
    return SubmissionResult(
      submittedIdea: submittedIdea ?? this.submittedIdea,
      matches: matches ?? this.matches,
    );
  }
}
