-- ════════════════════════════════════════════════════════════════════
--  LE QG — tâches et idées
--  À exécuter une fois dans Supabase > SQL Editor > New query.
--  Ensuite tout se gère depuis le dashboard, onglet QG.
-- ════════════════════════════════════════════════════════════════════

CREATE TABLE IF NOT EXISTS qg_taches (
  id          TEXT PRIMARY KEY,
  texte       TEXT    NOT NULL,
  prio        SMALLINT NOT NULL DEFAULT 2 CHECK (prio BETWEEN 1 AND 3),
  duree       INTEGER NOT NULL DEFAULT 30,
  heure       TEXT,                       -- "HH:MM" si l'heure est fixée à la main
  ordre       INTEGER NOT NULL DEFAULT 0,
  fait        BOOLEAN NOT NULL DEFAULT false,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS qg_idees (
  id          TEXT PRIMARY KEY,
  texte       TEXT NOT NULL,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ── RLS : même réglage que les autres tables du site ──
ALTER TABLE qg_taches ENABLE ROW LEVEL SECURITY;
ALTER TABLE qg_idees  ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "rw taches" ON qg_taches;
CREATE POLICY "rw taches" ON qg_taches FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "rw idees" ON qg_idees;
CREATE POLICY "rw idees" ON qg_idees FOR ALL USING (true) WITH CHECK (true);

-- ════════════════════════════════════════════════════════════════════
--  Reprise de ce qui était dans l'ancien QG
-- ════════════════════════════════════════════════════════════════════

INSERT INTO qg_taches (id, texte, prio, duree, ordre, fait) VALUES
 ('t-j15-tourner', 'J15 — TOURNER : 3 techniques. Hook : « Squeezie, Inoxtag et Joyca utilisent tous les trois ces techniques pour que tu restes sur leurs vidéos. Et la troisième, presque personne ne la connaît. » 1) casser le rythme 2) le jump cut 3) les plans de réaction. Avant/après sur tes propres plans, jamais les leurs.', 1, 45, 10, false),
 ('t-j15-monter', 'J15 — MONTER + POSTER 18h. Le « jour 15 sur 25 » en légende seulement, jamais dans les 3 premières secondes.', 1, 90, 20, false),
 ('t-j16', 'J16 — Organiser un projet, des rushs à l''export (demandé par drakiill). Hook : « Un YouTubeur m''envoie 400 Go de rushs. Voilà comment je m''organise pour ne jamais rien perdre. » Cadeau : le modèle de dossiers vide.', 1, 120, 30, false),
 ('t-j17', 'J17 — Le setup et son prix réel. Hook : « Voilà tout le setup avec lequel je monte pour des YouTubeurs, et combien il coûte vraiment. » Le total gardé pour la fin. Cadeau : la liste avec les liens et les alternatives moins chères.', 1, 120, 40, false),
 ('t-discord-lien', 'BLOQUANT — donner le lien d''invitation Discord. Sans lui les cadeaux des J15, J16 et J17 n''ont nulle part où atterrir.', 1, 2, 50, false),
 ('t-j15-cadeau', 'J15 — CADEAU : déposer le rush brut sur le Discord, sans musique ni SFX sous licence.', 1, 15, 60, false),
 ('t-indices-jours', 'Corriger les vrais numéros de jour des 7 indices déjà sortis, depuis l''onglet Indices.', 2, 5, 70, false),
 ('t-so24', 'Retours vidéo SO24', 2, 60, 80, false),
 ('t-sfx', 'Envoyer le pack SFX aux 16 qui ont commenté', 2, 20, 90, false),
 ('t-vicos', 'DM Vicoss : jury invité de la Cut''Z Cup + sa prise pour le teaser', 2, 10, 100, false),
 ('t-batch', 'Samedi : tourner 5-6 épisodes d''avance, même lumière, hauts différents', 3, 180, 110, false),
 ('t-pitchaddict', 'Retours vidéo Pitch Addict', 1, 90, 200, true),
 ('t-18h', 'Passer la publication à 18h', 3, 10, 210, true),
 ('t-doubleposte', 'Plus de double post : une vidéo = une publication normale', 1, 5, 220, true)
ON CONFLICT (id) DO NOTHING;

INSERT INTO qg_idees (id, texte) VALUES
 ('i-teaser', 'TEASER CUT''Z CUP — plan cinématique seul au bureau, une notif « c''est quand le retour du concours ? », puis les appels qui s''enchaînent (mère, sœur, Pitch Addict), coupe sèche, silence, « Le 25. » Format pub Nike. Vertical ET horizontal.'),
 ('i-dossier', 'CUT''Z CUP — dossier prod. Saison 3 épreuves (janv/fév/mars), épreuve 1 = l''humain contre la machine. Manque : nature du lot, noms du jury, contraintes des épreuves libres.'),
 ('i-da', 'DA CUT''Z CUP — codes du sport télévisé (F1, Ligue 1), pas esport. Logo-mot, trophée, palette, et le mobilier de stream : bandeau de classement, chrono plein écran, carte VS.'),
 ('i-transitions', '3 transitions qui font pro sans plugin — raccord de mouvement, whip pan (Transformation, angle d''obturation 360), transition par masque'),
 ('i-reglages', '3 réglages Premiere à changer dès l''installation'),
 ('i-sons', '3 sons que tous les YouTubeurs utilisent, et où les trouver gratuitement'),
 ('i-pitchaddict', 'Refaire les effets de Pitch Addict sur mes propres plans (jamais leurs images)'),
 ('i-8h', 'Comment on monte une vidéo YouTube — 8h de montage en 40 secondes, chrono à l''écran')
ON CONFLICT (id) DO NOTHING;
