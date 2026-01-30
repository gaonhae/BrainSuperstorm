-- Function for similarity search with link status and link count
CREATE OR REPLACE FUNCTION search_similar_ideas(
  query_embedding TEXT,
  exclude_idea_id UUID,
  requesting_user_id TEXT,
  similarity_threshold FLOAT DEFAULT 0.6,
  match_count INT DEFAULT 5
)
RETURNS TABLE (
  id UUID,
  content TEXT,
  created_at TIMESTAMPTZ,
  similarity FLOAT,
  link_count BIGINT,
  is_linked BOOLEAN
)
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT
    i.id,
    i.content,
    i.created_at,
    1 - (i.embedding <=> query_embedding::vector) AS similarity,
    COALESCE(lc.cnt, 0) AS link_count,
    EXISTS (
      SELECT 1 FROM idea_links il
      WHERE il.source_idea_id = exclude_idea_id
        AND il.target_idea_id = i.id
    ) AS is_linked
  FROM ideas i
  LEFT JOIN (
    SELECT target_idea_id, COUNT(*) AS cnt
    FROM idea_links
    GROUP BY target_idea_id
  ) lc ON lc.target_idea_id = i.id
  WHERE i.id != exclude_idea_id
    AND i.deleted_at IS NULL
    AND i.embedding IS NOT NULL
    AND 1 - (i.embedding <=> query_embedding::vector) >= similarity_threshold
  ORDER BY similarity DESC
  LIMIT match_count;
END;
$$;