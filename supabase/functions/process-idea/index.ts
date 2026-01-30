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
    const { text, user_id, user_ip } = await req.json();

    // Validate input
    if (!text || typeof text !== "string" || text.trim().length === 0) {
      return new Response(
        JSON.stringify({ error: "Text is required and must be non-empty." }),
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

    // Detect language using simple heuristic
    const languageCode = detectLanguage(text);

    // Generate embedding via OpenAI
    const openaiApiKey = Deno.env.get("OPENAI_API_KEY");
    if (!openaiApiKey) {
      throw new Error("OPENAI_API_KEY is not configured.");
    }

    const embeddingResponse = await fetch(
      "https://api.openai.com/v1/embeddings",
      {
        method: "POST",
        headers: {
          Authorization: `Bearer ${openaiApiKey}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          input: text,
          model: "text-embedding-3-small",
        }),
      }
    );

    if (!embeddingResponse.ok) {
      const errBody = await embeddingResponse.text();
      throw new Error(`OpenAI API error: ${embeddingResponse.status} ${errBody}`);
    }

    const embeddingData = await embeddingResponse.json();
    const embedding: number[] = embeddingData.data[0].embedding;

    // Insert idea into database
    const supabase = getSupabaseAdmin();

    const { data: insertedIdea, error: insertError } = await supabase
      .from("ideas")
      .insert({
        user_id,
        content: text,
        embedding: JSON.stringify(embedding),
        user_ip: user_ip ?? null,
        language_code: languageCode,
      })
      .select("id, user_id, content, created_at, language_code")
      .single();

    if (insertError) {
      throw new Error(`Failed to insert idea: ${insertError.message}`);
    }

    // Search for similar ideas (excluding just-inserted)
    const matches = await searchSimilarIdeas({
      supabaseClient: supabase,
      embedding,
      excludeIdeaId: insertedIdea.id,
      userId: user_id,
    });

    return new Response(
      JSON.stringify({
        idea: insertedIdea,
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

function detectLanguage(text: string): string {
  // Simple heuristic: check for Korean characters (Hangul)
  const koreanRegex = /[\uAC00-\uD7AF\u1100-\u11FF\u3130-\u318F]/;
  if (koreanRegex.test(text)) {
    return "ko";
  }
  return "en";
}
