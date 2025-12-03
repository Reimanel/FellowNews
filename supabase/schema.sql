-- =============================================================================
-- FellowNews Database Schema
-- PostgreSQL schema for Supabase backend
-- =============================================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =============================================================================
-- CATEGORIES TABLE
-- Content silos for SEO and monetization strategy
-- =============================================================================
CREATE TABLE categories (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  name TEXT NOT NULL,
  slug TEXT UNIQUE NOT NULL,
  description TEXT,
  cpc_level TEXT CHECK (cpc_level IN ('low', 'medium', 'high', 'premium')) DEFAULT 'medium',
  meta_description TEXT,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Index for fast slug lookups
CREATE INDEX idx_categories_slug ON categories(slug);
CREATE INDEX idx_categories_active ON categories(is_active);

-- =============================================================================
-- POSTS TABLE
-- Main content repository
-- =============================================================================
CREATE TABLE posts (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  title TEXT NOT NULL,
  slug TEXT UNIQUE NOT NULL,
  content TEXT NOT NULL,
  excerpt TEXT,
  category_id BIGINT REFERENCES categories(id) ON DELETE SET NULL,
  author TEXT DEFAULT 'Editorial Team',
  featured_image TEXT, -- URL to Supabase Storage or external CDN
  published_at TIMESTAMPTZ DEFAULT NOW(),
  status TEXT CHECK (status IN ('draft', 'published', 'archived')) DEFAULT 'draft',
  
  -- SEO Fields
  meta_description TEXT,
  meta_keywords TEXT[],
  focus_keyword TEXT,
  canonical_url TEXT,
  
  -- Source tracking (for RSS aggregation)
  source_url TEXT,
  source_name TEXT,
  is_automated BOOLEAN DEFAULT FALSE,
  
  -- Engagement metrics
  view_count INTEGER DEFAULT 0,
  share_count INTEGER DEFAULT 0,
  
  -- Language support
  language TEXT DEFAULT 'en' CHECK (language IN ('en', 'hi', 'pt')),
  
  -- Timestamps
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for performance
CREATE INDEX idx_posts_category ON posts(category_id);
CREATE INDEX idx_posts_status ON posts(status);
CREATE INDEX idx_posts_published ON posts(published_at DESC);
CREATE INDEX idx_posts_slug ON posts(slug);
CREATE INDEX idx_posts_language ON posts(language);

-- Full-text search index
CREATE INDEX idx_posts_search ON posts USING GIN(to_tsvector('english', title || ' ' || content));

-- =============================================================================
-- REDIRECTS TABLE
-- Manage 301 redirects for expired domain authority recovery
-- =============================================================================
CREATE TABLE redirects (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  old_url TEXT NOT NULL UNIQUE,
  new_url TEXT NOT NULL,
  status_code INTEGER DEFAULT 301 CHECK (status_code IN (301, 302)),
  is_active BOOLEAN DEFAULT TRUE,
  hit_count INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_redirects_old_url ON redirects(old_url);
CREATE INDEX idx_redirects_active ON redirects(is_active);

-- =============================================================================
-- RSS_FEEDS TABLE
-- Configuration for automated content aggregation
-- =============================================================================
CREATE TABLE rss_feeds (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  name TEXT NOT NULL,
  url TEXT NOT NULL UNIQUE,
  category_id BIGINT REFERENCES categories(id) ON DELETE CASCADE,
  is_active BOOLEAN DEFAULT TRUE,
  fetch_frequency_hours INTEGER DEFAULT 6,
  last_fetched_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_rss_feeds_active ON rss_feeds(is_active);

-- =============================================================================
-- ANALYTICS TABLE
-- Basic page view tracking (lighter than Google Analytics)
-- =============================================================================
CREATE TABLE analytics (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  post_id BIGINT REFERENCES posts(id) ON DELETE CASCADE,
  event_type TEXT CHECK (event_type IN ('view', 'share', 'click')) DEFAULT 'view',
  user_agent TEXT,
  ip_address INET,
  referrer TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_analytics_post ON analytics(post_id);
CREATE INDEX idx_analytics_date ON analytics(created_at DESC);

-- =============================================================================
-- FUNCTIONS
-- =============================================================================

-- Update updated_at timestamp automatically
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply trigger to posts
CREATE TRIGGER update_posts_updated_at
    BEFORE UPDATE ON posts
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Apply trigger to categories
CREATE TRIGGER update_categories_updated_at
    BEFORE UPDATE ON categories
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Increment view count function
CREATE OR REPLACE FUNCTION increment_view_count(post_id_param BIGINT)
RETURNS VOID AS $$
BEGIN
    UPDATE posts
    SET view_count = view_count + 1
    WHERE id = post_id_param;
END;
$$ LANGUAGE plpgsql;

-- =============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- Public read access, authenticated write access
-- =============================================================================

-- Enable RLS
ALTER TABLE posts ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;

-- Public can read published posts
CREATE POLICY "Public can read published posts"
    ON posts FOR SELECT
    USING (status = 'published');

-- Authenticated users can insert/update/delete
CREATE POLICY "Authenticated users can manage posts"
    ON posts FOR ALL
    USING (auth.role() = 'authenticated');

-- Public can read active categories
CREATE POLICY "Public can read categories"
    ON categories FOR SELECT
    USING (is_active = TRUE);

-- =============================================================================
-- MATERIALIZED VIEW FOR HOMEPAGE
-- Pre-aggregated data for fast loading
-- =============================================================================
CREATE MATERIALIZED VIEW homepage_posts AS
SELECT 
    p.id,
    p.title,
    p.slug,
    p.excerpt,
    p.featured_image,
    p.published_at,
    p.view_count,
    c.name AS category_name,
    c.slug AS category_slug
FROM posts p
JOIN categories c ON p.category_id = c.id
WHERE p.status = 'published'
ORDER BY p.published_at DESC
LIMIT 50;

-- Create index on materialized view
CREATE UNIQUE INDEX idx_homepage_posts_id ON homepage_posts(id);

-- Refresh function (call this after bulk inserts)
CREATE OR REPLACE FUNCTION refresh_homepage_posts()
RETURNS VOID AS $$
BEGIN
    REFRESH MATERIALIZED VIEW CONCURRENTLY homepage_posts;
END;
$$ LANGUAGE plpgsql;

-- =============================================================================
-- COMMENTS
-- =============================================================================
COMMENT ON TABLE posts IS 'Main content repository with SEO optimization fields';
COMMENT ON TABLE categories IS 'Content silos mapped to CPC strategy';
COMMENT ON TABLE redirects IS '301 redirects for expired domain authority recovery';
COMMENT ON TABLE rss_feeds IS 'RSS feed sources for automated aggregation';
COMMENT ON COLUMN posts.cpc_level IS 'Expected CPC range for ad placement optimization';
