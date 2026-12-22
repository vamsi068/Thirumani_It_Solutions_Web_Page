-- ============================================================================
-- THIRUMANI IT SOLUTIONS — Complete Supabase Backend Schema & Seed Data
-- Run this entire script ONCE in your Supabase Dashboard -> SQL Editor
-- Project URL: https://yheckfsxhcdnwoaraqoi.supabase.co
-- ============================================================================

-- 1. SITE SETTINGS (Shared Header, Footer, Contact Info, Modal Options)
CREATE TABLE IF NOT EXISTS public.site_settings (
  id INTEGER PRIMARY KEY,
  brand_name TEXT NOT NULL,
  brand_sub TEXT NOT NULL,
  brand_tagline TEXT NOT NULL,
  footer_description TEXT NOT NULL,
  phone_display TEXT NOT NULL,
  phone_href TEXT NOT NULL,
  landline TEXT NOT NULL,
  email_primary TEXT NOT NULL,
  email_info TEXT NOT NULL,
  email_support TEXT NOT NULL,
  address_line1 TEXT NOT NULL,
  address_line2 TEXT NOT NULL,
  working_hours TEXT NOT NULL,
  working_hours_closed TEXT NOT NULL,
  map_lat DOUBLE PRECISION NOT NULL,
  map_lng DOUBLE PRECISION NOT NULL,
  copyright_text TEXT NOT NULL,
  cta_header_label TEXT NOT NULL,
  nav_links JSONB NOT NULL DEFAULT '[]'::jsonb,
  footer_quick_links JSONB NOT NULL DEFAULT '[]'::jsonb,
  footer_service_links JSONB NOT NULL DEFAULT '[]'::jsonb,
  footer_bottom_links JSONB NOT NULL DEFAULT '[]'::jsonb,
  social_links JSONB NOT NULL DEFAULT '[]'::jsonb,
  quote_services JSONB NOT NULL DEFAULT '[]'::jsonb,
  contact_project_types JSONB NOT NULL DEFAULT '[]'::jsonb
);

-- 2. PAGE CONTENTS (Dynamic Hero, Section Headers, CTA Banners & Extra Sections)
CREATE TABLE IF NOT EXISTS public.page_contents (
  slug TEXT PRIMARY KEY,
  page_title TEXT NOT NULL,
  hero_eyebrow TEXT NOT NULL DEFAULT '',
  hero_title_parts JSONB NOT NULL DEFAULT '[]'::jsonb,
  hero_lead TEXT NOT NULL DEFAULT '',
  hero_image_url TEXT NOT NULL DEFAULT '',
  hero_primary_cta JSONB,
  hero_secondary_cta JSONB,
  hero_stats JSONB NOT NULL DEFAULT '[]'::jsonb,
  cta_banner JSONB,
  extra_data JSONB NOT NULL DEFAULT '{}'::jsonb
);

-- 3. TRUSTED BRANDS
CREATE TABLE IF NOT EXISTS public.trusted_brands (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  icon_key TEXT NOT NULL DEFAULT 'diamond',
  sort_order INTEGER NOT NULL DEFAULT 0
);

-- 4. SERVICES
CREATE TABLE IF NOT EXISTS public.services (
  id SERIAL PRIMARY KEY,
  slug TEXT UNIQUE NOT NULL,
  title TEXT NOT NULL,
  short_description TEXT NOT NULL,
  full_description TEXT NOT NULL,
  icon_key TEXT NOT NULL,
  tags JSONB NOT NULL DEFAULT '[]'::jsonb,
  features JSONB NOT NULL DEFAULT '[]'::jsonb,
  starting_price TEXT NOT NULL DEFAULT '',
  price_unit TEXT NOT NULL DEFAULT '/project',
  show_on_home BOOLEAN NOT NULL DEFAULT true,
  show_on_services BOOLEAN NOT NULL DEFAULT true,
  sort_order INTEGER NOT NULL DEFAULT 0
);

-- 5. PROCESS STEPS
CREATE TABLE IF NOT EXISTS public.process_steps (
  id SERIAL PRIMARY KEY,
  step_number TEXT NOT NULL,
  title TEXT NOT NULL,
  home_description TEXT NOT NULL,
  services_description TEXT NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0
);

-- 6. PORTFOLIO PROJECTS / CASE STUDIES
CREATE TABLE IF NOT EXISTS public.portfolio_projects (
  id SERIAL PRIMARY KEY,
  title TEXT NOT NULL,
  subtitle TEXT NOT NULL,
  description TEXT NOT NULL,
  case_study_details TEXT NOT NULL,
  category TEXT NOT NULL,
  badge_label TEXT NOT NULL,
  badge_gold BOOLEAN NOT NULL DEFAULT false,
  image_url TEXT NOT NULL,
  kpi_primary_value TEXT NOT NULL,
  kpi_primary_label TEXT NOT NULL,
  kpi_secondary_value TEXT NOT NULL,
  kpi_secondary_label TEXT NOT NULL,
  kpi_gold_highlight BOOLEAN NOT NULL DEFAULT false,
  tech_stack TEXT NOT NULL,
  impact_score INTEGER NOT NULL DEFAULT 0,
  is_home_featured BOOLEAN NOT NULL DEFAULT false,
  home_category TEXT NOT NULL DEFAULT 'websites',
  is_extra BOOLEAN NOT NULL DEFAULT false,
  sort_order INTEGER NOT NULL DEFAULT 0
);

-- 7. PRICING PLANS
CREATE TABLE IF NOT EXISTS public.pricing_plans (
  id SERIAL PRIMARY KEY,
  package_type TEXT NOT NULL, -- 'website' or 'app'
  tier_name TEXT NOT NULL,
  description TEXT NOT NULL,
  price TEXT NOT NULL,
  price_unit TEXT NOT NULL DEFAULT '/ onwards',
  submeta TEXT NOT NULL,
  value_pill TEXT NOT NULL DEFAULT '',
  badge_text TEXT NOT NULL DEFAULT '',
  is_featured BOOLEAN NOT NULL DEFAULT false,
  bonus_note TEXT NOT NULL DEFAULT '',
  footer_note TEXT NOT NULL DEFAULT '',
  cta_label TEXT NOT NULL,
  quote_preset TEXT NOT NULL,
  icon_key TEXT NOT NULL DEFAULT 'monitor',
  features JSONB NOT NULL DEFAULT '[]'::jsonb,
  sort_order INTEGER NOT NULL DEFAULT 0
);

-- 8. BLOG POSTS
CREATE TABLE IF NOT EXISTS public.blog_posts (
  id SERIAL PRIMARY KEY,
  title TEXT NOT NULL,
  excerpt TEXT NOT NULL,
  full_content TEXT NOT NULL,
  author TEXT NOT NULL,
  published_date TEXT NOT NULL,
  read_time TEXT NOT NULL,
  category_slug TEXT NOT NULL,
  category_label TEXT NOT NULL,
  image_url TEXT NOT NULL,
  is_featured BOOLEAN NOT NULL DEFAULT false,
  sort_order INTEGER NOT NULL DEFAULT 0
);

-- 9. TESTIMONIALS
CREATE TABLE IF NOT EXISTS public.testimonials (
  id SERIAL PRIMARY KEY,
  quote TEXT NOT NULL,
  author_name TEXT NOT NULL,
  author_role TEXT NOT NULL,
  avatar_url TEXT NOT NULL,
  rating INTEGER NOT NULL DEFAULT 5,
  sort_order INTEGER NOT NULL DEFAULT 0
);

-- 10. ABOUT MISSIONS (Mission, Vision, Promise)
CREATE TABLE IF NOT EXISTS public.about_missions (
  id SERIAL PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  icon_key TEXT NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0
);

-- 11. CORE VALUES
CREATE TABLE IF NOT EXISTS public.core_values (
  id SERIAL PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  icon_key TEXT NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0
);

-- 12. MILESTONES
CREATE TABLE IF NOT EXISTS public.milestones (
  id SERIAL PRIMARY KEY,
  year TEXT NOT NULL,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  is_highlight BOOLEAN NOT NULL DEFAULT false,
  sort_order INTEGER NOT NULL DEFAULT 0
);

-- 13. TEAM MEMBERS
CREATE TABLE IF NOT EXISTS public.team_members (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  role TEXT NOT NULL,
  photo_url TEXT NOT NULL,
  linkedin_url TEXT NOT NULL DEFAULT '#',
  sort_order INTEGER NOT NULL DEFAULT 0
);

-- 14. FAQS
CREATE TABLE IF NOT EXISTS public.faqs (
  id SERIAL PRIMARY KEY,
  question TEXT NOT NULL,
  answer TEXT NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0
);

-- 15. BRAND SWATCHES
CREATE TABLE IF NOT EXISTS public.brand_swatches (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  hex_code TEXT NOT NULL,
  usage_note TEXT NOT NULL,
  rgb_text TEXT NOT NULL,
  shades JSONB NOT NULL DEFAULT '[]'::jsonb,
  is_gradient BOOLEAN NOT NULL DEFAULT false,
  sort_order INTEGER NOT NULL DEFAULT 0
);

-- 16. SUBMISSION TABLES (POST from Flutter App)
CREATE TABLE IF NOT EXISTS public.quote_requests (
  id BIGSERIAL PRIMARY KEY,
  full_name TEXT NOT NULL,
  phone TEXT NOT NULL,
  email TEXT NOT NULL,
  service TEXT NOT NULL,
  project_brief TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.contact_messages (
  id BIGSERIAL PRIMARY KEY,
  full_name TEXT NOT NULL,
  phone TEXT NOT NULL,
  email TEXT NOT NULL,
  project_type TEXT NOT NULL,
  message TEXT NOT NULL,
  agreed_terms BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.newsletter_subscribers (
  id BIGSERIAL PRIMARY KEY,
  email TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- Public READ on CMS content tables; Public INSERT on form submission tables
-- ============================================================================
DO $$
DECLARE
  read_table TEXT;
  read_tables TEXT[] := ARRAY[
    'site_settings', 'page_contents', 'trusted_brands', 'services',
    'process_steps', 'portfolio_projects', 'pricing_plans', 'blog_posts',
    'testimonials', 'about_missions', 'core_values', 'milestones',
    'team_members', 'faqs', 'brand_swatches'
  ];
  write_table TEXT;
  write_tables TEXT[] := ARRAY[
    'quote_requests', 'contact_messages', 'newsletter_subscribers'
  ];
BEGIN
  FOREACH read_table IN ARRAY read_tables LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY;', read_table);
    EXECUTE format('DROP POLICY IF EXISTS "Public read %s" ON public.%I;', read_table, read_table);
    EXECUTE format('CREATE POLICY "Public read %s" ON public.%I FOR SELECT TO anon, authenticated USING (true);', read_table, read_table);
  END LOOP;

  FOREACH write_table IN ARRAY write_tables LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY;', write_table);
    EXECUTE format('DROP POLICY IF EXISTS "Public insert %s" ON public.%I;', write_table, write_table);
    EXECUTE format('CREATE POLICY "Public insert %s" ON public.%I FOR INSERT TO anon, authenticated WITH CHECK (true);', write_table, write_table);
  END LOOP;
END $$;

-- ============================================================================
-- SEED DATA (Clear & Re-seed Content Tables Cleanly)
-- ============================================================================
TRUNCATE TABLE
  public.site_settings,
  public.page_contents,
  public.trusted_brands,
  public.services,
  public.process_steps,
  public.portfolio_projects,
  public.pricing_plans,
  public.blog_posts,
  public.testimonials,
  public.about_missions,
  public.core_values,
  public.milestones,
  public.team_members,
  public.faqs,
  public.brand_swatches
RESTART IDENTITY;

-- 1. SITE SETTINGS
INSERT INTO public.site_settings (
  id, brand_name, brand_sub, brand_tagline, footer_description,
  phone_display, phone_href, landline,
  email_primary, email_info, email_support,
  address_line1, address_line2, working_hours, working_hours_closed,
  map_lat, map_lng, copyright_text, cta_header_label,
  nav_links, footer_quick_links, footer_service_links, footer_bottom_links,
  social_links, quote_services, contact_project_types
) VALUES (
  1,
  'THIRUMANI',
  'IT SOLUTIONS',
  'Technology • Trust • Transformation',
  'We build websites and mobile apps that help businesses grow with elegance and impact.',
  '+91 8885999948',
  'tel:+918885999948',
  '+91 866 258 9010 (Landline)',
  'hello@thirumaniitsolutions.com',
  'info@thirumaniitsolutions.com',
  'support@thirumaniitsolutions.com',
  'Thirumani IT Solutions',
  'Currency Nagar, Vijayawada, AP. 520007',
  'Mon – Sat : 9:30 AM – 7:00 PM',
  'Sunday : Closed',
  16.501621,
  80.670991,
  '© 2026 Thirumani IT Solutions. All rights reserved.',
  'Get a Quote →',
  '[
    {"label": "Home", "route": "/"},
    {"label": "About", "route": "/about"},
    {"label": "Services", "route": "/services"},
    {"label": "Portfolio", "route": "/portfolio"},
    {"label": "Pricing", "route": "/pricing"},
    {"label": "Blog", "route": "/blog"},
    {"label": "Contact", "route": "/contact"}
  ]'::jsonb,
  '[
    {"label": "Home", "route": "/"},
    {"label": "About Us", "route": "/about"},
    {"label": "Services", "route": "/services"},
    {"label": "Portfolio", "route": "/portfolio"},
    {"label": "Pricing", "route": "/pricing"},
    {"label": "Blog & Insights", "route": "/blog"},
    {"label": "Brand Identity Guide", "route": "/brand-guide"}
  ]'::jsonb,
  '[
    {"label": "Web Development", "route": "/services"},
    {"label": "Mobile App Development", "route": "/services"},
    {"label": "UI/UX Design", "route": "/services"},
    {"label": "Cloud & IT Services", "route": "/services"},
    {"label": "Digital Marketing", "route": "/services"},
    {"label": "Custom Software", "route": "/services"}
  ]'::jsonb,
  '[
    {"label": "Privacy Policy", "route": "/contact"},
    {"label": "Terms of Service", "route": "/contact"},
    {"label": "Style Guide", "route": "/brand-guide"}
  ]'::jsonb,
  '[
    {"label": "LinkedIn", "code": "in", "url": "https://linkedin.com"},
    {"label": "Instagram", "code": "ig", "url": "https://instagram.com"},
    {"label": "X", "code": "X", "url": "https://x.com"},
    {"label": "Facebook", "code": "f", "url": "https://facebook.com"}
  ]'::jsonb,
  '[
    "Web Development",
    "Mobile App Development",
    "UI/UX Design",
    "E-commerce Solutions",
    "Cloud Solutions",
    "Starter Plan (₹9,999)",
    "Business Plan (₹19,999)",
    "Premium Plan (₹39,999)"
  ]'::jsonb,
  '[
    "Web Development",
    "Mobile App Development",
    "UI/UX Design",
    "E-commerce Solutions",
    "Cloud & DevOps",
    "Custom Software / ERP"
  ]'::jsonb
);

-- 2. TRUSTED BRANDS
INSERT INTO public.trusted_brands (name, icon_key, sort_order) VALUES
  ('Sri Tabemashou', 'diamond', 1),
  ('Find My Stor', 'location', 2),
  ('Sri Rajlakshmi Automobiles', 'globe', 3);

-- 3. PAGE CONTENTS (All 8 Pages)
INSERT INTO public.page_contents (
  slug, page_title, hero_eyebrow, hero_title_parts, hero_lead, hero_image_url,
  hero_primary_cta, hero_secondary_cta, hero_stats, cta_banner, extra_data
) VALUES
(
  'home',
  'Thirumani IT Solutions — Websites, Mobile Apps & Digital Excellence',
  'DIGITAL EXCELLENCE, ENGINEERED IN INDIA',
  '[
    {"text": "We Build ", "italic": false},
    {"text": "Websites", "italic": true, "newline": true},
    {"text": "and ", "italic": false},
    {"text": "Mobile Apps", "italic": true}
  ]'::jsonb,
  'Thirumani IT Solutions crafts premium websites and mobile experiences that elevate brands, engage users, and drive measurable growth.',
  'https://images.unsplash.com/photo-1573496799652-408c2ac9fe98?auto=format&fit=crop&w=900&q=80',
  '{"label": "Start Your Project →", "action": "quote", "target": "Web Development"}'::jsonb,
  '{"label": "View Our Work", "action": "route", "target": "/portfolio"}'::jsonb,
  '[]'::jsonb,
  '{
    "eyebrow": "",
    "title_parts": [
      {"text": "Have an idea? Let’s build something ", "italic": false},
      {"text": "extraordinary", "italic": true},
      {"text": " together.", "italic": false}
    ],
    "subtitle": "Get a free consultation and quote for your project.",
    "primary_cta": {"label": "Let’s Talk →", "action": "quote", "target": "Web Development"},
    "secondary_cta": {"label": "or call +91 8885999948", "action": "tel", "target": "tel:+918885999948"},
    "highlights": []
  }'::jsonb,
  '{
    "social_proof": {
      "avatars": [
        "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=100&q=80",
        "https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=100&q=80",
        "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=100&q=80"
      ],
      "rating_bold": "4.9/5",
      "rating_text": "from 3+ clients",
      "trust_line1": "Trusted by 3+ businesses",
      "trust_line2": "across India & globally"
    },
    "hero_cards": {
      "phone_brand": "THIRUMANI APP",
      "phone_greeting": "Good Morning",
      "phone_chart_title": "Live Growth Analytics",
      "phone_metric_label": "Active Users",
      "phone_metric_value": "+42%",
      "left_title": "Web Development",
      "left_sub": "React • Next.js • Flutter",
      "right_title": "98% Client Satisfaction",
      "right_sub": "On-time Delivery"
    },
    "brands_label": "TRUSTED BY INNOVATIVE BRANDS",
    "services_section": {
      "eyebrow": "OUR SERVICES",
      "title_parts": [
        {"text": "Solutions Designed to", "italic": false, "newline": true},
        {"text": "Grow", "italic": true},
        {"text": " Your Business", "italic": false}
      ],
      "subtitle": "From strategy to launch, we deliver end-to-end digital products with precision, creativity and care.",
      "link_label": "View All Services →"
    },
    "about_section": {
      "eyebrow": "ABOUT THIRUMANI",
      "title_parts": [
        {"text": "A Partner in Your ", "italic": false},
        {"text": "Digital Journey", "italic": true}
      ],
      "body": "We are a team of designers, developers and strategists passionate about building digital products that make an impact. At Thirumani, quality, transparency and innovation drive everything we do.",
      "image_url": "https://images.unsplash.com/photo-1522071820081-009f0129c71c?auto=format&fit=crop&w=900&q=80",
      "exp_value": "1+",
      "exp_label": "Years of Excellence",
      "award_value": "3",
      "award_label": "Projects Delivered",
      "link_label": "More About Us →",
      "signature": "Thirumani Team",
      "metrics": [
        {"value": "3", "suffix": "", "label": "Projects Completed"},
        {"value": "3", "suffix": "", "label": "Happy Clients"},
        {"value": "1", "suffix": "+", "label": "Years Experience"},
        {"value": "3", "suffix": "+", "label": "Industries Served"}
      ]
    },
    "portfolio_section": {
      "eyebrow": "OUR PORTFOLIO",
      "title_parts": [
        {"text": "Recent Work, ", "italic": false},
        {"text": "Real Results", "italic": true}
      ],
      "band_eyebrow": "CLIENT TESTIMONIALS",
      "band_title_parts": [
        {"text": "What Our", "italic": false, "newline": true},
        {"text": "Clients", "italic": true},
        {"text": " Say", "italic": false}
      ],
      "band_desc": "Explore flagship platforms crafted for luxury hospitality, food tech, real estate and fintech leaders.",
      "band_cta": "Explore All Work →",
      "tabs": [
        {"key": "all", "label": "All"},
        {"key": "websites", "label": "Websites"},
        {"key": "mobile", "label": "Mobile Apps"},
        {"key": "uiux", "label": "UI/UX"},
        {"key": "ecommerce", "label": "E-Commerce"}
      ]
    }
  }'::jsonb
),
(
  'about',
  'About Us — Thirumani IT Solutions',
  'ABOUT US',
  '[
    {"text": "Building Digital Excellence,", "italic": false, "newline": true},
    {"text": "The ", "italic": false},
    {"text": "Thirumani Way.", "italic": true}
  ]'::jsonb,
  'Since 2018, Thirumani IT Solutions has partnered with ambitious businesses to design, build and scale intelligent technology that creates lasting value.',
  'https://images.unsplash.com/photo-1600880292203-757bb62b4baf?auto=format&fit=crop&w=900&q=80',
  '{"label": "Discover Our Story →", "action": "scroll", "target": "our-story"}'::jsonb,
  '{"label": "Our Services", "action": "route", "target": "/services"}'::jsonb,
  '[
    {"value": "1", "suffix": "+", "label": "Years of Excellence"},
    {"value": "3", "suffix": "+", "label": "Projects Delivered"},
    {"value": "3", "suffix": "+", "label": "Happy Clients"},
    {"value": "98", "suffix": "%", "label": "Client Retention"}
  ]'::jsonb,
  '{
    "eyebrow": "",
    "title_parts": [
      {"text": "Let’s Build Something ", "italic": false},
      {"text": "Exceptional", "italic": true},
      {"text": " Together.", "italic": false}
    ],
    "subtitle": "Partner with a team that cares about your vision as much as you do.",
    "primary_cta": {"label": "Start a Conversation →", "action": "quote", "target": "Web Development"},
    "secondary_cta": {"label": "Explore Our Services", "action": "route", "target": "/services"},
    "highlights": []
  }'::jsonb,
  '{
    "hero_badge_title": "Trusted by Enterprises",
    "hero_badge_sub": "Across India, UAE & USA",
    "story": {
      "eyebrow": "OUR STORY",
      "title": "A Journey Rooted in Trust,\nDriven by Innovation.",
      "image_url": "https://images.unsplash.com/photo-1552664730-d307ca884978?auto=format&fit=crop&w=900&q=80",
      "badge_title": "EST. 2018",
      "badge_sub": "Chennai, India",
      "paragraph1": "Founded in 2018 in Chennai, Thirumani IT Solutions began with a simple vision — to make world-class technology accessible, reliable and human. From a small team of passionate engineers, we have grown into a full-service IT partner serving startups, SMEs and enterprises.",
      "paragraph2": "Today, our multidisciplinary team crafts cloud, software, data and digital solutions that are secure, scalable and beautifully engineered — always with purpose.",
      "checks": [
        "Client-first approach in every engagement",
        "Engineering excellence with measurable impact"
      ],
      "founder_signature": "Thirumani Vamsi",
      "founder_role": "Founder & CEO",
      "founder_company": "Thirumani IT Solutions"
    },
    "values_header": {"eyebrow": "WHAT WE STAND FOR", "title": "Our Core Values"},
    "journey_header": {
      "eyebrow": "OUR JOURNEY",
      "title": "Milestones That Shaped Us",
      "subtitle": "From humble beginnings to a trusted IT partner — this is our story so far."
    },
    "team_header": {
      "eyebrow": "MEET OUR LEADERSHIP",
      "title": "The People Behind Thirumani",
      "cta_label": "Join Our Team →"
    }
  }'::jsonb
),
(
  'services',
  'Our Services — Thirumani IT Solutions',
  'OUR SERVICES',
  '[
    {"text": "Services Crafted for", "italic": false, "newline": true},
    {"text": "Digital Excellence", "italic": true}
  ]'::jsonb,
  'End-to-end technology solutions designed to build, scale and elevate your business — with precision, creativity and care.',
  'https://images.unsplash.com/photo-1498050108023-c5249f4df085?auto=format&fit=crop&w=900&q=80',
  '{"label": "Explore Solutions ↓", "action": "scroll", "target": "services-catalog"}'::jsonb,
  '{"label": "Talk to an Expert", "action": "quote", "target": "Web Development"}'::jsonb,
  '[
    {"value": "3", "suffix": "+", "label": "Projects Delivered"},
    {"value": "3", "suffix": "+", "label": "Happy Clients"},
    {"value": "98", "suffix": "%", "label": "Client Satisfaction"}
  ]'::jsonb,
  '{
    "eyebrow": "",
    "title_parts": [
      {"text": "Have a project in mind? ", "italic": false},
      {"text": "Let’s talk.", "italic": true}
    ],
    "subtitle": "Get a tailored quote and start your digital journey with Thirumani IT Solutions.",
    "primary_cta": {"label": "Start Your Project →", "action": "quote", "target": "Web Development"},
    "secondary_cta": {"label": "View Our Work", "action": "route", "target": "/portfolio"},
    "highlights": []
  }'::jsonb,
  '{
    "hero_top_card": {"title": "Clean Code", "sub": "Scalable Architecture"},
    "hero_bottom_card": {"title": "Enterprise-Grade", "sub": "Security & Support"},
    "catalog_header": {
      "eyebrow": "WHAT WE DO",
      "title_parts": [
        {"text": "Our ", "italic": false},
        {"text": "Premium", "italic": true},
        {"text": " Services", "italic": false}
      ],
      "subtitle": "Choose a service tailored to your goals. Transparent pricing, enterprise quality and dedicated support — at every stage."
    },
    "custom_cta_card": {
      "eyebrow": "NEED A CUSTOM SOLUTION?",
      "title_parts": [
        {"text": "Let’s Build Something ", "italic": false},
        {"text": "Extraordinary", "italic": true},
        {"text": " Together", "italic": false}
      ],
      "description": "Tell us about your project and get a free consultation & quote within 24 hours.",
      "cta_label": "Get Free Consultation →",
      "email": "hello@thirumaniit.com"
    },
    "why_choose": {
      "title_parts": [
        {"text": "Why Choose ", "italic": false},
        {"text": "Thirumani?", "italic": true}
      ],
      "description": "We combine luxury-level design with robust engineering to deliver solutions that perform beautifully — and profitably.",
      "pillars": [
        {"icon": "briefcase", "title": "Dedicated Team", "sub": "Expert developers & designers"},
        {"icon": "sparkles", "title": "Premium Quality", "sub": "Pixel-perfect & performance-driven"},
        {"icon": "timer", "title": "On-Time Delivery", "sub": "Transparent timelines"},
        {"icon": "trending", "title": "Ongoing Support", "sub": "24/7 assistance & maintenance"}
      ]
    },
    "process_title": "Our Process"
  }'::jsonb
),
(
  'portfolio',
  'Portfolio & Case Studies — Thirumani IT Solutions',
  'OUR WORK',
  '[
    {"text": "Portfolio ", "italic": false},
    {"text": "Work", "italic": true}
  ]'::jsonb,
  'Real products. Real results. Explore case studies where strategy, design and technology created measurable growth for ambitious brands.',
  '',
  NULL,
  NULL,
  '[
    {"value": "3", "suffix": "+", "label": "Projects Delivered"},
    {"value": "98", "suffix": "%", "label": "Client Satisfaction"},
    {"value": "3", "suffix": "+", "label": "Industries Served"}
  ]'::jsonb,
  '{
    "eyebrow": "",
    "title_parts": [
      {"text": "Have a ", "italic": false},
      {"text": "project", "italic": true},
      {"text": " in mind?", "italic": false}
    ],
    "subtitle": "Let’s turn your idea into a digital success story.",
    "primary_cta": {"label": "Start Your Project →", "action": "quote", "target": "Web Development"},
    "secondary_cta": {"label": "Book a Free Consultation", "action": "route", "target": "/contact"},
    "highlights": []
  }'::jsonb,
  '{
    "hero_quote": "“We don’t just build websites. We craft digital experiences that move business forward.”",
    "hero_quote_author": "— Team Thirumani\nIT Solutions",
    "filters": [
      {"key": "all", "label": "All"},
      {"key": "webapp", "label": "Web Apps"},
      {"key": "ecommerce", "label": "Ecommerce"}
    ],
    "load_more_label": "+ Load More Projects →",
    "load_more_caption": "Interested in similar results? Let’s build yours."
  }'::jsonb
),
(
  'pricing',
  'Pricing Plans — Thirumani IT Solutions',
  'PRICING PLANS',
  '[
    {"text": "Simple Pricing,", "italic": false, "newline": true},
    {"text": "Extraordinary Value.", "italic": true}
  ]'::jsonb,
  'Premium websites and powerful apps crafted for growing businesses. Transparent plans, no hidden costs — just elegant digital solutions that deliver real results.',
  '',
  NULL,
  NULL,
  '[]'::jsonb,
  '{
    "eyebrow": "NEED SOMETHING CUSTOM?",
    "title_parts": [
      {"text": "Let’s Build Something ", "italic": false},
      {"text": "Exceptional", "italic": true},
      {"text": " Together.", "italic": false}
    ],
    "subtitle": "Have a unique idea? Talk to our experts for a tailored quote — websites, apps & complete digital solutions.",
    "primary_cta": {"label": "Talk to Our Team →", "action": "quote", "target": "Custom Solution"},
    "secondary_cta": {"label": "Call +91 8885999948", "action": "tel", "target": "tel:+918885999948"},
    "highlights": []
  }'::jsonb,
  '{
    "promo_text": "Website from ₹9,999 • App from ₹24,999",
    "sub_note": "One-time payment • Free domain guidance ✓",
    "trust_strip": [
      {"icon": "shield", "label": "100% Transparent Pricing"},
      {"icon": "headset", "label": "Dedicated Support Team"},
      {"icon": "clock", "label": "On-Time Delivery"},
      {"icon": "lock", "label": "Premium Quality Assurance"}
    ]
  }'::jsonb
),
(
  'blog',
  'Blog & Client Stories — Thirumani IT Solutions',
  'OUR BLOG & CLIENT STORIES',
  '[
    {"text": "Insights, Ideas &", "italic": false, "newline": true},
    {"text": "Client ", "italic": false},
    {"text": "Success Stories", "italic": true}
  ]'::jsonb,
  'Explore expert articles on technology, digital growth and innovation — and discover why businesses trust Thirumani IT Solutions.',
  'https://images.unsplash.com/photo-1522202176988-66273c2fd55f?auto=format&fit=crop&w=900&q=80',
  NULL,
  NULL,
  '[
    {"value": "3", "suffix": "+", "label": "Projects Delivered"},
    {"value": "3", "suffix": "+", "label": "Happy Clients"},
    {"value": "1", "suffix": "+", "label": "Years of Excellence"}
  ]'::jsonb,
  '{
    "eyebrow": "READY TO START YOUR PROJECT?",
    "title_parts": [
      {"text": "Let’s Build Something ", "italic": false},
      {"text": "Exceptional", "italic": true},
      {"text": " Together.", "italic": false}
    ],
    "subtitle": "Get a free consultation and tailored quote from our experts. No obligation — just clear, honest guidance for your business growth.",
    "primary_cta": {"label": "Get Free Quote →", "action": "quote", "target": "Web Development"},
    "secondary_cta": {"label": "Talk to Our Expert", "action": "route", "target": "/contact"},
    "highlights": ["Free Consultation", "Customised Solution", "Transparent Pricing"]
  }'::jsonb,
  '{
    "breadcrumb": "Blog & Testimonials",
    "floating_card": {
      "avatars": [
        "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=80&q=80",
        "https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=80&q=80",
        "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=80&q=80"
      ],
      "prefix": "Trusted by",
      "bold": "3+ Clients",
      "sub": "4.9/5 Average Rating"
    },
    "filters": [
      {"key": "all", "label": "All Articles"},
      {"key": "cloud", "label": "Cloud & IT"},
      {"key": "web", "label": "Web Development"},
      {"key": "ai", "label": "AI & Trends"},
      {"key": "marketing", "label": "Digital Marketing"}
    ],
    "articles_header": {
      "eyebrow": "FROM OUR BLOG",
      "title": "Latest Articles & Insights",
      "subtitle": "Stay ahead with practical guides, industry trends and expert perspectives from our team."
    },
    "newsletter": {
      "title": "Subscribe to Our Insights",
      "subtitle": "Get the latest tech articles and updates directly in your inbox.",
      "placeholder": "Enter your email address",
      "button": "Subscribe →",
      "note": "No spam. Unsubscribe anytime."
    },
    "testimonials_header": {
      "eyebrow": "TESTIMONIALS",
      "title": "What Our Clients Say",
      "subtitle": "Hear from businesses that have grown with us — real results, real partnerships."
    }
  }'::jsonb
),
(
  'contact',
  'Contact Us — Thirumani IT Solutions',
  '— CONTACT US',
  '[
    {"text": "Let’s Build Something", "italic": false, "newline": true},
    {"text": "Extraordinary", "italic": true},
    {"text": " Together.", "italic": false}
  ]'::jsonb,
  'Have an idea, a project, or a question? Our team in Vijayawada is ready to listen, understand, and craft a digital solution tailored to your business goals.',
  'https://images.unsplash.com/photo-1573497019940-1c28c88b4f3e?auto=format&fit=crop&w=900&q=80',
  NULL,
  NULL,
  '[]'::jsonb,
  '{
    "eyebrow": "",
    "title_parts": [
      {"text": "Have a project in mind?", "italic": false, "newline": true},
      {"text": "Let’s discuss it over a free consultation.", "italic": true}
    ],
    "subtitle": "",
    "primary_cta": {"label": "Get Free Consultation →", "action": "quote", "target": "Free Consultation"},
    "secondary_cta": {"label": "Call +91 8885999948", "action": "tel", "target": "tel:+918885999948"},
    "highlights": []
  }'::jsonb,
  '{
    "hero_badges": [
      {"icon": "shield", "title": "Trusted IT Partner", "sub": "3+ Projects Delivered"},
      {"icon": "users", "title": "Dedicated Support", "sub": "Response within 24 Hours"},
      {"icon": "award", "title": "Client-First Approach", "sub": "Tailored Solutions"}
    ],
    "response_pill": "Response within 24 hrs",
    "rating_card": {
      "title": "3+ Happy Clients",
      "sub": "Rated 4.9/5 on Clutch & Google"
    },
    "form_title": "Send Us a Message",
    "form_subtitle": "We usually respond within one business day.",
    "form_privacy": "Your information is secure and never shared.",
    "info_title": "Contact Information",
    "info_subtitle": "Reach us through any of these channels.",
    "follow_title": "Follow Us",
    "follow_subtitle": "Stay connected for updates, insights & tech trends.",
    "urgent_cta": "Need urgent help? Chat with us →",
    "faq_title": "Frequently Asked Questions",
    "faq_subtitle": "Quick answers to common questions."
  }'::jsonb
),
(
  'brand-guide',
  'Brand Identity & Design System — Thirumani IT Solutions',
  'BRAND IDENTITY & DESIGN SYSTEM',
  '[
    {"text": "Elegant • Premium • Digital", "italic": true}
  ]'::jsonb,
  'VOL. 01 — 2026 | STYLE GUIDE / V1.0',
  '',
  NULL,
  NULL,
  '[]'::jsonb,
  NULL,
  '{
    "version_lines": ["VOL. 01 — 2026", "STYLE GUIDE / V1.0"],
    "signature_gradient_stops": ["0F1B3D", "2563EB", "C9A24B"],
    "type_scale": [
      {"label": "H1 / Playfair Display", "size": "48", "sample": "Innovation, Engineered Elegantly.", "style": "h1"},
      {"label": "H2 / Playfair Display", "size": "32", "sample": "Building Digital Excellence with Playfair", "style": "h2"},
      {"label": "H3 / Inter SemiBold", "size": "18", "sample": "Solutions for a Smarter Tomorrow", "style": "h3"},
      {"label": "Body / Inter Regular", "size": "14", "sample": "We craft reliable technology solutions that help businesses grow with confidence, clarity and class.", "style": "body"},
      {"label": "Caption / Inter", "size": "11", "sample": "PREMIUM IT SERVICES & SOLUTIONS", "style": "caption"}
    ],
    "iconography": [
      {"icon": "code", "label": "Code"},
      {"icon": "cloud", "label": "Cloud"},
      {"icon": "shield", "label": "Security"},
      {"icon": "settings", "label": "Support"},
      {"icon": "analytics", "label": "Analytics"},
      {"icon": "headset", "label": "Consulting"}
    ],
    "sample_cards": [
      {"title": "Web Development", "description": "Modern, scalable & secure web applications tailored to your business.", "variant": "gold-top", "icon": "code"},
      {"title": "Cloud Solutions", "description": "Flexible, secure and cost-optimized cloud infrastructure & migration.", "variant": "navy", "icon": "cloud"},
      {"title": "IT Consulting", "description": "Strategic technology guidance to drive growth and digital transformation.", "variant": "warm", "icon": "analytics"}
    ],
    "stationery": {
      "website": "www.thirumaniit.com",
      "email": "hello@thirumaniit.com",
      "phone": "+91 8885999948",
      "city": "Chennai, India"
    },
    "digital_mockup": {
      "headline": "Elegant Technology.\nPowerful Solutions.",
      "subtitle": "IT services crafted for growth, security and lasting impact.",
      "metrics": [
        {"value": "3+", "label": "Projects"},
        {"value": "98%", "label": "Satisfaction"},
        {"value": "1+", "label": "Years"}
      ]
    },
    "footer_bar": {
      "left": "THIRUMANI IT SOLUTIONS",
      "center": "Elegance in Technology  |  Excellence in Service",
      "right": "F8F6F0 • 0F1B3D • 2563EB • C9A24B"
    }
  }'::jsonb
);

-- 4. SERVICES
INSERT INTO public.services (
  slug, title, short_description, full_description, icon_key,
  tags, features, starting_price, price_unit, show_on_home, show_on_services, sort_order
) VALUES
(
  'web-development',
  'Web Development',
  'High-performance, secure and scalable websites tailored to your brand.',
  'Fast, secure & scalable websites built to grow your business.',
  'code',
  '["UI/UX Design", "E-Commerce", "CMS"]'::jsonb,
  '[
    "Custom Website Development",
    "CMS & Web Applications",
    "Performance Optimisation",
    "SEO-Friendly Architecture",
    "Ongoing Maintenance & Support"
  ]'::jsonb,
  '₹24,999', '/project', true, true, 1
),
(
  'mobile-app-development',
  'Mobile App Development',
  'Native & cross-platform apps for iOS and Android that users love.',
  'Native & cross-platform apps with seamless user experience.',
  'smartphone',
  '["React Native", "Flutter", "iOS"]'::jsonb,
  '[
    "iOS & Android Apps",
    "React Native / Flutter",
    "App Store Deployment",
    "API Integration",
    "Push Notifications & Payments"
  ]'::jsonb,
  '₹49,999', '/project', true, true, 2
),
(
  'ui-ux-design',
  'UI/UX Design',
  'Intuitive, elegant interfaces backed by research and strategy.',
  'Beautiful, intuitive designs that turn visitors into customers.',
  'palette',
  '["Wireframing", "Prototyping"]'::jsonb,
  '[
    "User Research & Strategy",
    "Wireframes & Prototypes",
    "Design Systems",
    "Mobile & Web Interfaces",
    "Brand Identity Design"
  ]'::jsonb,
  '₹19,999', '/project', true, true, 3
),
(
  'ecommerce-solutions',
  'E-commerce Solutions',
  'Complete online stores engineered for sales and scale.',
  'Complete online stores engineered for sales and scale.',
  'shopping_bag',
  '["Shopify", "WooCommerce", "Payments"]'::jsonb,
  '[
    "Shopify, WooCommerce & Custom",
    "Secure Payment Gateways",
    "Inventory & Order Management",
    "Product & Checkout UX",
    "Analytics & Growth Tools"
  ]'::jsonb,
  '₹34,999', '/project', false, true, 4
),
(
  'cloud-it-services',
  'Cloud & IT Services',
  'Reliable cloud solutions, hosting and maintenance for seamless performance.',
  'Secure, flexible cloud infrastructure for modern businesses.',
  'cloud',
  '["AWS", "DevOps", "Support"]'::jsonb,
  '[
    "Cloud Setup & Migration (AWS / Azure / GCP)",
    "DevOps & CI/CD",
    "Backup & Disaster Recovery",
    "Server Management",
    "Cost Optimisation & Security"
  ]'::jsonb,
  '₹14,999', '/month', true, true, 5
),
(
  'digital-marketing',
  'Digital Marketing',
  'SEO, performance and growth strategies that turn traffic into revenue.',
  'SEO, performance and growth strategies that turn traffic into revenue.',
  'bar_chart',
  '["SEO", "SMO", "Analytics"]'::jsonb,
  '[
    "Technical & On-Page SEO",
    "Performance Marketing Campaigns",
    "Social Media Growth",
    "Conversion Rate Optimization",
    "Analytics & Reporting"
  ]'::jsonb,
  '₹14,999', '/month', true, false, 6
),
(
  'custom-software',
  'Custom Software',
  'Tailored software solutions to streamline operations and scale.',
  'Tailored ERP, CRM, and API platforms engineered around your operations.',
  'settings',
  '["ERP", "CRM", "APIs"]'::jsonb,
  '[
    "Enterprise ERP & CRM Platforms",
    "Custom API Integrations",
    "Workflow Automation",
    "Role-Based Admin Portals",
    "Dedicated SLA & Support"
  ]'::jsonb,
  '₹59,999', '/project', true, false, 7
);

-- 5. PROCESS STEPS
INSERT INTO public.process_steps (step_number, title, home_description, services_description, sort_order) VALUES
  ('01', 'Discover', 'We understand your goals, audience and requirements.', 'We understand your goals', 1),
  ('02', 'Design', 'Crafting intuitive, beautiful experiences.', 'Blueprint & prototype', 2),
  ('03', 'Develop', 'Building with clean code and best practices.', 'Build, test & refine', 3),
  ('04', 'Deploy & Grow', 'Launch, support and continuous improvement.', 'Launch, scale & grow', 4);

-- 6. PORTFOLIO PROJECTS
INSERT INTO public.portfolio_projects (
  title, subtitle, description, case_study_details, category, badge_label, badge_gold,
  image_url, kpi_primary_value, kpi_primary_label, kpi_secondary_value, kpi_secondary_label,
  kpi_gold_highlight, tech_stack, impact_score, is_home_featured, home_category, is_extra, sort_order
) VALUES
(
  'Velvet & Co.',
  'Luxury Fashion Ecommerce',
  'A premium D2C fashion platform with immersive design, personalisation and one-click checkout.',
  'Our team handled discovery, UX wireframing, full-stack architecture, QA automation, and cloud launch — delivering a resilient product tailored for measurable growth.',
  'ecommerce', 'ECOMMERCE', false,
  'https://images.unsplash.com/photo-1483985988355-763728e1935b?auto=format&fit=crop&w=700&q=80',
  '+180%', 'SALES', '2.4x', 'Conversion Rate', true,
  'Shopify Plus • UI/UX • Branding', 180, false, 'ecommerce', false, 1
),
(
  'FinEdge Dashboard',
  'Finance Management Suite',
  'A real-time SaaS analytics platform for portfolio tracking, reporting and collaboration.',
  'Our team handled discovery, UX wireframing, full-stack architecture, QA automation, and cloud launch — delivering a resilient product tailored for measurable growth.',
  'webapp', 'WEB APP', true,
  'https://images.unsplash.com/photo-1551288049-bebda4e38f71?auto=format&fit=crop&w=700&q=80',
  '+65%', 'User Engagement', '40%', 'Faster Workflows', false,
  'React • Node.js • AWS', 65, true, 'uiux', false, 2
),
(
  'Casa Living',
  'Home & Lifestyle Store',
  'Elegant online store with AR preview, smart filtering and seamless payments.',
  'Our team handled discovery, UX wireframing, full-stack architecture, QA automation, and cloud launch — delivering a resilient product tailored for measurable growth.',
  'ecommerce', 'ECOMMERCE', false,
  'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=700&q=80',
  '+120%', 'Online Revenue', '3.1x', 'Avg. Order Value', false,
  'Next.js • Stripe • Motion', 120, false, 'ecommerce', false, 3
),
(
  'MediCare Plus',
  'Healthcare Management App',
  'End-to-end patient portal, teleconsultation and appointment system.',
  'Our team handled discovery, UX wireframing, full-stack architecture, QA automation, and cloud launch — delivering a resilient product tailored for measurable growth.',
  'webapp', 'WEB APP', false,
  'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?auto=format&fit=crop&w=700&q=80',
  '+50%', 'Patient Bookings', '10K+', 'Monthly Users', false,
  'React • .NET • Twilio', 50, false, 'webapp', false, 4
),
(
  'GlowKart',
  'Beauty & Skincare Ecommerce',
  'High-converting beauty store with subscriptions, loyalty and AI recommendations.',
  'Our team handled discovery, UX wireframing, full-stack architecture, QA automation, and cloud launch — delivering a resilient product tailored for measurable growth.',
  'ecommerce', 'ECOMMERCE', false,
  'https://images.unsplash.com/photo-1596462502278-27bfdc403348?auto=format&fit=crop&w=700&q=80',
  '+180%', 'SALES', '68%', 'Repeat Purchases', true,
  'WooCommerce • AI • Razorpay', 180, false, 'ecommerce', false, 5
),
(
  'LogiTrack Pro',
  'Logistics & Fleet Platform',
  'Live tracking, route optimisation and warehouse management in one cloud suite.',
  'Our team handled discovery, UX wireframing, full-stack architecture, QA automation, and cloud launch — delivering a resilient product tailored for measurable growth.',
  'webapp', 'WEB APP', false,
  'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?auto=format&fit=crop&w=700&q=80',
  '+45%', 'Operational Efficiency', '30%', 'Cost Reduction', false,
  'Vue.js • Maps API • PostgreSQL', 45, false, 'webapp', false, 6
),
(
  'Lumière Hotels',
  'Website Design & Development',
  'Direct booking engine with virtual suite walkthroughs and dynamic seasonal rates.',
  'Our team handled discovery, UX wireframing, full-stack architecture, QA automation, and cloud launch — delivering a resilient product tailored for measurable growth.',
  'ecommerce', 'ECOMMERCE', false,
  'https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=700&q=80',
  '+140%', 'Direct Bookings', '4.9/5', 'Guest UX Score', false,
  'Next.js • Booking Engine', 140, true, 'websites', true, 7
),
(
  'FreshBite',
  'Mobile App Development',
  'Real-time kitchen dispatch, nutrition tracking and subscription management suite.',
  'Our team handled discovery, UX wireframing, full-stack architecture, QA automation, and cloud launch — delivering a resilient product tailored for measurable growth.',
  'webapp', 'WEB APP', true,
  'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=700&q=80',
  '+95%', 'Active Subscribers', '22 min', 'Avg. Delivery', false,
  'Flutter • Node.js • Redis', 95, true, 'mobile', true, 8
),
(
  'UrbanNest Realty',
  'E-Commerce Website',
  'Interactive map search, EMI calculators and verified developer listings.',
  'Our team handled discovery, UX wireframing, full-stack architecture, QA automation, and cloud launch — delivering a resilient product tailored for measurable growth.',
  'ecommerce', 'ECOMMERCE', false,
  'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?auto=format&fit=crop&w=700&q=80',
  '+110%', 'Qualified Leads', '3.4x', 'Tour Requests', false,
  'React • 3D Tours • CRM', 110, true, 'ecommerce', true, 9
);

-- 7. PRICING PLANS (Website + Mobile App)
INSERT INTO public.pricing_plans (
  package_type, tier_name, description, price, price_unit, submeta, value_pill,
  badge_text, is_featured, bonus_note, footer_note, cta_label, quote_preset, icon_key, features, sort_order
) VALUES
(
  'website', 'STARTER', 'Perfect for startups & small businesses', '₹9,999', '/ onwards',
  'One-time • Website Package', '', '', false, '', '', 'Choose Starter', 'Starter Plan (₹9,999)', 'monitor',
  '[
    "Up to 8 Pages Website",
    "Mobile Responsive Design",
    "Modern Premium Template",
    "Basic SEO Setup",
    "Contact Form + WhatsApp Integration",
    "Google Maps & Social Media Links",
    "1 Month Free Support"
  ]'::jsonb, 1
),
(
  'website', 'BUSINESS', 'Ideal for growing brands that want to stand out', '₹19,999', '/ onwards',
  'One-time • Website Package', 'Best Value for Business Growth', 'MOST POPULAR', true,
  'Free 1-Year Domain & Hosting Assistance*', 'No hidden charges • GST invoice provided',
  'Choose Business →', 'Business Plan (₹19,999)', 'briefcase',
  '[
    "Up to 20 Pages Website",
    "Custom UI/UX Design",
    "Advanced SEO + Speed Optimization",
    "Blog / CMS Panel",
    "Enquiry / Booking System",
    "Payment Gateway Integration",
    "Google Analytics Setup",
    "Social Media Integration",
    "3 Months Free Priority Support"
  ]'::jsonb, 2
),
(
  'website', 'PREMIUM', 'For established brands & e-commerce', '₹39,999', '/ onwards',
  'One-time • Website Package', '', '', false, '', '', 'Choose Premium', 'Premium Plan (₹39,999)', 'diamond',
  '[
    "Unlimited Pages",
    "Fully Custom Design & Development",
    "E-commerce / Advanced Functionality",
    "Advanced SEO + Maintenance Setup",
    "CRM / API Integrations",
    "Multilingual Support",
    "Live Chat Integration",
    "6 Months Free Premium Support",
    "Dedicated Project Manager"
  ]'::jsonb, 3
),
(
  'app', 'STARTER', 'Perfect for startups & small businesses', '₹24,999', '/ onwards',
  'One-time • Mobile App Starter', '', '', false, '', '', 'Choose Starter', 'Mobile App Development', 'monitor',
  '[
    "Android or iOS MVP App",
    "Up to 8 Interactive Screens",
    "Clean Modern UI Kit",
    "Firebase Auth & Push Alerts",
    "Contact & WhatsApp Deep Links",
    "Play Store / App Store Guidance",
    "1 Month Free Bug-Fix Support"
  ]'::jsonb, 1
),
(
  'app', 'BUSINESS', 'Ideal for growing brands that want to stand out', '₹49,999', '/ onwards',
  'One-time • Cross-Platform App', 'Best Value for Business Growth', 'MOST POPULAR', true,
  'Free App Store & Play Store Publishing Assistance*', 'No hidden charges • GST invoice provided',
  'Choose Business →', 'Mobile App Development', 'briefcase',
  '[
    "Android + iOS (Flutter / React Native)",
    "Custom Branded UI/UX Design",
    "Admin Web Dashboard Included",
    "REST API & Cloud Database",
    "Razorpay / Stripe Payments",
    "Push Notifications & Analytics",
    "App Store & Play Store Publishing",
    "Social Login Integration",
    "3 Months Free Priority Support"
  ]'::jsonb, 2
),
(
  'app', 'PREMIUM', 'For established brands & e-commerce', '₹89,999', '/ onwards',
  'One-time • Enterprise App Suite', '', '', false, '', '', 'Choose Premium', 'Mobile App Development', 'diamond',
  '[
    "Full Custom iOS + Android Apps",
    "Scalable Microservices Backend",
    "Real-time Tracking / Chat Engine",
    "Role-Based Admin & Vendor Portals",
    "CRM / ERP / Third-Party APIs",
    "Multilingual & Offline Sync",
    "Automated CI/CD & Cloud Security",
    "6 Months Free Premium SLA",
    "Dedicated Technical Architect"
  ]'::jsonb, 3
);

-- 8. BLOG POSTS
INSERT INTO public.blog_posts (
  title, excerpt, full_content, author, published_date, read_time,
  category_slug, category_label, image_url, is_featured, sort_order
) VALUES
(
  'Cloud Migration in 2025: A Complete Guide for Growing Businesses',
  'Discover the best practices, cost benefits and step-by-step roadmap to migrate your infrastructure securely to the cloud.',
  'Migrating legacy infrastructure to AWS, Azure, or GCP unlocks elasticity, disaster recovery, and predictable scaling when paired with phased cutovers and automated monitoring. Modern organizations succeed when elegant design meets resilient engineering. Key takeaways include auditing Core Web Vitals early, modularizing infrastructure-as-code, and leveraging automated observability across production workloads.',
  'Thirumani Team', '12 Mar 2025', '5 min read', 'cloud', 'Cloud & IT',
  'https://images.unsplash.com/photo-1451187580459-43490279c0fa?auto=format&fit=crop&w=700&q=80',
  false, 1
),
(
  '10 UI/UX Trends That Will Define High-Performing Websites',
  'From AI-driven personalization to immersive micro-interactions, here is what modern users expect from premium web experiences.',
  'Luxury editorial typography, micro-feedback transitions, accessible contrast ratios, and instant page transitions are driving higher conversion across modern web apps. At Thirumani IT Solutions, we combine measurable performance benchmarks with timeless visual hierarchy so every user journey converts visitors into loyal customers.',
  'Priya Raghavan', '28 Feb 2025', '6 min read', 'web', 'Web Development',
  'https://images.unsplash.com/photo-1547658719-da2b51169166?auto=format&fit=crop&w=700&q=80',
  false, 2
),
(
  'How AI Is Transforming Customer Experience in 2025',
  'Learn how intelligent automation, chatbots and data insights help businesses deliver smarter, faster and more personalized services.',
  'AI-assisted onboarding, smart product recommendations, and 24/7 contextual support agents reduce response times by 70% while elevating customer satisfaction. Thoughtful AI integration augments human expertise and creates memorable, responsive digital touchpoints.',
  'Arjun Menon', '15 Feb 2025', '4 min read', 'ai', 'AI & Trends',
  'https://images.unsplash.com/photo-1677442136019-21780ecad995?auto=format&fit=crop&w=700&q=80',
  false, 3
),
(
  'SEO + Performance: The Winning Formula for Digital Growth',
  'A high-performing website is only half the story. Explore how combining technical SEO with speed optimization can significantly boost conversions and rankings.',
  'Combining structured schema markup, semantic architecture, sub-second Largest Contentful Paint, and clean URL design compounds organic growth month over month. Speed and discoverability reinforce each other to drive higher engagement and lower acquisition cost.',
  'Thirumani Team', '02 Feb 2025', '7 min read', 'marketing', 'Digital Marketing',
  'https://images.unsplash.com/photo-1556761175-5973dc0f32e7?auto=format&fit=crop&w=700&q=80',
  true, 4
);

-- 9. TESTIMONIALS
INSERT INTO public.testimonials (quote, author_name, author_role, avatar_url, rating, sort_order) VALUES
(
  'Thirumani IT Solutions transformed our entire digital presence. Their team delivered our e-commerce platform on time and beyond expectations. Truly a premium partner.',
  'Rajesh Kumar', 'Founder, RetailPro India',
  'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=120&q=80', 5, 1
),
(
  'From cloud migration to ongoing support, their expertise and communication are outstanding. We saw 40% improvement in efficiency within three months.',
  'Anitha Sharma', 'CTO, FinEdge Services',
  'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=120&q=80', 5, 2
),
(
  'Professional, transparent and highly skilled. Our mobile app now has over 50,000 users and the feedback has been excellent. Highly recommended!',
  'Vikram Patel', 'Director, HealthCare Plus',
  'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=120&q=80', 5, 3
);

-- 10. ABOUT MISSIONS
INSERT INTO public.about_missions (title, description, icon_key, sort_order) VALUES
  ('Our Mission', 'To empower businesses through innovative, secure and scalable IT solutions that accelerate growth and transform ideas into impactful digital experiences.', 'target', 1),
  ('Our Vision', 'To be a globally trusted technology partner, recognised for excellence, integrity and creating a smarter, more connected future for all.', 'eye', 2),
  ('Our Promise', 'Transparent. Reliable. Future-ready. We deliver with accountability and long-term partnership at the heart of everything we do.', 'diamond', 3);

-- 11. CORE VALUES
INSERT INTO public.core_values (title, description, icon_key, sort_order) VALUES
  ('Integrity', 'We do the right thing, always with honesty and transparency.', 'handshake', 1),
  ('Innovation', 'We embrace new ideas and continuous improvement.', 'lightbulb', 2),
  ('Client Centricity', 'Your success is our priority, in every solution.', 'star', 3),
  ('Collaboration', 'Together, we achieve more — with clients and each other.', 'users', 4),
  ('Excellence', 'We strive for quality in every detail, every time.', 'shield', 5);

-- 12. MILESTONES
INSERT INTO public.milestones (year, title, description, is_highlight, sort_order) VALUES
  ('2018', 'The Beginning', 'Thirumani IT Solutions founded in Chennai with a team of 5.', false, 1),
  ('2020', 'Expanding Horizons', 'Launched cloud & web services. Crossed 50+ projects.', false, 2),
  ('2022', 'Growing Global', 'Opened delivery support for UAE & USA clients. Team grew to 40+.', false, 3),
  ('2024', 'Recognition & Scale', '3+ projects delivered. Rated 4.8/5 by clients.', false, 4),
  ('2025', 'Innovation Focus', 'Launched AI, data & cybersecurity practices.', false, 5),
  ('2026', 'The Road Ahead', 'Expanding globally. Building smarter solutions for tomorrow.', true, 6);

-- 13. TEAM MEMBERS
INSERT INTO public.team_members (name, role, photo_url, linkedin_url, sort_order) VALUES
  ('Thirumani Vamsi', 'Founder & CEO', 'https://images.unsplash.com/photo-1560250097-0b93528c311a?auto=format&fit=crop&w=500&q=80', 'https://linkedin.com', 1),
  ('Vepanjeri Keerthisree Reddy', 'Chief Technology Officer', 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=500&q=80', 'https://linkedin.com', 2),
  ('Thirumani Sai Prasanth', 'Head of Delivery', 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=500&q=80', 'https://linkedin.com', 3),
  ('Anitha Desai', 'Client Success Director', 'https://images.unsplash.com/photo-1580489944761-15a19d654956?auto=format&fit=crop&w=500&q=80', 'https://linkedin.com', 4);

-- 14. FAQS
INSERT INTO public.faqs (question, answer, sort_order) VALUES
  ('How long does it take to get a response?', 'We typically respond to all inquiries within 24 business hours on working days. For urgent requirements, you can call us directly at +91 8885999948.', 1),
  ('What services does Thirumani IT Solutions offer?', 'We offer custom Web Development, Mobile App Development (iOS/Android/Flutter), UI/UX Design, E-commerce platforms, Cloud & DevOps, Digital Marketing, and Custom Enterprise Software.', 2),
  ('Do you provide support after project delivery?', 'Yes! Every package includes 1 to 6 months of complimentary post-launch support, along with optional ongoing maintenance and SLA plans for continuous updates and security monitoring.', 3),
  ('What is the estimated cost for my project?', 'Our website packages start from ₹9,999 and mobile app packages start from ₹24,999. Visit our Pricing page or send us your brief for an exact fixed-price proposal with zero hidden costs.', 4),
  ('Do you work with clients outside Vijayawada?', 'Absolutely. We serve clients across Chennai, Hyderabad, Bengaluru, pan-India, as well as global businesses in the UAE, UK, and USA via dedicated remote collaboration.', 5);

-- 15. BRAND SWATCHES
INSERT INTO public.brand_swatches (name, hex_code, usage_note, rgb_text, shades, is_gradient, sort_order) VALUES
  ('Ivory White', '#F8F6F0', 'Primary Background / Light', 'RGB 248 246 240', '["#FAF8F4", "#EFEAE0", "#DDD4C3", "#BFA98D"]'::jsonb, false, 1),
  ('Deep Navy', '#0F1B3D', 'Primary / Headings / Footer', 'RGB 15 27 61', '["#081028", "#0F1B3D", "#243970", "#4A64A1"]'::jsonb, false, 2),
  ('Royal Blue', '#2563EB', 'Accent / Interactive / Digital', 'RGB 37 99 235', '["#163EA0", "#2563EB", "#5587F2", "#93B4F8"]'::jsonb, false, 3),
  ('Gold', '#C9A24B', 'Luxury Accent / Highlights', 'RGB 201 162 75', '["#EED89E", "#D9B561", "#B78930", "#855E17"]'::jsonb, true, 4);
