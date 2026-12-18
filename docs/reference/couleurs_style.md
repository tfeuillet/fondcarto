# Couleurs d'un style

Les couleurs utilisées par un style de
[`plot_carto()`](https://tfeuillet.github.io/fondcarto/reference/plot_carto.md),
à modifier avec son argument `couleurs`.

## Utilisation

``` r
couleurs_style(style = "couleur")
```

## Arguments

- style:

  Un nom de style (voir
  [`styles_fond()`](https://tfeuillet.github.io/fondcarto/reference/styles_fond.md)).

## Valeur de retour

Une liste nommée de couleurs.

## Exemples

``` r
couleurs_style("couleur")$urbain
#> [1] "#8C817D"
```
