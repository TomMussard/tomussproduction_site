-- ════════════════════════════════════════════════════════════════════
--  LE QG — le deuxième cerveau
--  Supabase > SQL Editor > New query > coller > Run
--  Sans risque : rien n'est effacé. Tes épisodes J15→J25 sont recopiés
--  dans la nouvelle table, avec leur date, donc rien ne se perd.
-- ════════════════════════════════════════════════════════════════════


-- ─────────────────────────────────────────────── 1. LES CONTENUS
-- Remplace qg_episodes. Une fiche par vidéo, datée : la série de
-- décembre, c'est juste les fiches de décembre. En janvier tu continues
-- avec les mêmes fiches, sans rien changer.

CREATE TABLE IF NOT EXISTS qg_contenus (
  id          TEXT PRIMARY KEY,
  jour        DATE    NOT NULL,
  titre       TEXT    NOT NULL DEFAULT '',
  hook        TEXT    NOT NULL DEFAULT '',
  script      TEXT    NOT NULL DEFAULT '',
  etat        TEXT    NOT NULL DEFAULT 'idee'
              CHECK (etat IN ('idee','ecrit','tourne','monte','poste')),
  reseaux     TEXT    NOT NULL DEFAULT 'IG,TT,YT',
  serie       TEXT    NOT NULL DEFAULT '',
  cadeau      TEXT    NOT NULL DEFAULT '',
  indice      TEXT    NOT NULL DEFAULT '',
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE qg_contenus ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "qg contenus" ON qg_contenus;
CREATE POLICY "qg contenus" ON qg_contenus FOR ALL USING (true) WITH CHECK (true);

CREATE INDEX IF NOT EXISTS qg_contenus_jour ON qg_contenus (jour);


-- ─────────────────────────────────────────────── 2. LES PROJETS

CREATE TABLE IF NOT EXISTS qg_projets (
  id          TEXT PRIMARY KEY,
  nom         TEXT    NOT NULL,
  genre       TEXT    NOT NULL DEFAULT 'perso'
              CHECK (genre IN ('client','produit','contenu','perso')),
  etat        TEXT    NOT NULL DEFAULT 'en_cours'
              CHECK (etat IN ('idee','en_cours','en_pause','fini')),
  prochaine   TEXT    NOT NULL DEFAULT '',
  echeance    DATE,
  notes       TEXT    NOT NULL DEFAULT '',
  ordre       INTEGER NOT NULL DEFAULT 0,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE qg_projets ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "qg projets" ON qg_projets;
CREATE POLICY "qg projets" ON qg_projets FOR ALL USING (true) WITH CHECK (true);


-- ─────────────────────────────────────────────── 3. REPRISE DES ÉPISODES
-- Les J15→J25 deviennent des contenus datés de décembre 2026.
-- ON CONFLICT DO NOTHING : relancer ce fichier ne crée pas de doublon.

INSERT INTO qg_contenus (id, jour, titre, hook, script, etat, serie, cadeau, indice)
SELECT
  'c-avent-' || lpad(e.jour::text, 2, '0'),
  make_date(2026, 12, e.jour),
  COALESCE(e.titre, ''),
  COALESCE(e.hook, ''),
  COALESCE(e.script, ''),
  CASE WHEN e.tourne THEN 'tourne' WHEN COALESCE(e.script,'') <> '' THEN 'ecrit' ELSE 'idee' END,
  'Calendrier de l''Avent',
  COALESCE(e.cadeau, ''),
  COALESCE(e.indice, '')
FROM qg_episodes e
ON CONFLICT (id) DO NOTHING;


-- ─────────────────────────────────────────────── 4. LES PROJETS DE DÉPART

INSERT INTO qg_projets (id, nom, genre, etat, prochaine, echeance, notes, ordre) VALUES
('p-cutzcup', 'CUT''Z CUP', 'contenu', 'en_cours',
 'Trancher les six décisions ouvertes du dossier, puis DM à Vicoss pour le jury',
 '2026-12-25',
 'Championnat de montage. Saison, pas one-shot. 3 épreuves, points F1 (10/7/5/3/1). Dossier de production complet déjà écrit. Annonce le 25 décembre à 18h.', 10),

('p-plugin', 'Plugin Premiere — auto-mix', 'produit', 'en_pause',
 'Reprendre le dev après le buzz Cut''Z Cup',
 NULL,
 'Annonce repoussée à janvier, volontairement, pour ne pas la noyer sous la Cup. Le seul vrai levier de revenu récurrent.', 20),

('p-kit', 'Kit du monteur freelance', 'produit', 'idee',
 'Écrire le sommaire et fixer le prix (19–29 €)',
 NULL,
 'Un week-end de boulot. Personne ne peut le copier : c''est ton expérience client, pas de la théorie. Le premier produit sert surtout à prouver que tu sais vendre et à construire la liste d''acheteurs.', 30),

('p-serie25', 'Série des 25 jours', 'contenu', 'en_cours',
 'Tourner et poster, 18h chaque soir jusqu''au 25',
 '2026-12-25',
 'Les abonnés montent même quand les vues sont faibles : 978 le 1er décembre, 1 146 le 11. Le levier n°1 reste le hook des deux premières secondes.', 40),

('p-pitchaddict', 'Pitch Addict', 'client', 'en_cours',
 'Pack Hack Foot livré — attendre le retour',
 NULL,
 'Pack VDEF collecté : 31 Go, 180 fichiers, tous vérifiés au hash. Jamais montrable dans mes propres vidéos.', 50),

('p-so24', 'SO24', 'client', 'en_pause',
 'Relancer pour les retours',
 NULL,
 'Jamais montrable dans mes propres vidéos.', 60),

('p-shop', 'Shop du site', 'produit', 'idee',
 'Brancher le premier produit une fois le kit écrit',
 NULL,
 'Ce que je ne vends pas, et c''est décidé : pas de formation montage (appris seul sur YouTube), pas de LUTs (je ne suis pas coloriste), pas de presets (je n''en utilise aucun), pas de packs SFX payants (ce sont des ressources gratuites que je centralise).', 70)
ON CONFLICT (id) DO NOTHING;
