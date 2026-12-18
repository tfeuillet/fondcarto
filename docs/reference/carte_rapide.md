# Carte en une ligne

Raccourci pour `plot_carto(get_carto(zone, ...), style = style)`.

## Utilisation

``` r
carte_rapide(zone, ..., style = "couleur")
```

## Arguments

- zone:

  Le territoire (voir
  [`get_carto()`](https://tfeuillet.github.io/fondcarto/reference/get_carto.md)).

- ...:

  Arguments passés à
  [`get_carto()`](https://tfeuillet.github.io/fondcarto/reference/get_carto.md)
  (`communes`, `eau`…).

- style:

  Style passé à
  [`plot_carto()`](https://tfeuillet.github.io/fondcarto/reference/plot_carto.md).

## Valeur de retour

Un objet `ggplot`.

## Exemples

``` r
if (FALSE) { # \dontrun{
carte_rapide(dep("Loire-Atlantique"), communes = TRUE)
} # }
```
