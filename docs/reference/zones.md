# Choisir un territoire d'étude

Ces fonctions renvoient le contour d'un territoire (un objet `sf` en
Lambert-93), à passer ensuite à
[`get_carto()`](https://tfeuillet.github.io/fondcarto/reference/get_carto.md).
Les contours viennent d'ADMIN EXPRESS (IGN) et du contour officiel des
PNR, téléchargés une fois puis gardés en cache. Plusieurs valeurs sont
fusionnées en une seule zone : `dep(c("Isère", "Savoie"))`.

## Utilisation

``` r
dep(x)

region(x)

france()

commune(x, dep = NULL, voisinage = 0, agglo = FALSE)

pnr(x)

parc_national(x, partie = c("coeur", "tout"))

bbox(x = NULL, centre = NULL, rayon_km = 10, crs = 4326)
```

## Arguments

- x:

  Pour `dep()` et `region()` : nom(s) ou code(s) INSEE, avec ou sans
  accents (`"Loire-Atlantique"`, `"loire atlantique"`, `44`). Pour
  `commune()` : nom(s) ou code(s) INSEE à 5 chiffres (`"38185"`). Pour
  `pnr()` : tout ou partie du nom du parc (`"Chartreuse"`).

- dep:

  Pour `commune()` : département (nom ou code), utile quand plusieurs
  communes portent le même nom.

- voisinage, agglo:

  Élargir à l'intercommunalité (`agglo = TRUE`) et/ou aux communes
  voisines (`voisinage = 1`, `2`…) : voir
  [`get_carto()`](https://tfeuillet.github.io/fondcarto/reference/get_carto.md).

- partie:

  Pour `parc_national()` : `"coeur"` (le cœur du parc, par défaut) ou
  `"tout"` (cœur et aire d'adhésion).

- centre, rayon_km:

  Pour `bbox()` : alternative à `x`, un point `c(lon, lat)` et un rayon
  en km.

- crs:

  Pour `bbox()` : système de coordonnées de `x` (4326 = lon/lat WGS84
  par défaut, 2154 = Lambert-93).

## Valeur de retour

Un objet `sf` d'une ligne (colonnes `nom` et `type`).

## Exemples

``` r
if (FALSE) { # \dontrun{
dep("Loire-Atlantique")
dep(c(38, 73))
commune("Grenoble", dep = "Isère")
region("Bretagne")
pnr("Chartreuse")
bbox(c(5.6, 45.2, 6.0, 45.5))
bbox(centre = c(5.72, 45.19), rayon_km = 15)
} # }
```
