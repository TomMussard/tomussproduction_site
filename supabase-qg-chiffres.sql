-- ════════════════════════════════════════════════════════════════════
--  LE QG — les chiffres de chaque vidéo
--  Supabase > SQL Editor > New query > coller > Run
--  Ajoute seulement des colonnes vides à qg_contenus. Rien n'est touché.
-- ════════════════════════════════════════════════════════════════════

ALTER TABLE qg_contenus ADD COLUMN IF NOT EXISTS ig_vues    INTEGER;
ALTER TABLE qg_contenus ADD COLUMN IF NOT EXISTS ig_likes   INTEGER;
ALTER TABLE qg_contenus ADD COLUMN IF NOT EXISTS tt_vues    INTEGER;
ALTER TABLE qg_contenus ADD COLUMN IF NOT EXISTS yt_vues    INTEGER;
ALTER TABLE qg_contenus ADD COLUMN IF NOT EXISTS abos_gagnes INTEGER;
ALTER TABLE qg_contenus ADD COLUMN IF NOT EXISTS discord    INTEGER;

-- Les adresses des trois posts : c'est ce qui permet au relevé
-- automatique de retrouver la bonne vidéo sur chaque réseau.
ALTER TABLE qg_contenus ADD COLUMN IF NOT EXISTS ig_url     TEXT NOT NULL DEFAULT '';
ALTER TABLE qg_contenus ADD COLUMN IF NOT EXISTS tt_url     TEXT NOT NULL DEFAULT '';
ALTER TABLE qg_contenus ADD COLUMN IF NOT EXISTS yt_url     TEXT NOT NULL DEFAULT '';

-- Quand les chiffres ont été relevés pour la dernière fois.
ALTER TABLE qg_contenus ADD COLUMN IF NOT EXISTS releve_at  TIMESTAMPTZ;
