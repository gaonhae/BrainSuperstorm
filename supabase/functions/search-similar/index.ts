import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { corsHeaders } from "../_shared/cors.ts";
import {
  searchSimilarIdeas,
  getSupabaseAdmin,
} from "../_shared/similarity_search.ts";

serve(async (req: Request) => {
  // Handle CORS preflight
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const { idea_id, user_id } = await req.json();

    // Validate input
    if (!idea_id) {
      return new Response(
        JSON.stringify({ error: "idea_id is required." }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    if (!user_id) {
      return new Response(
        JSON.stringify({ error: "user_id is required." }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    const supabase = getSupabaseAdmin();

    // Fetch the idea's embedding from DB
    const { data: idea, error: fetchError } = await supabase
      .from("ideas")
      .select("id, embedding")
      .eq("id", idea_id)
      .is("deleted_at", null)
      .single();

    if (fetchError || !idea) {
      return new Response(
        JSON.stringify({ error: "Idea not found." }),
        {
          status: 404,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    if (!idea.embedding) {
      return new Response(
        JSON.stringify({ error: "Idea has no embedding." }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    // Parse embedding (stored as string or array)
    const embedding: number[] =
      typeof idea.embedding === "string"
        ? JSON.parse(idea.embedding)
        : idea.embedding;

    // Search for similar ideas
    const matches = await searchSimilarIdeas({
      supabaseClient: supabase,
      embedding,
      excludeIdeaId: idea_id,
      userId: user_id,
    });

    return new Response(
      JSON.stringify({
        matches,
        error: null,
      }),
      {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  } catch (err) {
    const message = err instanceof Error ? err.message : "Unknown error";
    return new Response(
      JSON.stringify({ error: message }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  }
});
