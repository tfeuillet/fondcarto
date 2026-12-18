# Mention des sources d'un fond de carte

Le texte des sources des données utilisées par un fond, selon ses
couches : « Sources : IGN (RGE ALTI, BD TOPO, ADMIN EXPRESS), 2026 ».
[`plot_carto()`](https://tfeuillet.github.io/fondcarto/reference/plot_carto.md)
et
[`tm_carto()`](https://tfeuillet.github.io/fondcarto/reference/tm_carto.md)
l'écrivent sous la carte (`source = TRUE`). La licence ouverte Etalab
2.0 demande de citer la source.

## Utilisation

``` r
sources_ign(fond)
```

## Arguments

- fond:

  Un objet renvoyé par
  [`get_carto()`](https://tfeuillet.github.io/fondcarto/reference/get_carto.md).

## Valeur de retour

Un texte.

## Exemples

``` r
if (FALSE) { # \dontrun{
fond <- get_carto("Calvados", villes = 5)
sources_ign(fond)
} # }
```
