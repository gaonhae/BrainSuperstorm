import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:brain_superstorm/data/repositories/link_repository.dart';

class SupabaseLinkRepository implements LinkRepository {
  final SupabaseClient _client;

  SupabaseLinkRepository(this._client);

  @override
  Future<void> linkIdea(String sourceIdeaId, String targetIdeaId) async {
    await _client.from('idea_links').insert({
      'source_idea_id': sourceIdeaId,
      'target_idea_id': targetIdeaId,
    });
  }

  @override
  Future<void> unlinkIdea(String sourceIdeaId, String targetIdeaId) async {
    await _client
        .from('idea_links')
        .delete()
        .eq('source_idea_id', sourceIdeaId)
        .eq('target_idea_id', targetIdeaId);
  }
}
