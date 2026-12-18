# Assembler une ou plusieurs cartes sur une planche (A4 à A0, sur mesure)

Réunit plusieurs cartes de
[`plot_carto()`](https://tfeuillet.github.io/fondcarto/reference/plot_carto.md)
sur une même feuille, en grille, toutes de la même taille et bien
alignées : chaque carte est recadrée autour de son centre aux
proportions de sa case, puis redessinée (relief compris) à la résolution
de la feuille. Les cartes sont posées dans l'ordre donné, ligne par
ligne. Le fond de la page reprend le papier de la première carte (bleu
nuit pour `"nuit"`, papier vieilli pour les styles anciens).

## Utilisation

``` r
planche(
  ...,
  fichier = "planche.png",
  format = "A3",
  orientation = c("portrait", "paysage"),
  ncol = NULL,
  titre = NULL,
  sous_titre = NULL,
  marge_cm = 1.5,
  ecart_cm = 0.8,
  dpi = 300
)
```

## Arguments

- ...:

  Les cartes (résultats de
  [`plot_carto()`](https://tfeuillet.github.io/fondcarto/reference/plot_carto.md)),
  dans l'ordre de lecture, ou une seule liste de cartes.

- fichier:

  Fichier à écrire : `.png`, `.jpg`, `.tiff` ou `.pdf`.

- format:

  `"A4"`, `"A3"` (par défaut), `"A2"`, `"A1"`, `"A0"`, ou un format sur
  mesure `c(largeur, hauteur)` en cm : `c(30, 40)` pour un cadre 30 × 40
  en portrait, `c(40, 30)` en paysage.

- orientation:

  `"portrait"` ou `"paysage"` (formats A seulement).

- ncol:

  Nombre de colonnes (par défaut : 2, ou 1 pour une seule carte).

- titre:

  Titre de la planche, en haut (facultatif).

- sous_titre:

  Ligne sous le titre (facultatif).

- marge_cm:

  Marge autour de la planche, en cm.

- ecart_cm:

  Écart entre les cartes, en cm.

- dpi:

  Résolution de l'image (300 pour l'impression).

## Valeur de retour

Le chemin du fichier, invisiblement.

## Exemples

``` r
if (FALSE) { # \dontrun{
n <- plot_carto(get_carto("Nantes"), style = "nuit", titre = "Nantes")
r <- plot_carto(get_carto("Rodez"), style = "nuit", titre = "Rodez")
planche(n, r, fichier = "planche.png", format = "A4", orientation = "paysage")
} # }
```
