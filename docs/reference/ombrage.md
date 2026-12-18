# Ombrage du relief

Calcule l'ombrage multidirectionnel (moyenne de 4 éclairages, du
sud-ouest au nord) utilisé par
[`plot_carto()`](https://tfeuillet.github.io/fondcarto/reference/plot_carto.md).
Utile pour faire son propre rendu avec tmap, mapsf ou terra : voir la
vignette.

## Utilisation

``` r
ombrage(mnt, exag = "auto", alt_lim = NULL)
```

## Arguments

- mnt:

  Un MNT (`SpatRaster`), par exemple `fond$mnt`.

- exag:

  Exagération verticale : `"auto"` (plus forte pour les reliefs doux) ou
  un nombre (1 = aucune).

- alt_lim:

  Plage d'altitudes servant à l'exagération automatique (par défaut, 1
  % - 99 % des valeurs).

## Valeur de retour

Un `SpatRaster` de valeurs entre 0 (ombre) et 1 (lumière).

## Exemples

``` r
if (FALSE) { # \dontrun{
fond <- get_carto(pnr("Chartreuse"))
terra::plot(ombrage(fond$mnt), col = grey.colors(100), legend = FALSE)
} # }
```
