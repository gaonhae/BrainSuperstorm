abstract class LinkRepository {
  Future<void> linkIdea(String sourceIdeaId, String targetIdeaId);
  Future<void> unlinkIdea(String sourceIdeaId, String targetIdeaId);
}
