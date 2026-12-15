# fondcarto <img src="man/figures/logo.png" align="right" height="139" alt="logo" />

De jolis fonds de carte de France, en une ou deux lignes de R : relief ombré,
cours d'eau, plans d'eau, zones d'habitation, routes et communes, pour un
département, une commune, une région, un parc naturel régional ou une emprise
libre.

Toutes les données viennent de la **Géoplateforme de l'IGN** (data.geopf.fr),
sans clé ni inscription, et sont **gardées en cache** : le premier appel
télécharge, les suivants sont instantanés.

```r
library(fondcarto)
fond <- get_carto("Loire-Atlantique", communes = TRUE)
plot_fond(fond)
```

## Installation

```r
install.packages("remotes")                  # une seule fois
remotes::install_github("tfeuillet/fondcarto")
```

Le package n'utilise que `sf`, `terra` et `ggplot2`, installés au passage si
besoin. Il est écrit entièrement en R : pas besoin de Rtools.

Vignette en ligne : <https://tfeuillet.github.io/fondcarto/>

## Trois étapes

**1. Choisir le territoire.** Le plus simple : un nom, dont le type est
reconnu tout seul (`get_carto("Calvados")`, `get_carto("Bayeux")`,
`get_carto("Valence (26)")`, `get_carto("Chartreuse")`). Ou bien, pour être
explicite (noms avec ou sans accents, ou codes INSEE ; plusieurs valeurs
sont fusionnées) :

| Fonction | Exemple |
|---|---|
| `dep()` | `dep("Loire-Atlantique")`, `dep(44)`, `dep(c("Isère", "Savoie"))` |
| `commune()` | `commune("Grenoble", dep = "Isère")`, `commune("38185")` |
| `region()` | `region("Bretagne")` |
| `pnr()` | `pnr("Chartreuse")` (liste : `liste_pnr()`) |
| `parc_national()` | `parc_national("Écrins")` (cœur ; `"tout"` pour l'aire d'adhésion), liste : `liste_parcs_nationaux()` |
| `bbox()` | `bbox(c(5.6, 45.2, 6.0, 45.5))`, `bbox(centre = c(5.72, 45.19), rayon_km = 15)` |
| un objet `sf` | vos propres polygones, ou vos points (on prend leur emprise) |

**2. Télécharger les couches** avec `get_carto()` :

```r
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

`detail = "auto"` (par défaut) vaut `"fin"` sous 2500 km² d'emprise (commune,
PNR : tout le détail) et `"grossier"` au-delà (département, région : cours
d'eau nommés, plans d'eau de plus de quelques hectares, grandes zones
d'habitation, routes principales), pour que le téléchargement reste
raisonnable et la carte lisible.

**3. Dessiner** avec `plot_fond()`, qui renvoie un `ggplot` auquel on ajoute
ses propres couches :

```r
plot_fond(fond, style = "publi") +
  geom_sf(data = mes_points, colour = "red")
```

| Argument | Valeurs |
|---|---|
| `style` | `"couleur"` (teintes d'altitude), `"publi"` (style atlas crème et sépia, discret sous vos données), `"sobre"` (gris neutre), `"relief"` (ombrage seul), `"suisse"` (relief à la Imhof), et cinq styles anciens : `"ecole"` (carte murale des années 1950), `"cassini"` (hachures, papier vieilli, forêts en petits arbres), `"panorama"` (cartes en relief du début du XXe siècle) `"vidal"` (carte murale de Vidal de La Blache : vert, bistre clair, bistre foncé, fleuves nommés en capitales) et `"etat_major"` (hachures noires, bois verts, routes en deux traits noirs) ; enfin `"nuit"` (bleu nuit, routes lumineuses) |
| `vieillissement`, `pliures` | intensité du papier vieilli sur toute la carte (0 = aucun, 1 = cassini, jusqu’à 3 ; par défaut celui du style) ; `pliures = TRUE` ajoute des traces de pliage |
| `masque` | `"voile"` (hors zone blanchi), `"blanc"` (rien hors zone), `"aucun"` |
| `transparence` | 0 à 1 : éclaircit tout le fond |
| `titre` | `TRUE` pour le nom de la zone, ou un texte |
| `legende`, `pos_legende` | légende dans la carte (couches et altitudes), `"bas-droite"`, `"haut-gauche"`… |
| `villes`, `taille_villes` | étiquettes des villes (si `get_carto(villes = TRUE)`) |
| `sommets` | étiquettes des sommets (si `get_carto(sommets = 5)`) |
| `echelle` | `TRUE`, `FALSE` ou une longueur en km (`echelle = 10`) |
| `taille_echelle`, `taille_legende` | `1` par défaut ; `0.7` réduit toute l'échelle ou toute la légende en gardant ses proportions |
| `fond_echelle`, `nord`, `contour` | `TRUE` / `FALSE` |
| `cadre`, `graticule` | cadre gradué noir et blanc, parallèles et méridiens ; par défaut selon le style (l'échelle, le nord et la légende suivent aussi le style) |

Raccourci : `carte_rapide(dep("Finistère"), communes = TRUE, style = "sobre")`.

Pour enregistrer, avec une hauteur qui suit les proportions de la carte :
`plot_fond(fond, exporter = "png")`, ou après avoir ajouté vos couches
`exporter_carte(carte, "figures/carte.pdf", largeur_cm = 12)`.

## Faire son propre rendu

`get_carto()` renvoie une simple liste, en Lambert-93 (EPSG:2154), ou dans le système UTM local outre-mer :
`fond$zone`, `fond$mnt` (SpatRaster terra), `fond$communes`, `fond$eau_lignes`
(colonne `classe` : principal / riviere / ruisseau), `fond$eau_surfaces`,
`fond$urbain`, `fond$routes` (colonne `importance`, 1 à 5), `fond$villes`.
`ombrage(fond$mnt)` donne l'ombrage du relief pour un rendu tmap, mapsf ou terra.

## Cache

Les données sont dans `dossier_cache()`. `vider_cache()` efface tout,
`vider_cache("mnt")` seulement les MNT. Pour mettre le cache ailleurs (par
exemple dans un projet sur Huma-Num) :
`options(fondcarto.cache = "~/cache_fondcarto")`.

## Progression

`get_carto()` numérote ses étapes (`[3/6] cours d'eau…`) ; les
téléchargements longs (couches de plusieurs pages, dalles du relief), la
préparation de la carte, son dessin et son export affichent une barre de
progression avec le temps restant estimé, dès qu'ils durent plus de 2 s. Pour
les couper : `options(fondcarto.progression = FALSE)`.

Dans le panneau Plots de RStudio, la carte est dessinée directement, donc
toujours nette. Pour la police du style et un dessin plus rapide, choisissez
le moteur AGG : Tools > Global Options > General > Graphics > Backend : AGG.
Sur une très grande carte, `options(fondcarto.apercu = TRUE)` affiche plutôt
une image calculée une seule fois (redimensionnement instantané, mais moins
nette).

## Sources

- Relief : RGE ALTI, WMS-R `ELEVATION.ELEVATIONGRIDCOVERAGE.HIGHRES`
- Hydrographie, zones d'habitation, routes : BD TOPO (`BDTOPO_V3:*`, WFS)
- Limites administratives : ADMIN EXPRESS COG CARTO (WFS), avec repli sur la BD TOPO
- Parcs naturels régionaux : `patrinat_pnr:pnr` (WFS)

Mentionner « Source : IGN, BD TOPO, RGE ALTI, ADMIN EXPRESS » sur les cartes
publiées (licence ouverte Etalab 2.0).

## Vignette et guide illustré

La vignette, avec de nombreux exemples, est en ligne :
<https://tfeuillet.github.io/fondcarto/>. Après installation, le même guide
se construit sur votre machine avec `fondcarto::guide_fondcarto()`.

## Exemples

Voir `inst/exemples/exemple.R`, ou après installation :
`file.edit(system.file("exemples/exemple.R", package = "fondcarto"))`.

## À propos

`fondcarto` est développé par Thierry Feuillet. Le code, les tests et la
documentation ont été écrits avec l'aide importante de Claude (Anthropic), un
assistant d'intelligence artificielle. La conception du package, les choix
cartographiques et les vérifications sur les données réelles de l'IGN sont de
l'auteur. Retours et suggestions bienvenus dans les
[issues](https://github.com/tfeuillet/fondcarto/issues).
