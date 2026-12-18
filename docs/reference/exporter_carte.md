# Enregistrer une carte

Enregistre une carte faite avec
[`plot_carto()`](https://tfeuillet.github.io/fondcarto/reference/plot_carto.md)
(éventuellement complétée de vos couches) en PNG, PDF, SVG, JPG ou TIFF,
avec une hauteur calculée d'après les proportions de la carte : pas de
bandes blanches.

## Utilisation

``` r
exporter_carte(
  carte,
  fichier = "png",
  largeur_cm = 16,
  hauteur_cm = NULL,
  dpi = 300,
  format = NULL,
  orientation = c("auto", "paysage", "portrait")
)
```

## Arguments

- carte:

  Une carte renvoyée par
  [`plot_carto()`](https://tfeuillet.github.io/fondcarto/reference/plot_carto.md).

- fichier:

  Un nom de fichier (`"carte.pdf"`), ou seulement un format (`"png"`) :
  le fichier s'appelle alors `carte_<zone>.png`.

- largeur_cm:

  Largeur en cm. Toute la carte (textes, légende, échelle) est agrandie
  ou réduite dans les mêmes proportions que l'aperçu : 50 cm donne la
  même carte que le zoom, en plus grand.

- hauteur_cm:

  Hauteur en cm ; par défaut, d'après les proportions de la carte (plus
  un peu de place pour le titre et une légende du bas).

- dpi:

  Résolution des formats image.

- format:

  Format de poster : `"A0"`, `"A1"`, `"A2"`, `"A3"` ou `"A4"`. La carte
  occupe alors toute la feuille, textes, traits et cartouches agrandis
  dans les mêmes proportions qu'à l'écran, et le relief est recalculé
  plus finement. `largeur_cm` et `hauteur_cm` sont ignorés. En PNG ou
  TIFF (300 dpi), l'image a la taille réelle de la feuille ; en PDF, la
  carte reste vectorielle et s'agrandit sans perte (imprimer en «
  ajuster à la page »).

- orientation:

  `"auto"` (paysage si la carte est plus large que haute), `"paysage"`
  ou `"portrait"`.

## Valeur de retour

Invisiblement, le chemin du fichier.

## Exemples

``` r
if (FALSE) { # \dontrun{
carte <- plot_carto(fond) + ggplot2::geom_sf(data = mes_points)
exporter_carte(carte, "png")
exporter_carte(carte, "figures/carte.pdf", largeur_cm = 12)
exporter_carte(carte, "figures/png")   # nom automatique dans figures/
# poster A1 (59,4 x 84,1 cm) à 300 dpi
exporter_carte(carte, "poster.png", format = "A1")
} # }
```
