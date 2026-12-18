# Vider le cache

Supprime les données téléchargées, pour forcer un nouveau téléchargement
(par exemple après une mise à jour de la BD TOPO).

## Utilisation

``` r
vider_cache(motif = NULL)
```

## Arguments

- motif:

  Expression régulière : ne supprime que les fichiers dont le nom
  correspond (ex. `"mnt"`, `"hydro"`). `NULL` supprime tout.

## Valeur de retour

Invisiblement, le nombre de fichiers supprimés.
