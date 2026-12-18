# Ouvrir le guide illustré de fondcarto

Construit le guide (la vignette du package, avec de nombreux exemples
ggplot2, tmap, mapsf et terra) à partir des vraies données IGN, puis
l'ouvre. Utile si le package a été installé sans ses vignettes, ou si
Quarto n'était pas disponible à l'installation.

## Utilisation

``` r
guide_fondcarto(dossier = getwd(), ouvrir = interactive())
```

## Arguments

- dossier:

  Dossier où écrire `guide_fondcarto.html`.

- ouvrir:

  Ouvrir le guide une fois construit.

## Valeur de retour

Invisiblement, le chemin du fichier HTML.

## Détails

Avec Quarto (installé avec RStudio récent), le guide a sa mise en page
complète : sommaire latéral, onglets, encadrés. Sans Quarto, il est
construit avec R Markdown, plus simplement. La première construction
télécharge deux territoires (quelques minutes) ; les suivantes utilisent
le cache.
