-- ============================================================================
-- THIRUMANI IT SOLUTIONS — Supabase Database Firewall & Security Hardening
-- Run this ONCE in Supabase Dashboard -> SQL Editor (after supabase_setup.sql)
-- ============================================================================
-- What this firewall enforces at the PostgreSQL database layer:
--   1. Strict least-privilege table grants (no anon UPDATE/DELETE/TRUNCATE)
--   2. Zero public READ on customer lead tables (blocks scraping emails/phones)
--   3. Strict server-side input validation & XSS/HTML-tag blocking constraints
--   4. Case-insensitive unique email index on newsletter_subscribers
--   5. Server-side anti-spam & DDoS flood rate-limiting triggers
--   6. Private security_audit_logs table for monitoring blocked abuse attempts
-- ============================================================================

-- 1. PRIVATE SECURITY AUDIT LOGS (Readable ONLY by project owner / service_role)
CREATE TABLE IF NOT EXISTS public.security_audit_logs (
  id BIGSERIAL PRIMARY KEY,
  event_type TEXT NOT NULL,
  target_table TEXT NOT NULL,
  identifier TEXT NOT NULL DEFAULT '',
  detail TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.security_audit_logs ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.security_audit_logs FROM anon, authenticated;

-- 2. STRICT LEAST-PRIVILEGE PERMISSIONS ON ALL TABLES
DO $$
DECLARE
  cms_table TEXT;
  cms_tables TEXT[] := ARRAY[
    'site_settings', 'page_contents', 'trusted_brands', 'services',
    'process_steps', 'portfolio_projects', 'pricing_plans', 'blog_posts',
    'testimonials', 'about_missions', 'core_values', 'milestones',
    'team_members', 'faqs', 'brand_swatches'
  ];
  form_table TEXT;
  form_tables TEXT[] := ARRAY[
    'quote_requests', 'contact_messages', 'newsletter_subscribers'
  ];
BEGIN
  -- CMS content tables: READ ONLY for anon/authenticated
  FOREACH cms_table IN ARRAY cms_tables LOOP
    EXECUTE format('REVOKE ALL ON TABLE public.%I FROM anon, authenticated;', cms_table);
    EXECUTE format('GRANT SELECT ON TABLE public.%I TO anon, authenticated;', cms_table);
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY;', cms_table);
    EXECUTE format('ALTER TABLE public.%I FORCE ROW LEVEL SECURITY;', cms_table);
  END LOOP;

  -- Lead/submission tables: INSERT ONLY for anon/authenticated (NO SELECT/UPDATE/DELETE!)
  -- Prevents attackers from scraping customer emails, phone numbers, or messages.
  FOREACH form_table IN ARRAY form_tables LOOP
    EXECUTE format('REVOKE ALL ON TABLE public.%I FROM anon, authenticated;', form_table);
    EXECUTE format('GRANT INSERT ON TABLE public.%I TO anon, authenticated;', form_table);
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY;', form_table);
    EXECUTE format('ALTER TABLE public.%I FORCE ROW LEVEL SECURITY;', form_table);
    EXECUTE format('DROP POLICY IF EXISTS "No public read %s" ON public.%I;', form_table, form_table);
    EXECUTE format('DROP POLICY IF EXISTS "Public insert %s" ON public.%I;', form_table, form_table);
    EXECUTE format('CREATE POLICY "Public insert %s" ON public.%I FOR INSERT TO anon, authenticated WITH CHECK (true);', form_table, form_table);
  END LOOP;
END $$;

-- Grant sequence usage strictly so INSERT auto-increment IDs succeed
GRANT USAGE, SELECT ON SEQUENCE public.quote_requests_id_seq TO anon, authenticated;
GRANT USAGE, SELECT ON SEQUENCE public.contact_messages_id_seq TO anon, authenticated;
GRANT USAGE, SELECT ON SEQUENCE public.newsletter_subscribers_id_seq TO anon, authenticated;

-- 3. SERVER-SIDE INPUT VALIDATION & ANTI-XSS CHECK CONSTRAINTS
-- Quote requests
ALTER TABLE public.quote_requests
  DROP CONSTRAINT IF EXISTS chk_quote_name_len,
  DROP CONSTRAINT IF EXISTS chk_quote_phone_len,
  DROP CONSTRAINT IF EXISTS chk_quote_email_fmt,
  DROP CONSTRAINT IF EXISTS chk_quote_brief_len,
  DROP CONSTRAINT IF EXISTS chk_quote_no_xss;

ALTER TABLE public.quote_requests
  ADD CONSTRAINT chk_quote_name_len
    CHECK (char_length(btrim(full_name)) BETWEEN 2 AND 120),
  ADD CONSTRAINT chk_quote_phone_len
    CHECK (char_length(btrim(phone)) BETWEEN 7 AND 25 AND phone ~ '^[0-9+\-\s()]+$'),
  ADD CONSTRAINT chk_quote_email_fmt
    CHECK (char_length(email) <= 160 AND email ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$'),
  ADD CONSTRAINT chk_quote_brief_len
    CHECK (char_length(project_brief) <= 1000),
  ADD CONSTRAINT chk_quote_no_xss
    CHECK (
      full_name !~* '(<\s*(script|iframe|object|embed|svg|img)|javascript:|on[a-z]+\s*=)'
      AND project_brief !~* '(<\s*(script|iframe|object|embed|svg|img)|javascript:|on[a-z]+\s*=)'
    );

-- Contact messages
ALTER TABLE public.contact_messages
  DROP CONSTRAINT IF EXISTS chk_contact_name_len,
  DROP CONSTRAINT IF EXISTS chk_contact_phone_len,
  DROP CONSTRAINT IF EXISTS chk_contact_email_fmt,
  DROP CONSTRAINT IF EXISTS chk_contact_msg_len,
  DROP CONSTRAINT IF EXISTS chk_contact_agreed,
  DROP CONSTRAINT IF EXISTS chk_contact_no_xss;

ALTER TABLE public.contact_messages
  ADD CONSTRAINT chk_contact_name_len
    CHECK (char_length(btrim(full_name)) BETWEEN 2 AND 120),
  ADD CONSTRAINT chk_contact_phone_len
    CHECK (char_length(btrim(phone)) BETWEEN 7 AND 25 AND phone ~ '^[0-9+\-\s()]+$'),
  ADD CONSTRAINT chk_contact_email_fmt
    CHECK (char_length(email) <= 160 AND email ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$'),
  ADD CONSTRAINT chk_contact_msg_len
    CHECK (char_length(btrim(message)) BETWEEN 5 AND 500),
  ADD CONSTRAINT chk_contact_agreed
    CHECK (agreed_terms = true),
  ADD CONSTRAINT chk_contact_no_xss
    CHECK (
      full_name !~* '(<\s*(script|iframe|object|embed|svg|img)|javascript:|on[a-z]+\s*=)'
      AND message !~* '(<\s*(script|iframe|object|embed|svg|img)|javascript:|on[a-z]+\s*=)'
    );

-- Newsletter subscribers
ALTER TABLE public.newsletter_subscribers
  DROP CONSTRAINT IF EXISTS chk_newsletter_email_fmt;

ALTER TABLE public.newsletter_subscribers
  ADD CONSTRAINT chk_newsletter_email_fmt
    CHECK (char_length(email) <= 160 AND email ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$');

-- Prevent duplicate newsletter spam (case-insensitive)
CREATE UNIQUE INDEX IF NOT EXISTS idx_newsletter_unique_email_lower
  ON public.newsletter_subscribers (LOWER(btrim(email)));

-- Speed up rate-limit lookups
CREATE INDEX IF NOT EXISTS idx_quote_requests_created_email
  ON public.quote_requests (LOWER(email), created_at DESC);
CREATE INDEX IF NOT EXISTS idx_contact_messages_created_email
  ON public.contact_messages (LOWER(email), created_at DESC);
CREATE INDEX IF NOT EXISTS idx_newsletter_created
  ON public.newsletter_subscribers (created_at DESC);

-- 4. SERVER-SIDE ANTI-FLOOD / RATE-LIMIT FIREWALL TRIGGER
CREATE OR REPLACE FUNCTION public.enforce_submission_firewall()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  recent_same_email INTEGER := 0;
  recent_global_count INTEGER := 0;
  norm_email TEXT := LOWER(btrim(COALESCE(NEW.email, '')));
BEGIN
  -- Normalize email & strip leading/trailing whitespace
  NEW.email := norm_email;

  -- Check per-email rate limit (max 3 submissions per 10 minutes per table)
  IF TG_TABLE_NAME = 'quote_requests' THEN
    SELECT COUNT(*) INTO recent_same_email
    FROM public.quote_requests
    WHERE LOWER(email) = norm_email
      AND created_at > NOW() - INTERVAL '10 minutes';

    SELECT COUNT(*) INTO recent_global_count
    FROM public.quote_requests
    WHERE created_at > NOW() - INTERVAL '5 minutes';

  ELSIF TG_TABLE_NAME = 'contact_messages' THEN
    SELECT COUNT(*) INTO recent_same_email
    FROM public.contact_messages
    WHERE LOWER(email) = norm_email
      AND created_at > NOW() - INTERVAL '10 minutes';

    SELECT COUNT(*) INTO recent_global_count
    FROM public.contact_messages
    WHERE created_at > NOW() - INTERVAL '5 minutes';

  ELSIF TG_TABLE_NAME = 'newsletter_subscribers' THEN
    SELECT COUNT(*) INTO recent_global_count
    FROM public.newsletter_subscribers
    WHERE created_at > NOW() - INTERVAL '5 minutes';
  END IF;

  IF recent_same_email >= 3 THEN
    INSERT INTO public.security_audit_logs (event_type, target_table, identifier, detail)
    VALUES ('RATE_LIMIT_EMAIL', TG_TABLE_NAME, norm_email, 'Blocked >3 submissions in 10 minutes');
    RAISE EXCEPTION 'Too many requests. Please wait a few minutes before submitting again.'
      USING ERRCODE = 'P0001';
  END IF;

  IF recent_global_count >= 30 THEN
    INSERT INTO public.security_audit_logs (event_type, target_table, identifier, detail)
    VALUES ('FLOOD_PROTECTION', TG_TABLE_NAME, norm_email, 'Blocked global flood (>30 inserts / 5 min)');
    RAISE EXCEPTION 'Service temporarily busy. Please try again in a few minutes.'
      USING ERRCODE = 'P0001';
  END IF;

  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.enforce_submission_firewall() FROM PUBLIC;

DROP TRIGGER IF EXISTS trg_firewall_quote_requests ON public.quote_requests;
CREATE TRIGGER trg_firewall_quote_requests
  BEFORE INSERT ON public.quote_requests
  FOR EACH ROW EXECUTE FUNCTION public.enforce_submission_firewall();

DROP TRIGGER IF EXISTS trg_firewall_contact_messages ON public.contact_messages;
CREATE TRIGGER trg_firewall_contact_messages
  BEFORE INSERT ON public.contact_messages
  FOR EACH ROW EXECUTE FUNCTION public.enforce_submission_firewall();

DROP TRIGGER IF EXISTS trg_firewall_newsletter ON public.newsletter_subscribers;
CREATE TRIGGER trg_firewall_newsletter
  BEFORE INSERT ON public.newsletter_subscribers
  FOR EACH ROW EXECUTE FUNCTION public.enforce_submission_firewall();
