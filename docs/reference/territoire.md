# Trouver un territoire à partir de son seul nom

Reconnaît tout seul le type de territoire : département (nom ou code),
région, commune (nom ou code INSEE), parc naturel régional ou parc
national. C'est ce que fait
[`get_carto()`](https://tfeuillet.github.io/fondcarto/reference/get_carto.md)
quand on lui donne un simple texte : `get_carto("Calvados")`,
`get_carto("Bayeux")`.

## Utilisation

``` r
territoire(x)
```

## Arguments

- x:

  Un ou plusieurs noms (ou codes), fusionnés en une seule zone.

## Valeur de retour

Une zone, comme
[`dep()`](https://tfeuillet.github.io/fondcarto/reference/zones.md) ou
[`commune()`](https://tfeuillet.github.io/fondcarto/reference/zones.md).

## Détails

Ordre de recherche : code (département ou INSEE), nom exact de
département, de région, préfixe explicite (`"PNR ..."`,
`"parc national ..."`), commune portant exactement ce nom, puis PNR et
parcs nationaux dont le nom contient le texte. Pour une commune homonyme
d'un département ou présente dans plusieurs départements, précisez le
département entre parenthèses (`"Valence (26)"`) ou utilisez
[`commune()`](https://tfeuillet.github.io/fondcarto/reference/zones.md).

## Exemples

``` r
if (FALSE) { # \dontrun{
territoire("Calvados")        # département
territoire("Normandie")       # région
territoire("Bayeux")          # commune
territoire("Valence (26)")    # commune, département précisé
territoire("Chartreuse")      # PNR
territoire(c("Calvados", "Manche"))
} # }
```
