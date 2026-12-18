# Exporter les données d'un fond (GeoPackage pour QGIS)

Enregistre toutes les couches vectorielles d'un fond (zone, communes,
cours d'eau, plans d'eau, glaciers, zones d'habitation, routes, villes,
sommets) dans un GeoPackage, une couche par élément, et le relief à côté
en GeoTIFF : `_mnt.tif` (altitudes en m) et `_relief.tif` (relief ombré
en couleurs RGB, prêt à servir de fond dans QGIS).

## Utilisation

``` r
exporter_gpkg(fond, fichier = NULL, style = "couleur", exag = "auto")
```

## Arguments

- fond:

  Résultat de
  [`get_carto()`](https://tfeuillet.github.io/fondcarto/reference/get_carto.md).

- fichier:

  Nom du GeoPackage. Par défaut `fond_<zone>.gpkg` dans le dossier de
  travail ; un dossier seul (`"donnees/"`) garde ce nom.

- style, exag:

  Pour `_relief.tif`, comme dans
  [`plot_carto()`](https://tfeuillet.github.io/fondcarto/reference/plot_carto.md).

## Valeur de retour

Invisiblement, les chemins des fichiers écrits.

## Exemples

``` r
if (FALSE) { # \dontrun{
fond <- get_carto(pnr("Chartreuse"), communes = TRUE, villes = TRUE)
exporter_gpkg(fond)                         # fond_parc_naturel_..._chartreuse.gpkg
exporter_gpkg(fond, "sig/chartreuse.gpkg")
} # }
```
