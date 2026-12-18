# fondcarto

De jolis fonds de carte de France, en une ou deux lignes de R : relief
ombré, cours d’eau, plans d’eau, zones d’habitation, routes et communes,
pour un département, une commune, une région, un parc naturel régional
ou une emprise libre.

Toutes les données viennent de la **Géoplateforme de l’IGN**
(data.geopf.fr), sans clé ni inscription, et sont **gardées en cache** :
le premier appel télécharge, les suivants sont instantanés.

``` r

library(fondcarto)
fond <- get_carto("Loire-Atlantique", communes = TRUE)
plot_carto(fond)
```

## Installation

``` r

install.packages("remotes")  # une seule fois
remotes::install_github("tfeuillet/fondcarto")
```

Le package n’utilise que `sf`, `terra` et `ggplot2`, installés au
passage si besoin. Il est écrit entièrement en R : pas besoin de Rtools.

Guide en ligne : <https://tfeuillet.github.io/fondcarto/guide.html>

## Trois étapes

**1. Choisir le territoire.** Le plus simple : un nom, dont le type est
reconnu tout seul (`get_carto("Calvados")`, `get_carto("Bayeux")`,
`get_carto("Valence (26)")`, `get_carto("Chartreuse")`). Ou bien, pour
être explicite (noms avec ou sans accents, ou codes INSEE ; plusieurs
valeurs sont fusionnées) :

| Fonction | Exemple |
|----|----|
| [`dep()`](https://tfeuillet.github.io/fondcarto/reference/zones.md) | `dep("Loire-Atlantique")`, `dep(44)`, `dep(c("Isère", "Savoie"))` |
| [`commune()`](https://tfeuillet.github.io/fondcarto/reference/zones.md) | `commune("Grenoble", dep = "Isère")`, `commune("38185")` |
| [`region()`](https://tfeuillet.github.io/fondcarto/reference/zones.md) | `region("Bretagne")` |
| [`pnr()`](https://tfeuillet.github.io/fondcarto/reference/zones.md) | `pnr("Chartreuse")` (liste : [`liste_pnr()`](https://tfeuillet.github.io/fondcarto/reference/liste_pnr.md)) |
| [`parc_national()`](https://tfeuillet.github.io/fondcarto/reference/zones.md) | `parc_national("Écrins")` (cœur ; `"tout"` pour l’aire d’adhésion), liste : [`liste_parcs_nationaux()`](https://tfeuillet.github.io/fondcarto/reference/liste_pnr.md) |
| [`bbox()`](https://tfeuillet.github.io/fondcarto/reference/zones.md) | `bbox(c(5.6, 45.2, 6.0, 45.5))`, `bbox(centre = c(5.72, 45.19), rayon_km = 15)` |
| un objet `sf` | vos propres polygones, ou vos points (on prend leur emprise) |

**2. Télécharger les couches** avec
[`get_carto()`](https://tfeuillet.github.io/fondcarto/reference/get_carto.md)
:

``` r

fond <- get_carto(
  zone,
  communes = FALSE,   # limites communales (ADMIN EXPRESS)
  iris = FALSE,       # limites des IRIS (Contours IRIS), pour joindre des données INSEE
  agglo = FALSE,      # TRUE : toute l'intercommunalité de la commune (Caen la Mer…)
  voisinage = 0,      # 1 : + communes voisines, 2 : + voisines des voisines…
  mnt      = TRUE,    # relief (RGE ALTI)
  eau      = TRUE,    # cours d'eau et plans d'eau (BD TOPO)
  urbain   = FALSE,   # zones d'habitation (BD TOPO)
  routes   = FALSE,   # TRUE, ou niveaux d'importance : 3 (= 1 à 3), c(1, 2)…
  voies_ferrees = FALSE, # voies ferrées en service (BD TOPO)
  departements = "auto", # limites départementales (d'office sur une région)
  villes   = FALSE,   # TRUE ou un nombre : villes les plus peuplées, étiquetées
  sommets  = FALSE,   # TRUE (= 5) ou un nombre : plus hauts sommets, nom + altitude
  courbes  = FALSE,   # courbes de niveau : TRUE (équidistance auto) ou 50 (m)
  vegetation = FALSE, # forêts et bois (BD TOPO)
  ajouter_villes = NULL, # communes à étiqueter en plus : "Honfleur"
  marge_km = NULL,    # marge autour de la zone ; par défaut 5 % de sa taille
  res_mnt  = "auto",  # 5 m pour une commune, ~75 m pour un département
  detail   = "auto"   # "fin" pour tous les ruisseaux même sur un grand territoire
)
```

`detail = "auto"` (par défaut) vaut `"fin"` sous 2500 km² d’emprise
(commune, PNR : tout le détail) et `"grossier"` au-delà (département,
région : cours d’eau nommés, plans d’eau de plus de quelques hectares,
grandes zones d’habitation, routes principales), pour que le
téléchargement reste raisonnable et la carte lisible.

**3. Dessiner** avec
[`plot_carto()`](https://tfeuillet.github.io/fondcarto/reference/plot_carto.md),
qui renvoie un `ggplot` auquel on ajoute ses propres couches :

``` r

plot_carto(fond, style = "publi") +
  geom_sf(data = mes_points, colour = "red")
```

| Argument | Valeurs |
|----|----|
| `style` | `"couleur"` (teintes d’altitude), `"publi"` (style atlas crème et sépia), `"sobre"` (gris neutre), `"relief"` (ombrage seul), `"suisse"` (relief à la Imhof), `"vif"`, `"nuit"`, et cinq styles anciens : `"ecole"`, `"cassini"`, `"panorama"`, `"vidal"` et `"etat_major"` |
| `couleurs`, `police` | couleurs et police à la place de celles du style |
| `relief` | `list(exag = 2, transparence = 0.3, px_max = 1500)` |
| `masque` | `"voile"` (hors zone blanchi), `"blanc"` (rien hors zone), `"aucun"` |
| `contour`, `communes` | `TRUE` / `FALSE`, une couleur, ou `list(couleur = "darkred", epaisseur = 2)` pour les communes |
| `noms` | noms écrits, parmi `"villes"`, `"sommets"`, `"mers"`, `"massifs"`, `"rivieres"` (par défaut selon le style) |
| `villes` | `TRUE` / `FALSE`, une couleur, ou `list(couleur = "navy", taille = 4.5)` |
| `titre` | `TRUE` (nom de la zone), un texte, ou `list("Calvados", taille = 1.5, pos = "dedans")` |
| `legende` | `TRUE` / `FALSE`, ou `list(pos = "haut-gauche", taille = 0.8)` |
| `echelle` | `TRUE`, `FALSE`, une longueur en km, ou `list(km = 10, taille = 1.2, fond = FALSE)` |
| `nord`, `cadre`, `graticule`, `source` | habillage (par défaut selon le style) |
| `vieillissement` | 0 à 3, ou `list(1, pliures = TRUE)` |
| `exporter` | `"png"`, `"gpkg"`, un nom de fichier, ou `list("carte.jpg", largeur_cm = 30)` |

Raccourci :
`carte_rapide(dep("Finistère"), communes = TRUE, style = "sobre")`.

Pour enregistrer, avec une hauteur qui suit les proportions de la carte
: `plot_carto(fond, exporter = "png")`, ou après avoir ajouté vos
couches `exporter_carte(carte, "figures/carte.pdf", largeur_cm = 12)`.

## Faire son propre rendu

[`get_carto()`](https://tfeuillet.github.io/fondcarto/reference/get_carto.md)
renvoie une simple liste, en Lambert-93 (EPSG:2154), ou dans le système
UTM local outre-mer : `fond$zone`, `fond$mnt` (SpatRaster terra),
`fond$communes`, `fond$eau_lignes` (colonne `classe` : principal /
riviere / ruisseau), `fond$eau_surfaces`, `fond$urbain`, `fond$routes`
(colonne `importance`, 1 à 5), `fond$villes`. `ombrage(fond$mnt)` donne
l’ombrage du relief pour un rendu tmap, mapsf ou terra.

## Cache

Les données sont dans
[`dossier_cache()`](https://tfeuillet.github.io/fondcarto/reference/dossier_cache.md).
[`vider_cache()`](https://tfeuillet.github.io/fondcarto/reference/vider_cache.md)
efface tout, `vider_cache("mnt")` seulement les MNT. Pour mettre le
cache ailleurs (par exemple dans un projet sur Huma-Num) :
`options(fondcarto.cache = "~/cache_fondcarto")`.

## Progression

[`get_carto()`](https://tfeuillet.github.io/fondcarto/reference/get_carto.md)
numérote ses étapes (`[3/6] cours d'eau…`) ; les téléchargements longs
(couches de plusieurs pages, dalles du relief), la préparation de la
carte, son dessin et son export affichent une barre de progression avec
le temps restant estimé, dès qu’ils durent plus de 2 s. Pour les couper
: `options(fondcarto.progression = FALSE)`.

Dans le panneau Plots de RStudio, la carte est dessinée directement,
donc toujours nette. Pour la police du style et un dessin plus rapide,
choisissez le moteur AGG : Tools \> Global Options \> General \>
Graphics \> Backend : AGG. Sur une très grande carte,
`options(fondcarto.apercu = TRUE)` affiche plutôt une image calculée une
seule fois (redimensionnement instantané, mais moins nette).

## Sources

- Relief : RGE ALTI, WMS-R `ELEVATION.ELEVATIONGRIDCOVERAGE.HIGHRES`
- Hydrographie, zones d’habitation, routes : BD TOPO (`BDTOPO_V3:*`,
  WFS)
- Limites administratives : ADMIN EXPRESS COG CARTO (WFS), avec repli
  sur la BD TOPO
- Parcs naturels régionaux : `patrinat_pnr:pnr` (WFS)

Mentionner « Source : IGN, BD TOPO, RGE ALTI, ADMIN EXPRESS » sur les
cartes publiées (licence ouverte Etalab 2.0).

## Guide illustré

Le guide, avec de nombreux exemples, est en ligne :
<https://tfeuillet.github.io/fondcarto/guide.html>. Après installation,
le même guide se construit sur votre machine avec
[`fondcarto::guide_fondcarto()`](https://tfeuillet.github.io/fondcarto/reference/guide_fondcarto.md).

## Exemples

Voir `inst/exemples/exemple.R`, ou après installation :
`file.edit(system.file("exemples/exemple.R", package = "fondcarto"))`.

## Comment ce package a été fait

`fondcarto` est développé par Thierry Feuillet, avec l’aide importante
de Claude (Anthropic), un assistant d’intelligence artificielle.

### La part humaine

- **L’idée et les choix de fond.** Le souhait initial était de proposer
  un package très simple d’utilisation pour produire des fonds de carte
  à la fois esthétiques et respectant les règles élémentaires de la
  sémiologie graphique. Le choix a été fait d’interroger directement les
  services de l’IGN (Géoplateforme) pour que tout le territoire soit
  couvert sans fichier à télécharger, outre-mer compris.
- **La sémiologie des cartes anciennes.** La recherche et la sélection
  des modèles de styles anciens sont humaines : cartes de Cassini et
  d’état-major, cartes murales de Vidal de la Blache et de Kaeppelin,
  cartes d’école des années 1950, cartes en relief du début du XXe
  siècle. Un travail de lecture de différents ouvrages d’histoire de la
  cartographie et d’atlas anciens a été réalisé pour dresser la liste
  des massifs et des « pays », et pour sélectionner les polices les plus
  ressemblantes, dont l’écriture manuscrite du style Vidal.
- **Les fonctionnalités.** Les idées des styles anciens et du style aux
  couleurs vives, le vieillissement du papier et les pliures, les noms
  des massifs (jusqu’aux massifs intermédiaires comme le Lévézou ou
  l’Aubrac), des rivières et des mers, la possibilité de faire des
  planches de plusieurs cartes et les affiches à encadrer, la tache
  urbaine de la seule ville centre, l’agglomération et les communes
  voisines selon plusieurs ordres, les raccourcis de couleur
  (`communes = "darkred"`), le titre dans ou hors du cadre, sont
  humaines.
- **La conception.** Les fonctions et leurs noms
  ([`get_carto()`](https://tfeuillet.github.io/fondcarto/reference/get_carto.md),
  [`plot_carto()`](https://tfeuillet.github.io/fondcarto/reference/plot_carto.md)),
  le regroupement des arguments par élément de la carte, les valeurs par
  défaut et les messages d’erreur explicites sont humains.
- **L’expertise d’utilisateur.** Chaque version a été testée sur les
  vraies données de l’IGN, sous Linux et sous Windows, et avec des
  étudiants en SIG. Nous avons relevé les défauts carte par carte (noms
  mal placés, rivières coupées, polices, halos, lenteurs, plantages) et
  validé chaque correction.

### La part de l’IA

Claude a écrit le code, les tests et la documentation à partir des
demandes et retours humains. Il a proposé des solutions techniques qui
ont été parfois retenues, parfois écartées. Chaque version a été
vérifiée par Claude sur des cartes de référence avant d’être livrée,
puis par un humain.

### Le coût en eau et en énergie

Utiliser une IA consomme de l’électricité, et de l’eau pour refroidir
les centres de données et produire cette électricité. Anthropic publie
aujourd’hui peu de données sur ce point. Voici donc une estimation faite
à partir des chiffres publiés par d’autres :

- une requête courte à une IA récente demande environ 0,3 Wh (Epoch AI,
  2025 ; Google indique 0,24 Wh et 0,26 mL d’eau par requête Gemini, en
  ne comptant que l’eau des centres de données) ;
- une requête qui relit un long contexte, comme le code d’un package,
  demande bien plus : de 2,5 Wh pour 10 000 tokens (unités de texte) à
  près de 40 Wh pour 100 000 (Epoch AI, 2025) ;
- l’eau consommée, production d’électricité comprise, est de l’ordre de
  1,5 à 3,7 litres par kWh selon le lieu (Li et al., 2025) ; Mistral AI,
  seul acteur à publier une analyse de cycle de vie complète, l’évalue à
  45 mL pour une réponse d’une page.

Ce package a demandé quelques milliers d’échanges avec Claude, sur un
long contexte. On en déduit une estimation de l’ordre de **40 kWh et 100
litres d’eau**, avec une fourchette large, de 10 à 700 litres, faute de
données précises. C’est l’équivalent d’un bain, ou de quelques douches.

Sources : [Epoch AI
(2025)](https://epoch.ai/gradient-updates/how-much-energy-does-chatgpt-use)
· [Google
(2025)](https://cloud.google.com/blog/products/infrastructure/measuring-the-environmental-impact-of-ai-inference)
· [Li et al., *Making AI Less
“Thirsty”*](https://arxiv.org/abs/2304.03271) · [Mistral AI, via The
Register
(2025)](https://www.theregister.com/2025/07/24/mistral_environmental_report_ai_cost/)
· [AI Water Transparency Report
(2026)](https://ai-water-transparency.pages.dev/data)

Retours et suggestions bienvenus dans les
[issues](https://github.com/tfeuillet/fondcarto/issues).
