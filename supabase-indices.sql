-- ════════════════════════════════════════════════════════════════════
--  LES INDICES DU CALENDRIER DE L'AVENT
--  À exécuter une seule fois dans Supabase > SQL Editor > New query.
--  Ensuite le dashboard écrit dedans et indices.html le lit.
-- ════════════════════════════════════════════════════════════════════

CREATE TABLE IF NOT EXISTS site_indices (
  id          BIGSERIAL PRIMARY KEY,
  jour        SMALLINT NOT NULL UNIQUE CHECK (jour BETWEEN 1 AND 25),
  type        TEXT     NOT NULL DEFAULT 'lettre' CHECK (type IN ('lettre','mot')),
  valeur      TEXT     NOT NULL,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ── RLS : même réglage que site_videos et les autres tables du site ──
ALTER TABLE site_indices ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "public read indices" ON site_indices;
CREATE POLICY "public read indices" ON site_indices FOR SELECT USING (true);

DROP POLICY IF EXISTS "anon write indices" ON site_indices;
CREATE POLICY "anon write indices" ON site_indices FOR ALL USING (true) WITH CHECK (true);

-- ── Les sept indices déjà sortis ──
-- Les numéros de jour sont à vérifier : ils ont été placés au hasard.
-- Tu peux les corriger directement depuis le dashboard après coup.
INSERT INTO site_indices (jour, type, valeur) VALUES
  (1, 'mot',    'Trophée'),
  (2, 'mot',    'Stream'),
  (3, 'lettre', 'C'),
  (4, 'lettre', 'U'),
  (5, 'lettre', 'P'),
  (6, 'lettre', 'Z'),
  (7, 'lettre', 'T')
ON CONFLICT (jour) DO NOTHING;
