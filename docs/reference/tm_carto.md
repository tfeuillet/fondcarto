# Le fond de carte en tmap (statique ou interactif)

Même fond que
[`plot_carto()`](https://tfeuillet.github.io/fondcarto/reference/plot_carto.md),
mais sous forme d'objet **tmap** (version 4) : on y ajoute ses couches
avec `+ tm_shape(...)`, et `tmap_mode("view")` donne une carte
interactive (zoom, fonds OpenStreetMap, clic sur les objets).

## Utilisation

``` r
tm_carto(
  fond,
  style = c("couleur", "publi", "sobre", "relief"),
  masque = c("voile", "blanc", "aucun"),
  transparence = NULL,
  exag = "auto",
  contour = TRUE,
  villes = TRUE,
  sommets = TRUE,
  legende = TRUE,
  echelle = TRUE,
  nord = TRUE,
  titre = NULL,
  source = TRUE,
  px_max = NULL
)

tm_fond(...)
```

## Arguments

- fond:

  Résultat de
  [`get_carto()`](https://tfeuillet.github.io/fondcarto/reference/get_carto.md).

- style, masque, transparence, exag:

  Comme dans
  [`plot_carto()`](https://tfeuillet.github.io/fondcarto/reference/plot_carto.md).

- contour:

  Contour de la zone (`TRUE`/`FALSE`), ou sa couleur.

- villes, sommets:

  Étiqueter les villes et les sommets s'ils ont été téléchargés.

- legende:

  Légende des couches (cours d'eau, villes, sommets...).

- echelle, nord:

  Barre d'échelle et flèche du nord. La flèche n'est ajoutée qu'en mode
  `"plot"` : appelez
  [`tmap_mode()`](https://r-tmap.github.io/tmap/reference/tmap_mode.html)
  avant `tm_carto()`.

- titre:

  `TRUE` pour le nom de la zone, ou un texte.

- source:

  Mention des sources IGN en bas à droite (`TRUE` par défaut, ou un
  texte). Voir
  [`sources_ign()`](https://tfeuillet.github.io/fondcarto/reference/sources_ign.md).

- px_max:

  Taille maximale de l'image du relief, en pixels sur le plus grand côté
  : 1200 par défaut (800 en mode `"view"`), pour que tmap reste rapide
  et ne fasse pas planter R. `Inf` garde toute la résolution.

## Valeur de retour

Un objet tmap.

## Détails

`tm_fond()` est l'ancien nom de `tm_carto()`, toujours accepté.

## Exemples

``` r
if (FALSE) { # \dontrun{
library(tmap)
fond <- get_carto(pnr("Chartreuse"), villes = TRUE, sommets = 5)
tm_carto(fond) +
  tm_shape(mes_sites) + tm_dots(fill = "type", size = 0.5)

tmap_mode("view")          # la même carte, interactive
tm_carto(fond, style = "publi")
} # }
```
