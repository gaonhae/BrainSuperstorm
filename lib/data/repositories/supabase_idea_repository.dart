import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:brain_superstorm/core/constants/app_constants.dart';
import 'package:brain_superstorm/data/repositories/idea_repository.dart';
import 'package:brain_superstorm/features/home/models/submission_result.dart';
import 'package:brain_superstorm/models/idea.dart';
import 'package:brain_superstorm/models/match_result.dart';

class SupabaseIdeaRepository implements IdeaRepository {
  final SupabaseClient _client;

  SupabaseIdeaRepository(this._client);

  @override
  Future<SubmissionResult> submitIdea(
    String text,
    String userId,
    String userIp,
  ) async {
    final FunctionResponse response = await _invokeWithRetry(
      'process-idea',
      body: {
        'text': text,
        'user_id': userId,
        'user_ip': userIp,
      },
      userId: userId,
    );

    final Map<String, dynamic> data = _parseResponse(response);

    if (data['error'] != null) {
      throw Exception(data['error'] as String);
    }

    return SubmissionResult.fromJson(data);
  }

  @override
  Future<List<MatchResult>> searchSimilar(
    String ideaId,
    String userId,
  ) async {
    final FunctionResponse response = await _invokeWithRetry(
      'search-similar',
      body: {
        'idea_id': ideaId,
        'user_id': userId,
      },
      userId: userId,
    );

    final Map<String, dynamic> data = _parseResponse(response);

    if (data['error'] != null) {
      throw Exception(data['error'] as String);
    }

    final List<dynamic> matchesJson = data['matches'] as List<dynamic>;
    return matchesJson
        .map((dynamic e) => MatchResult.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<Idea>> getUserIdeas(
    String userId, {
    int limit = AppConstants.kPageSize,
    int offset = 0,
  }) async {
    final List<dynamic> response = await _client
        .from('ideas')
        .select('id, user_id, content, created_at, language_code')
        .eq('user_id', userId)
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);

    return response
        .map((dynamic e) => Idea.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> softDeleteIdea(String ideaId, String userId) async {
    await _client
        .from('ideas')
        .update({'deleted_at': DateTime.now().toIso8601String()})
        .eq('id', ideaId)
        .eq('user_id', userId);
  }

  Future<FunctionResponse> _invokeWithRetry(
    String functionName, {
    required Map<String, dynamic> body,
    required String userId,
  }) async {
    Exception? lastError;

    for (int attempt = 0; attempt < AppConstants.kMaxRetries; attempt++) {
      try {
        final FunctionResponse response = await _client.functions
            .invoke(
              functionName,
              body: body,
              headers: {'x-user-id': userId},
            )
            .timeout(
              const Duration(seconds: AppConstants.kApiTimeout),
            );
        return response;
      } on Exception catch (e) {
        lastError = e;
        if (attempt < AppConstants.kMaxRetries - 1) {
          await Future<void>.delayed(
            Duration(milliseconds: 500 * (attempt + 1)),
          );
        }
      }
    }

    throw lastError ?? Exception('Unknown error after retries');
  }

  Map<String, dynamic> _parseResponse(FunctionResponse response) {
    final dynamic data = response.data;
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is String) {
      return json.decode(data) as Map<String, dynamic>;
    }
    throw Exception('Unexpected response format');
  }
}
