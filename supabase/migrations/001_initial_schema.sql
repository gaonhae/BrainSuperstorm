-- Enable pgvector extension
CREATE EXTENSION IF NOT EXISTS vector;

-- Ideas table
CREATE TABLE ideas (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id TEXT NOT NULL,
  content TEXT NOT NULL,
  embedding vector(1536),
  created_at TIMESTAMPTZ DEFAULT now(),
  user_ip TEXT,
  language_code TEXT,
  deleted_at TIMESTAMPTZ
);

CREATE INDEX idx_ideas_user_id ON ideas(user_id);
CREATE INDEX idx_ideas_embedding ON ideas
  USING ivfflat (embedding vector_cosine_ops) WITH (lists = 100);

-- Idea links table (junction table)
CREATE TABLE idea_links (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  source_idea_id UUID REFERENCES ideas(id) NOT NULL,
  target_idea_id UUID REFERENCES ideas(id) NOT NULL,
  created_at TIMESTAMPTZ DEFAULT now(),
  UNIQUE(source_idea_id, target_idea_id)
);

-- RLS policies
ALTER TABLE ideas ENABLE ROW LEVEL SECURITY;

-- Anyone can read non-deleted ideas (for matching)
CREATE POLICY "ideas_select" ON ideas
  FOR SELECT USING (deleted_at IS NULL);

-- Anyone can insert ideas
CREATE POLICY "ideas_insert" ON ideas
  FOR INSERT WITH CHECK (true);

-- Users can soft-delete their own ideas
CREATE POLICY "ideas_update" ON ideas
  FOR UPDATE USING (
    user_id = current_setting('request.headers', true)::json->>'x-user-id'
  );

ALTER TABLE idea_links ENABLE ROW LEVEL SECURITY;

CREATE POLICY "links_select" ON idea_links
  FOR SELECT USING (true);

CREATE POLICY "links_insert" ON idea_links
  FOR INSERT WITH CHECK (true);

CREATE POLICY "links_delete" ON idea_links
  FOR DELETE USING (true);
