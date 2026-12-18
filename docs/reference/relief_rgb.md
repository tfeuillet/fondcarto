# Relief ombré en image RGB

Le relief de
[`plot_carto()`](https://tfeuillet.github.io/fondcarto/reference/plot_carto.md)
(teintes d'altitude et ombrage) sous forme de raster à trois bandes
rouge, vert, bleu (0 à 255), en Lambert-93. Utile pour d'autres outils :
[`terra::plotRGB()`](https://rspatial.github.io/terra/reference/plotRGB.html),
[`tmap::tm_rgb()`](https://r-tmap.github.io/tmap/reference/tm_rgb.html),
`mapsf`, `leaflet`... C'est le fond qu'utilise
[`tm_carto()`](https://tfeuillet.github.io/fondcarto/reference/tm_carto.md).

## Utilisation

``` r
relief_rgb(fond, style = "couleur", transparence = NULL, exag = "auto")
```

## Arguments

- fond:

  Résultat de
  [`get_carto()`](https://tfeuillet.github.io/fondcarto/reference/get_carto.md)
  (avec `mnt = TRUE`), ou un MNT (`SpatRaster`).

- style, transparence, exag:

  Comme dans
  [`plot_carto()`](https://tfeuillet.github.io/fondcarto/reference/plot_carto.md).

## Valeur de retour

Un `SpatRaster` à trois bandes (`rouge`, `vert`, `bleu`).

## Exemples

``` r
if (FALSE) { # \dontrun{
fond <- get_carto("Calvados")
terra::plotRGB(relief_rgb(fond))
} # }
```
