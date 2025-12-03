-- =============================================================================
-- FellowNews Seed Data
-- Initial categories and RSS feeds based on thenewsfellow.com strategy
-- =============================================================================

-- =============================================================================
-- CATEGORIES
-- Organized by CPC potential and content strategy
-- =============================================================================

INSERT INTO categories (name, slug, description, cpc_level, meta_description) VALUES
-- HIGH CPC CATEGORIES (Manual Editorial Focus)
('Legal News', 'legal', 'Breaking legal news, court rulings, and attorney updates', 'premium', 'Latest legal news, supreme court decisions, and attorney general updates from around the world'),
('Technology', 'tech', 'AI, startups, gadgets, and innovation', 'high', 'Breaking tech news, AI developments, startup funding, and gadget reviews'),
('Business', 'business', 'Finance, markets, and entrepreneurship', 'high', 'Business news, stock market updates, and entrepreneurship insights'),

-- MEDIUM CPC CATEGORIES (Hybrid Strategy)
('India News', 'india', 'Indian politics, Bollywood, and regional news', 'medium', 'Latest news from India including politics, entertainment, and regional updates'),
('Health', 'health', 'Medical research, wellness, and healthcare', 'medium', 'Health news, medical breakthroughs, and wellness tips'),

-- LOW CPC CATEGORIES (Volume/Automated)
('World News', 'world', 'International breaking news and global events', 'low', 'Breaking world news and international coverage from trusted sources'),
('Entertainment', 'entertainment', 'Movies, music, and celebrity news', 'low', 'Entertainment news, movie reviews, and celebrity updates'),
('Sports', 'sports', 'Global sports coverage and analysis', 'low', 'Sports news, scores, and analysis from around the world');

-- =============================================================================
-- RSS FEEDS
-- Curated sources for automated content aggregation
-- =============================================================================

INSERT INTO rss_feeds (name, url, category_id, fetch_frequency_hours) VALUES
-- World News (High volume, low CPC)
('BBC World News', 'http://feeds.bbci.co.uk/news/world/rss.xml', 
  (SELECT id FROM categories WHERE slug = 'world'), 6),
('CNN World', 'http://rss.cnn.com/rss/edition_world.rss', 
  (SELECT id FROM categories WHERE slug = 'world'), 6),
('Reuters World', 'https://www.reutersagency.com/feed/?taxonomy=best-topics&post_type=best', 
  (SELECT id FROM categories WHERE slug = 'world'), 6),

-- Technology (High CPC)
('TechCrunch', 'https://techcrunch.com/feed/', 
  (SELECT id FROM categories WHERE slug = 'tech'), 4),
('The Verge', 'https://www.theverge.com/rss/index.xml', 
  (SELECT id FROM categories WHERE slug = 'tech'), 4),
('Ars Technica', 'http://feeds.arstechnica.com/arstechnica/index', 
  (SELECT id FROM categories WHERE slug = 'tech'), 6),

-- Business (High CPC)
('Forbes Business', 'https://www.forbes.com/business/feed/', 
  (SELECT id FROM categories WHERE slug = 'business'), 6),
('Bloomberg', 'https://www.bloomberg.com/feed/podcast/business-news.xml', 
  (SELECT id FROM categories WHERE slug = 'business'), 4),

-- Entertainment (Low CPC, high volume)
('Entertainment Weekly', 'https://ew.com/feed/', 
  (SELECT id FROM categories WHERE slug = 'entertainment'), 6),
('Variety', 'https://variety.com/feed/', 
  (SELECT id FROM categories WHERE slug = 'entertainment'), 6),

-- Sports (Low CPC)
('ESPN', 'https://www.espn.com/espn/rss/news', 
  (SELECT id FROM categories WHERE slug = 'sports'), 6);

-- =============================================================================
-- SAMPLE REDIRECTS
-- Examples based on Wayback Machine analysis
-- =============================================================================

INSERT INTO redirects (old_url, new_url, status_code) VALUES
-- Legal articles (high backlink pages)
('/10-best-law-schools-that-should-be-on-your-radar', '/legal/best-law-schools-2025', 301),
('/13-attorneys-general-sue-biden-administration-on-coronavirus-relief-tax-rules', '/legal/attorney-general-coronavirus-lawsuit', 301),
('/1-4-billion-mastercard-class-motion-following-historic-supreme-court-docket-ruling', '/legal/mastercard-class-action-supreme-court', 301),

-- Bollywood/Entertainment (volume pages)
('/dilbar-song-becomes-1st-hindi-song-20-million-views', '/entertainment/dilbar-song-milestone', 301),
('/tiger-shroff-going-to-start-baaghi-3', '/entertainment/tiger-shroff-baaghi-3', 301),

-- Health/Lifestyle
('/25-reasons-why-eating-healthy-is-important', '/health/benefits-of-healthy-eating', 301),
('/10-vital-reasons-why-physical-activity', '/health/importance-of-physical-activity', 301);

-- =============================================================================
-- SAMPLE POSTS
-- Template posts for testing
-- =============================================================================

INSERT INTO posts (
  title, 
  slug, 
  content, 
  excerpt, 
  category_id, 
  status, 
  meta_description,
  focus_keyword,
  language
) VALUES
(
  'Supreme Court Rules on Historic Class Action Case',
  'supreme-court-class-action-ruling-2025',
  '<p>In a landmark decision, the Supreme Court ruled today on a major class action lawsuit...</p>',
  'Supreme Court delivers historic ruling on class action lawsuit affecting millions of consumers',
  (SELECT id FROM categories WHERE slug = 'legal'),
  'published',
  'Supreme Court class action ruling 2025 - Full analysis and implications',
  'supreme court ruling',
  'en'
),
(
  'AI Startup Raises $100M in Series B Funding',
  'ai-startup-funding-series-b',
  '<p>Tech startup announces massive Series B round led by venture capital firms...</p>',
  'AI company secures $100M Series B funding to expand machine learning platform',
  (SELECT id FROM categories WHERE slug = 'tech'),
  'published',
  'AI startup funding news - $100M Series B round details and investors',
  'ai startup funding',
  'en'
);

-- =============================================================================
-- ANALYTICS SETUP
-- Create initial tracking entry
-- =============================================================================

-- Sample analytics data (for testing dashboards)
INSERT INTO analytics (post_id, event_type, created_at)
SELECT 
  id,
  'view',
  NOW() - (random() * interval '7 days')
FROM posts
WHERE status = 'published';

-- =============================================================================
-- COMPLETION MESSAGE
-- =============================================================================
DO $$
BEGIN
  RAISE NOTICE '✅ FellowNews database initialized successfully!';
  RAISE NOTICE '📊 Categories created: %', (SELECT COUNT(*) FROM categories);
  RAISE NOTICE '📡 RSS feeds configured: %', (SELECT COUNT(*) FROM rss_feeds);
  RAISE NOTICE '🔀 Redirects set up: %', (SELECT COUNT(*) FROM redirects);
  RAISE NOTICE '📰 Sample posts: %', (SELECT COUNT(*) FROM posts);
END $$;
