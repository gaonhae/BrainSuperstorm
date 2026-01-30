import { createClient, SupabaseClient } from "https://esm.sh/@supabase/supabase-js@2";

interface SimilaritySearchParams {
  supabaseClient: SupabaseClient;
  embedding: number[];
  excludeIdeaId: string;
  userId: string;
  threshold?: number;
  limit?: number;
}

interface MatchResultRow {
  id: string;
  content: string;
  created_at: string;
  similarity: number;
  link_count: number;
  is_linked: boolean;
}

export async function searchSimilarIdeas({
  supabaseClient,
  embedding,
  excludeIdeaId,
  userId,
  threshold = 0.6,
  limit = 5,
}: SimilaritySearchParams): Promise<MatchResultRow[]> {
  // Use raw SQL via rpc for cosine similarity search with link info
  const { data, error } = await supabaseClient.rpc("search_similar_ideas", {
    query_embedding: JSON.stringify(embedding),
    exclude_idea_id: excludeIdeaId,
    requesting_user_id: userId,
    similarity_threshold: threshold,
    match_count: limit,
  });

  if (error) {
    throw new Error(`Similarity search failed: ${error.message}`);
  }

  return (data ?? []) as MatchResultRow[];
}

export function getSupabaseAdmin(): SupabaseClient {
  return createClient(
    Deno.env.get("SUPABASE_URL") ?? "",
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? ""
  );
}
