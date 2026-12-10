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
fond <- get_carto(dep("Loire-Atlantique"), communes = TRUE)
plot_fond(fond)
```

## Installation

Le package n'utilise que `sf`, `terra` et `ggplot2` (binaires sur CRAN pour
Windows et Mac, déjà présents sur le RStudio Server d'Huma-Num). Il est écrit
entièrement en R : pas besoin de Rtools.

```r
install.packages(c("sf", "terra", "ggplot2"))

# depuis le dossier du package (ou de l'archive .tar.gz)
install.packages("chemin/vers/fondcarto_0.7.0.tar.gz", repos = NULL, type = "source")
# ou bien, avec devtools
devtools::install_local("chemin/vers/fondcarto_0.7.0.tar.gz")
# plus tard, une fois sur GitHub :
# devtools::install_github("COMPTE/fondcarto")
```

## Trois étapes

**1. Choisir le territoire.** Noms avec ou sans accents, ou codes INSEE ;
plusieurs valeurs sont fusionnées.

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
  mnt      = TRUE,    # relief (RGE ALTI)
  eau      = TRUE,    # cours d'eau et plans d'eau (BD TOPO)
  urbain   = FALSE,   # zones d'habitation (BD TOPO)
  routes   = FALSE,   # routes principales (BD TOPO)
  villes   = FALSE,   # TRUE ou un nombre : villes les plus peuplées, étiquetées
  sommets  = FALSE,   # TRUE (= 5) ou un nombre : plus hauts sommets, nom + altitude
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
| `style` | `"couleur"` (teintes d'altitude), `"publi"` (style atlas crème et sépia, discret sous vos données), `"sobre"` (gris neutre), `"relief"` (ombrage seul) |
| `masque` | `"voile"` (hors zone blanchi), `"blanc"` (rien hors zone), `"aucun"` |
| `transparence` | 0 à 1 : éclaircit tout le fond |
| `titre` | `TRUE` pour le nom de la zone, ou un texte |
| `legende`, `pos_legende` | légende dans la carte (couches et altitudes), `"bas-droite"`, `"haut-gauche"`… |
| `villes`, `taille_villes` | étiquettes des villes (si `get_carto(villes = TRUE)`) |
| `sommets` | étiquettes des sommets (si `get_carto(sommets = 5)`) |
| `echelle` | `TRUE`, `FALSE` ou une longueur en km (`echelle = 10`) |
| `taille_echelle`, `taille_legende` | `1` par défaut ; `0.7` réduit toute l'échelle ou toute la légende en gardant ses proportions |
| `fond_echelle`, `nord`, `contour` | `TRUE` / `FALSE` |

Raccourci : `carte_rapide(dep("Finistère"), communes = TRUE, style = "sobre")`.

Pour enregistrer, avec une hauteur qui suit les proportions de la carte :
`plot_fond(fond, exporter = "png")`, ou après avoir ajouté vos couches
`exporter_carte(carte, "figures/carte.pdf", largeur_cm = 12)`.

## Faire son propre rendu

`get_carto()` renvoie une simple liste, tout en Lambert-93 (EPSG:2154) :
`fond$zone`, `fond$mnt` (SpatRaster terra), `fond$communes`, `fond$eau_lignes`
(colonne `classe` : principal / riviere / ruisseau), `fond$eau_surfaces`,
`fond$urbain`, `fond$routes` (colonne `importance`, 1 à 5), `fond$villes`.
`ombrage(fond$mnt)` donne l'ombrage du relief pour un rendu tmap, mapsf ou terra.

## Cache

Les données sont dans `dossier_cache()`. `vider_cache()` efface tout,
`vider_cache("mnt")` seulement les MNT. Pour mettre le cache ailleurs (par
exemple dans un projet sur Huma-Num) :
`options(fondcarto.cache = "~/cache_fondcarto")`.

## Sources

- Relief : RGE ALTI, WMS-R `ELEVATION.ELEVATIONGRIDCOVERAGE.HIGHRES`
- Hydrographie, zones d'habitation, routes : BD TOPO (`BDTOPO_V3:*`, WFS)
- Limites administratives : ADMIN EXPRESS COG CARTO (WFS), avec repli sur la BD TOPO
- Parcs naturels régionaux : `patrinat_pnr:pnr` (WFS)

Mentionner « Source : IGN, BD TOPO, RGE ALTI, ADMIN EXPRESS » sur les cartes
publiées (licence ouverte Etalab 2.0).

## Vignette et guide illustré

La vignette (en Quarto : sommaire latéral, onglets ggplot2 / tmap / mapsf /
terra, encadrés) montre de nombreux exemples. Elle se construit à
l'installation, avec les vraies données IGN (connexion nécessaire ; deux
territoires, quelques minutes la première fois puis quelques secondes grâce au
cache). Il faut Quarto, fourni avec les versions récentes de RStudio, et le
package R `quarto` :

```r
install.packages("quarto")
devtools::install_local("fondcarto_0.7.0.tar.gz", build_vignettes = TRUE, force = TRUE)
vignette("fondcarto")
```

Sans Quarto, ou pour installer plus vite sans vignette, le même guide se
construit à la demande (avec R Markdown en repli si Quarto est absent) :

```r
devtools::install_local("fondcarto_0.7.0.tar.gz", force = TRUE)
fondcarto::guide_fondcarto()
```

## Exemples

Voir `inst/exemples/exemple.R`, ou après installation :
`file.edit(system.file("exemples/exemple.R", package = "fondcarto"))`.
