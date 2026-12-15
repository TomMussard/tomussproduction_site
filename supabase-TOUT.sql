-- ════════════════════════════════════════════════════════════════════
--  TOMUSS PRODUCTION — tout le QG en une seule fois
--  Supabase > SQL Editor > New query > coller > Run
--  Sans risque : rien n'est effacé, tout est CREATE IF NOT EXISTS.
-- ════════════════════════════════════════════════════════════════════



-- ─────────────────────────────────────────────── supabase-indices.sql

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


-- ─────────────────────────────────────────────── supabase-qg.sql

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


-- ─────────────────────────────────────────────── supabase-qg-episodes.sql

CREATE TABLE IF NOT EXISTS qg_episodes (
  jour    SMALLINT PRIMARY KEY CHECK (jour BETWEEN 1 AND 25),
  titre   TEXT NOT NULL,
  hook    TEXT,
  script  TEXT,
  cadeau  TEXT,
  indice  TEXT,
  tourne  BOOLEAN NOT NULL DEFAULT false
);

ALTER TABLE qg_episodes ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rw episodes" ON qg_episodes;
CREATE POLICY "rw episodes" ON qg_episodes FOR ALL USING (true) WITH CHECK (true);

INSERT INTO qg_episodes (jour, titre, hook, script, cadeau, indice) VALUES

(15, '3 techniques que Squeezie, Inoxtag et Joyca utilisent',
 'Squeezie, Inoxtag et Joyca utilisent tous les trois ces techniques pour que tu restes sur leurs vidéos. Et la troisième, presque personne ne la connaît.',
'1 — CASSER LE RYTHME
« Tout le monde te dit de monter vite. Mais si tout va vite, ton cerveau s''habitue et il décroche. Le secret, c''est de casser le rythme : une pause, un silence, une vanne qui tombe à plat. »
→ Avant/après : une séquence rapide d''un bout à l''autre, puis la même avec une vraie pause.

2 — LE JUMP CUT
« Ensuite, le jump cut. Tu enlèves les respirations et les "euh", tu gardes juste ce qui compte. Regarde la différence. »
→ Avant/après sur ton propre rush.

3 — LES PLANS DE RÉACTION
« Et la troisième, je l''utilise sur toutes les vidéos que je monte pour des YouTubeurs. Quand quelqu''un parle, ne reste pas sur lui. Montre celui qui écoute. Sa réaction fait souvent plus rire que la vanne elle-même. »

FIN
« Le rush de cette vidéo est sur mon Discord, gratuit. Monte-le avec ces trois techniques, poste ton montage, je les corrige. »

Le « jour 15 sur 25 » va en légende, jamais à l''oral.',
 'Le rush brut de l''épisode sur le Discord, sans musique ni SFX sous licence.',
 'Un chronomètre posé sur le bureau, visible deux secondes, jamais commenté.'),

(16, 'Organiser un projet, des rushs à l''export',
 'Un YouTubeur m''envoie 400 Go de rushs. Voilà comment je m''organise pour ne jamais rien perdre.',
'1 — UN DOSSIER PAR TYPE, JAMAIS RIEN À LA RACINE
« RUSHS, MIC, SFX, AFTER, EXPORT. Cinq dossiers, toujours les mêmes, sur tous mes projets. Le jour où un client me redemande un fichier huit mois après, je le retrouve en dix secondes. »
→ Montre ton arborescence réelle à l''écran.

2 — LE NOMMAGE DES VERSIONS
« V1, V2, VDEF. Jamais VDEF_final, jamais VDEF_final_2, jamais VDEF_vraiment_final. Si tu en es là, c''est que tu as perdu le fil, et ton client aussi. »

3 — CE QUE PERSONNE NE FAIT
« Le dossier EXPORT ne contient que ce qui part au client. Rien d''autre. Pas de test, pas de brouillon. Comme ça, quand tu livres, tu ne te trompes jamais de fichier. »

FIN
« Mon modèle de dossiers vide est sur le Discord. Tu le dupliques à chaque nouveau client et tu n''y penses plus. »

Le numéro du jour en légende.',
 'Le modèle de dossiers vide, à dupliquer pour chaque nouveau client.',
 'Dans l''arborescence montrée à l''écran, un dossier SAISON 1 qui traîne au milieu.'),

(17, 'Le setup, et ce qu''il coûte vraiment',
 'Voilà tout le setup avec lequel je monte pour des YouTubeurs. Et combien il coûte vraiment.',
'LA RÈGLE DU MONTAGE : tu annonces le prix de chaque élément au fur et à mesure, et tu gardes le TOTAL pour la toute fin. C''est la boucle ouverte, c''est elle qui fait rester.

À ÉNUMÉRER, avec le prix à l''écran sur chacun :
- Le PC, et sa config
- Le double écran
- Le casque Beyerdynamic DT 770 Pro
- La souris
- Le clavier
- Le matériel de tournage : le Sony A7III, les DJI

À chaque élément, une phrase courte sur POURQUOI celui-là, pas un autre. Un prix sans raison n''intéresse personne.

FIN
« Total : [le chiffre]. Et pour chaque élément, j''ai mis sur le Discord la version moins chère que je conseillerais à quelqu''un qui débute. Parce que tu n''as pas besoin de ça pour commencer. »

Cette dernière phrase est importante : elle évite que la vidéo passe pour de l''étalage.

Le numéro du jour en légende.',
 'La liste complète avec les liens, et pour chaque élément l''alternative moins chère pour débuter.',
 'Sur le bureau, une feuille avec trois cases cochées : janvier, février, mars.'),

(18, 'CapCut contre Premiere, la même vidéo montée deux fois',
 'On me dit tout le temps que CapCut suffit. Alors j''ai monté la même vidéo sur les deux.',
'STRUCTURE
Commence par les TROIS CHOSES QUE CAPCUT FAIT AUSSI BIEN. C''est l''honnêteté qui retient — personne n''attend ça d''un mec sur Premiere.
Puis les DEUX CHOSES qu''il ne peut pas faire.

FIN
« Si tu montes sur CapCut, t''as pas besoin de Premiere. Sauf si tu veux être payé pour. »

C''est ta vidéo la plus grand public de la série, et elle t''a été demandée en commentaire par Mickeyedit.',
 'Le projet CapCut de la vidéo, à ouvrir et à démonter.',
 'Un objet numéroté 3 bien visible dans le fond.'),

(19, 'Une vidéo YouTube de 20 minutes vue de l''intérieur',
 'Aucune parole les deux premières secondes : la timeline qui défile plein cadre. Puis « ça, c''est 20 minutes de YouTube vues de l''intérieur ».',
'TROIS ARRÊTS SUR LA TIMELINE
- Là où il y a quarante pistes empilées
- Là où il n''y a rien, parce que le silence était le bon choix
- Le plan qui t''a pris trois heures

FIN
« Le plan qui m''a pris le plus de temps, personne ne le remarque. C''est ça, le métier. »

C''est le format de ta TikTok à 200 500 vues, que tu n''as jamais refait.',
 'Ton modèle de séquence Premiere, pistes nommées et rangées.',
 'Dans la timeline, un marqueur nommé J1 qui n''a rien à faire là.'),

(20, 'Un montage à 10 € contre un montage à 500 €',
 'J''ai fait monter la même vidéo à 10 euros et à 500 euros. La différence n''est pas celle que tu crois.',
'STRUCTURE
Montre le 10 € d''abord, et surtout NE LE MASSACRE PAS. Il est correct. C''est ça qui intrigue.
Puis le 500 €. La différence n''est pas le nombre d''effets : c''est le rythme et les silences.

FIN
« Le monteur à 10 euros n''est pas mauvais. Il est payé pour faire 10 euros de travail. »',
 'Ta grille de tarifs réelle, celle que tu envoies aux clients.',
 'Sur la facture à l''écran, une ligne « Saison 1 — épreuve 1 ».'),

(21, 'Une heure pour refaire l''intro d''un gros YouTubeur',
 'Une heure pour refaire cette intro. À partir de maintenant.',
'LE CHRONO DÉMARRE À L''IMAGE et ne quitte plus le coin de l''écran. C''est lui qui tient la vidéo.

TROIS PALIERS affichés : 15 minutes, 40 minutes, la dernière ligne droite.
Montre un moment où ça rate.

FIN
Les deux intros côte à côte, sans commentaire. Le spectateur juge.

Tu ne montres que ton écran, donc aucun souci de droits.',
 'Le projet After de ton intro, avec les calques nommés.',
 'Le chrono s''arrête sur un temps qui n''est pas rond, et que personne ne commente.'),

(22, 'J''ai laissé une IA monter à ma place',
 'J''ai laissé une IA monter ma vidéo à ma place. Il y a un truc que je ne pensais pas voir.',
'STRUCTURE
D''abord CE QU''ELLE RÉUSSIT, et il faut que ça fasse peur : dérush, sous-titres, coupe des silences.
Puis L''ENDROIT PRÉCIS où elle se plante : le timing d''une vanne. Montre la vanne tuée par la machine.

FIN
« Elle m''a fait gagner deux heures. Elle ne m''a pas remplacé. Pour l''instant. »

Cette vidéo prépare l''épreuve 1 de la Cut''Z Cup trois jours avant que tu l''annonces.',
 'La liste des outils testés, avec ce que chacun fait vraiment et ce qu''il rate.',
 'Dans l''interface de l''outil, un projet ouvert nommé CUTZ_EPREUVE_01.'),

(23, 'Je note vos montages',
 'J''ai noté vos montages. L''un d''eux est meilleur que ce que je faisais à son âge.',
'STRUCTURE
Trois montages, du moins bon au meilleur. Une correction CONCRÈTE à chaque fois — pas un avis, un geste à refaire.
Le dernier doit vraiment être bon, sinon la promesse du hook tombe.

FIN
L''annonce du direct sur le Discord, où tu corriges en live.

C''est la seule vidéo de la série où le spectateur peut se retrouver à l''écran.',
 'La correction en direct, et le rush d''entraînement remis à disposition.',
 'La grille de notation affichée a trois critères et trois noms masqués.'),

(24, 'Tout ce que j''ai donné en 24 jours, réuni',
 'Depuis 24 jours je vous demande de regarder. Aujourd''hui, c''est l''inverse.',
'STRUCTURE
Le pack complet : tous les cadeaux de la série dans un seul dossier, plus une chose que tu n''as jamais donnée.
AUCUNE CONDITION. Pas de commentaire à laisser, pas de tirage. On télécharge, point.

FIN
La date et l''heure. C''est tout.

C''est l''épisode pour ceux qui arrivent en retard : un cadeau sans condition ne punit pas les retardataires et récompense quand même les fidèles, qui ont déjà tout.',
 'Le pack complet de la série, sans condition.',
 'Plus d''indice caché : c''est le jour où tu donnes la date et l''heure en clair.'),

(25, 'Le teaser de la Cut''Z Cup',
 'Pas de hook parlé, pas de « jour 25 sur 25 ». On entre directement dans le film.',
'Le découpage complet est dans le dossier de production : 19 plans, six séquences, sous la minute.

ATTENTION : c''est le seul épisode qui a besoin des précédents pour être compris. Le titre et la première seconde doivent fonctionner pour quelqu''un qui découvre tout — on voit un mec harcelé par la même question, c''est lisible sans rien connaître.',
 'L''ouverture des pré-inscriptions sur le Discord.',
 NULL)

ON CONFLICT (jour) DO NOTHING;
