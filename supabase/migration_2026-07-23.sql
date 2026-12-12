-- ============================================================
-- TIEcon Match-a-Thon: sub-categories, sequential IDs, website field
-- Run in Supabase SQL Editor. Idempotent / safe to re-run.
-- ============================================================

-- ============================================================
-- 1. Sub-category taxonomy for "Secondary Industry Type"
-- ============================================================
CREATE TABLE IF NOT EXISTS tie_industry_subcategories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  parent_industry_type_id uuid NOT NULL REFERENCES tie_industry_types(id),
  name text NOT NULL,
  is_active boolean DEFAULT true
);

-- New tables on this project inherit broad default privileges for anon/
-- authenticated (the same Supabase default-privilege gotcha that caused
-- world-writable tables on other apps - see postgres_rls_gotchas memory).
-- Lock this one down to match its sibling tie_industry_types: public can
-- only read it, never write to it.
REVOKE ALL ON tie_industry_subcategories FROM anon, authenticated;
GRANT SELECT ON tie_industry_subcategories TO anon, authenticated;

-- Drop the old FK that pointed secondary_industry_type_id at
-- tie_industry_types (from the previous migration) - it now points at
-- tie_industry_subcategories instead. Looked up dynamically so we don't
-- need to know the auto-generated constraint name.
DO $$
DECLARE
  cname text;
BEGIN
  SELECT tc.constraint_name INTO cname
  FROM information_schema.table_constraints tc
  JOIN information_schema.key_column_usage kcu ON tc.constraint_name = kcu.constraint_name
  WHERE tc.table_name = 'tie_industries'
    AND kcu.column_name = 'secondary_industry_type_id'
    AND tc.constraint_type = 'FOREIGN KEY';
  IF cname IS NOT NULL THEN
    EXECUTE format('ALTER TABLE tie_industries DROP CONSTRAINT %I', cname);
  END IF;
END $$;
-- Note: secondary_industry_type_id is left as a plain uuid column (no new
-- FK re-added) - it now holds ids from tie_industry_subcategories.

-- Seed sub-categories. Uses subqueries on tie_industry_types.name so no
-- hardcoded UUIDs are needed. Draft taxonomy - edit freely afterward.
INSERT INTO tie_industry_subcategories (parent_industry_type_id, name)
SELECT t.id, v.name
FROM (VALUES
  ('Aerospace, Aviation & SpaceTech', 'Aircraft Components & MRO'),
  ('Aerospace, Aviation & SpaceTech', 'Satellite & Space Systems'),
  ('Aerospace, Aviation & SpaceTech', 'Airport & Ground Services'),
  ('Aerospace, Aviation & SpaceTech', 'Avionics & Navigation'),
  ('Aerospace, Aviation & SpaceTech', 'Drone & UAV Technology'),

  ('Agriculture & Food Processing', 'Crop & Farm Inputs'),
  ('Agriculture & Food Processing', 'Food Processing & Packaging'),
  ('Agriculture & Food Processing', 'Dairy & Livestock'),
  ('Agriculture & Food Processing', 'Cold Chain & Storage'),
  ('Agriculture & Food Processing', 'AgriTech & Precision Farming'),

  ('All / Cross Industry', 'General Cross-Sector Solutions'),
  ('All / Cross Industry', 'Multi-Industry Consulting'),
  ('All / Cross Industry', 'Shared Services / BPO'),

  ('Automotive & EV', 'EV Components & Battery Tech'),
  ('Automotive & EV', 'Auto Parts Manufacturing'),
  ('Automotive & EV', 'Vehicle Assembly & OEM'),
  ('Automotive & EV', 'Charging Infrastructure'),
  ('Automotive & EV', 'Automotive Aftermarket & Service'),

  ('BioTech', 'Genomics & Diagnostics'),
  ('BioTech', 'Bioinformatics'),
  ('BioTech', 'Agricultural Biotech'),
  ('BioTech', 'Industrial Biotech'),
  ('BioTech', 'Biotech R&D Services'),

  ('Chemical & Petrochemical', 'Specialty Chemicals'),
  ('Chemical & Petrochemical', 'Petrochemical Refining'),
  ('Chemical & Petrochemical', 'Industrial Gases'),
  ('Chemical & Petrochemical', 'Polymers & Plastics'),
  ('Chemical & Petrochemical', 'Chemical Distribution'),

  ('Construction & Infrastructure', 'Civil Construction'),
  ('Construction & Infrastructure', 'Real Estate Development'),
  ('Construction & Infrastructure', 'Building Materials'),
  ('Construction & Infrastructure', 'Infrastructure & PropTech'),
  ('Construction & Infrastructure', 'Urban Planning & Design'),

  ('Defence & Aerospace', 'Defence Manufacturing'),
  ('Defence & Aerospace', 'Military Electronics'),
  ('Defence & Aerospace', 'Homeland Security'),
  ('Defence & Aerospace', 'Defence R&D'),
  ('Defence & Aerospace', 'Naval & Maritime Systems'),

  ('Education & EdTech', 'K-12 EdTech'),
  ('Education & EdTech', 'Higher Education Platforms'),
  ('Education & EdTech', 'Skill Development & Vocational Training'),
  ('Education & EdTech', 'Test Prep & Assessment'),
  ('Education & EdTech', 'Corporate Learning (L&D)'),

  ('Energy & Renewables', 'Solar Energy'),
  ('Energy & Renewables', 'Wind Energy'),
  ('Energy & Renewables', 'Battery & Energy Storage'),
  ('Energy & Renewables', 'Power Distribution & Grid Tech'),
  ('Energy & Renewables', 'Energy Efficiency Solutions'),

  ('Fashion & Lifestyle', 'Apparel Design & Manufacturing'),
  ('Fashion & Lifestyle', 'Footwear & Accessories'),
  ('Fashion & Lifestyle', 'Beauty & Personal Care'),
  ('Fashion & Lifestyle', 'Lifestyle E-commerce'),
  ('Fashion & Lifestyle', 'Fashion Retail Tech'),

  ('Healthcare & Medical Devices', 'Medical Devices & Equipment'),
  ('Healthcare & Medical Devices', 'Hospital & Clinical Services'),
  ('Healthcare & Medical Devices', 'Diagnostics & Pathology'),
  ('Healthcare & Medical Devices', 'Digital Health / HealthTech'),
  ('Healthcare & Medical Devices', 'Pharma Distribution'),

  ('IT & Software / SaaS', 'Enterprise SaaS'),
  ('IT & Software / SaaS', 'AI/ML & Data Analytics'),
  ('IT & Software / SaaS', 'Cybersecurity'),
  ('IT & Software / SaaS', 'Cloud & Infrastructure'),
  ('IT & Software / SaaS', 'IT Consulting & Services'),

  ('Logistics & Supply Chain', 'Freight & Transportation'),
  ('Logistics & Supply Chain', 'Warehousing & Fulfilment'),
  ('Logistics & Supply Chain', 'Last-Mile Delivery'),
  ('Logistics & Supply Chain', 'Supply Chain Tech'),
  ('Logistics & Supply Chain', 'Customs & Trade Compliance'),

  ('Manufacturing & Engineering', 'Industrial Automation'),
  ('Manufacturing & Engineering', 'Precision Engineering'),
  ('Manufacturing & Engineering', 'Tooling & Machining'),
  ('Manufacturing & Engineering', 'Electrical & Electronics Manufacturing'),
  ('Manufacturing & Engineering', 'Contract Manufacturing (OEM/ODM)'),

  ('Mining & Industrial Services', 'Mineral Extraction'),
  ('Mining & Industrial Services', 'Industrial Equipment & MRO'),
  ('Mining & Industrial Services', 'Mining Safety & Compliance'),
  ('Mining & Industrial Services', 'Quarrying & Aggregates'),
  ('Mining & Industrial Services', 'Industrial Consulting'),

  ('Packaging', 'Flexible Packaging'),
  ('Packaging', 'Rigid & Corrugated Packaging'),
  ('Packaging', 'Sustainable / Eco Packaging'),
  ('Packaging', 'Packaging Machinery'),
  ('Packaging', 'Labeling & Printing'),

  ('Pharmaceutical & Biotech', 'Drug Manufacturing (API/Formulation)'),
  ('Pharmaceutical & Biotech', 'Clinical Research & Trials'),
  ('Pharmaceutical & Biotech', 'Pharma Packaging'),
  ('Pharmaceutical & Biotech', 'Nutraceuticals'),
  ('Pharmaceutical & Biotech', 'Regulatory Affairs'),

  ('Retail & FMCG', 'Grocery & Supermarket Retail'),
  ('Retail & FMCG', 'FMCG Manufacturing'),
  ('Retail & FMCG', 'E-commerce & D2C'),
  ('Retail & FMCG', 'Retail Technology (POS/Inventory)'),
  ('Retail & FMCG', 'Consumer Brand Marketing'),

  ('Textile & Apparel', 'Yarn & Fabric Manufacturing'),
  ('Textile & Apparel', 'Garment Manufacturing'),
  ('Textile & Apparel', 'Textile Machinery'),
  ('Textile & Apparel', 'Technical & Industrial Textiles'),
  ('Textile & Apparel', 'Textile Exports'),

  ('Toys & Consumer Products', 'Toy Manufacturing'),
  ('Toys & Consumer Products', 'Consumer Electronics & Gadgets'),
  ('Toys & Consumer Products', 'Household Products'),
  ('Toys & Consumer Products', 'Baby & Kids Products'),
  ('Toys & Consumer Products', 'Consumer Product Design'),

  ('Water & Environment', 'Water Treatment & Purification'),
  ('Water & Environment', 'Wastewater Management'),
  ('Water & Environment', 'Environmental Consulting'),
  ('Water & Environment', 'Waste-to-Energy'),
  ('Water & Environment', 'Sustainability & ESG Services')
) AS v(parent_name, name)
JOIN tie_industry_types t ON t.name = v.parent_name
WHERE NOT EXISTS (
  SELECT 1 FROM tie_industry_subcategories s
  WHERE s.parent_industry_type_id = t.id AND s.name = v.name
);

-- ============================================================
-- 2. Sequential human-readable registration IDs (TS0001 / TI0001)
-- ============================================================
CREATE SEQUENCE IF NOT EXISTS tie_startup_reg_seq START 1;
CREATE SEQUENCE IF NOT EXISTS tie_industry_reg_seq START 1;

ALTER TABLE tie_experts ADD COLUMN IF NOT EXISTS reg_id text;
ALTER TABLE tie_industries ADD COLUMN IF NOT EXISTS reg_id text;

CREATE OR REPLACE FUNCTION set_startup_reg_id() RETURNS trigger AS $$
BEGIN
  IF NEW.reg_id IS NULL THEN
    NEW.reg_id := 'TS' || lpad(nextval('tie_startup_reg_seq')::text, 4, '0');
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_set_startup_reg_id ON tie_experts;
CREATE TRIGGER trg_set_startup_reg_id
  BEFORE INSERT ON tie_experts
  FOR EACH ROW EXECUTE FUNCTION set_startup_reg_id();

CREATE OR REPLACE FUNCTION set_industry_reg_id() RETURNS trigger AS $$
BEGIN
  IF NEW.reg_id IS NULL THEN
    NEW.reg_id := 'TI' || lpad(nextval('tie_industry_reg_seq')::text, 4, '0');
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_set_industry_reg_id ON tie_industries;
CREATE TRIGGER trg_set_industry_reg_id
  BEFORE INSERT ON tie_industries
  FOR EACH ROW EXECUTE FUNCTION set_industry_reg_id();

-- The Aug-1 lockdown column-grants anon SELECT to only id/status on these
-- two tables (protects registrant PII from the public). The registration
-- forms now read back reg_id right after insert to show "TS0001" etc on
-- the receipt - grant just that one extra column, same narrow pattern.
GRANT SELECT (reg_id) ON tie_experts TO anon;
GRANT SELECT (reg_id) ON tie_industries TO anon;

-- ============================================================
-- 3. Website field (separate from LinkedIn now)
-- ============================================================
ALTER TABLE tie_experts ADD COLUMN IF NOT EXISTS website_url text;
ALTER TABLE tie_industries ADD COLUMN IF NOT EXISTS website_url text;

-- ============================================================
-- 4. Move Timeline / Budget Range from Industry registration to the
-- Challenge submission form (tie_problems) - they belong with the
-- challenge, not the org profile. The columns on tie_industries from
-- the previous migration are left in place (unused) rather than
-- dropped, to avoid any data-loss risk.
-- ============================================================
ALTER TABLE tie_problems ADD COLUMN IF NOT EXISTS timeline text;
ALTER TABLE tie_problems ADD COLUMN IF NOT EXISTS budget_range text;

-- ============================================================
-- Verify after running:
--   select count(*) from tie_industry_subcategories;  -- expect ~108
--   select parent_industry_type_id, name from tie_industry_subcategories order by 1 limit 10;
--   select reg_id from tie_experts order by reg_id desc nulls last limit 5;
--   select reg_id from tie_industries order by reg_id desc nulls last limit 5;
-- ============================================================
