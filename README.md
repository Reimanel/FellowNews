# 📰 FellowNews - Modern News Portal

> **SEO-optimized news aggregation platform powered by Supabase + Next.js**  
> Designed for thenewsfellow.com - Built to monetize with AdSense & affiliate marketing

---

## 🎯 Project Overview

**FellowNews** is a hybrid content strategy news portal that combines:
- ⚙️ **Automated RSS aggregation** for volume content (world news, entertainment)
- ✍️ **Manual editorial curation** for high-CPC niches (legal, tech)
- 🌍 **Multilingual support** (English + Hindi) to capture international markets

### Key Features
- ⚡ **Next.js 14** with App Router + Server Components
- 📦 **Supabase** for backend (PostgreSQL + Auth + Storage)
- 🔍 **SEO-first architecture** (Schema.org, OpenGraph, Sitemap)
- 🤖 **Automated publishing** via GitHub Actions cron jobs
- 📊 **AdSense-ready** ad placement system
- 🔄 **301 redirect management** for expired domain authority recovery

---

## 🛠️ Tech Stack

```
Frontend:  Next.js 14 (TypeScript) + Tailwind CSS
Backend:   Supabase (PostgreSQL + PostgREST API)
Deploy:    Vercel (automatic CI/CD)
CMS:       Custom admin panel (Supabase Auth)
Automation: Python 3.11 + GitHub Actions
```

---

## 📁 Project Structure

```
FellowNews/
├── app/                    # Next.js App Router
│   ├── [category]/         # Dynamic category pages
│   ├── [category]/[slug]/  # Individual article pages
│   ├── api/                # API routes (webhooks, RSS)
│   └── layout.tsx          # Root layout with SEO
├── components/
│   ├── AdUnit.tsx          # AdSense integration
│   ├── SEOHead.tsx         # Dynamic meta tags
│   └── ArticleCard.tsx     # Reusable post component
├── lib/
│   ├── supabase.ts         # Supabase client config
│   └── rss-parser.ts       # RSS feed utilities
├── supabase/
│   ├── schema.sql          # Database schema
│   └── seed.sql            # Initial categories data
├── scripts/
│   ├── aggregator.py       # RSS to Supabase automation
│   └── redirect-audit.py   # Wayback Machine scanner
├── .github/
│   └── workflows/
│       └── publish-news.yml    # Cron job for RSS
└── docs/
    ├── MONETIZATION.md     # AdSense strategy
    └── SEO-GUIDE.md        # SEO best practices
```

---

## 🚀 Quick Start

### 1. Clone & Install
```bash
git clone https://github.com/Reimanel/FellowNews.git
cd FellowNews
npm install
```

### 2. Setup Supabase
```bash
# Create a new project at https://supabase.com
# Copy .env.example to .env.local and add your credentials:
NEXT_PUBLIC_SUPABASE_URL=your_project_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_anon_key
SUPABASE_SERVICE_KEY=your_service_key
```

### 3. Initialize Database
```bash
# Run the schema creation:
psql -h your_db_host -U postgres -d postgres -f supabase/schema.sql
psql -h your_db_host -U postgres -d postgres -f supabase/seed.sql
```

### 4. Run Development Server
```bash
npm run dev
# Open http://localhost:3000
```

---

## 🤖 Automated RSS Aggregation

### Manual Test
```bash
python3 scripts/aggregator.py
```

### Production (GitHub Actions)
The workflow `.github/workflows/publish-news.yml` runs every 6 hours automatically.

---

## 📊 SEO Strategy

### Content Silos
| Category | Focus | CPC | Strategy |
|----------|-------|-----|----------|
| **Legal** | Attorney news, court rulings | $8-15 | Manual editorial |
| **Tech** | AI, startups, gadgets | $4-8 | Hybrid (RSS + analysis) |
| **World** | Breaking news | $0.10-0.50 | 100% automated |
| **India** | Bollywood, politics | $0.50-2 | Hybrid (Hindi + English) |

### On-Page SEO
- ✅ Schema.org NewsArticle markup
- ✅ OpenGraph + Twitter Cards
- ✅ Canonical URLs
- ✅ Image optimization (Next.js Image)
- ✅ Core Web Vitals optimized

---

## 💰 Monetization

### Phase 1 (Months 1-3)
- Google AdSense approval
- 3 ad units per page (header, in-content, sidebar)
- Target: $300-600/month at 10k visits

### Phase 2 (Months 4-6)
- Ezoic migration (higher RPM)
- Affiliate links for legal services/tech products
- Target: $1,200-2,000/month at 30k visits

---

## 🔧 Environment Variables

```env
# Supabase
NEXT_PUBLIC_SUPABASE_URL=https://xxxxx.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJhbG...
SUPABASE_SERVICE_KEY=eyJhbG...  # For server-side operations

# Google AdSense
NEXT_PUBLIC_ADSENSE_CLIENT_ID=ca-pub-XXXXXXXX

# Analytics (optional)
NEXT_PUBLIC_GA_MEASUREMENT_ID=G-XXXXXXXXXX
```

---

## 📝 License

MIT License - Free to use and modify

---

## 👤 Author

**Marlon Romanelli** ([@Reimanel](https://github.com/Reimanel))  
Built with expertise from managing high-traffic Supabase applications.

---

## 🔗 Related Projects

- [Antigravity](https://github.com/Reimanel/antigravity) - Your main development environment
- [TheNewsFellow.com](https://thenewsfellow.com) - Production domain

---

**⭐ If this project helps you, consider giving it a star!**
