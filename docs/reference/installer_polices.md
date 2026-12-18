# Installer les polices des styles anciens

Télécharge (une fois, dans le cache) les polices libres (licence OFL,
Google Fonts) des styles de
[`plot_carto()`](https://tfeuillet.github.io/fondcarto/reference/plot_carto.md)
et les déclare pour la session : Fira Sans (`"couleur"`, `"relief"`),
Alegreya Sans (`"publi"`), PT Sans (`"sobre"`), Fira Sans Condensed
(`"suisse"`), Old Standard TT (`"ecole"`), Crimson Text (`"panorama"`),
Patrick Hand (`"vidal"`) et IM FELL English (`"cassini"`). C'est fait
tout seul au premier dessin de chaque style ; cette fonction les
installe toutes d'un coup. Pour garder les polices par défaut de R :
`options(fondcarto.polices = FALSE)`.

## Utilisation

``` r
installer_polices(forcer = FALSE)
```

## Arguments

- forcer:

  Retélécharger même si les fichiers sont déjà là.

## Valeur de retour

Invisiblement, `TRUE` si les polices sont utilisables.

## Détails

Il faut les packages systemfonts et ragg. Les exports de
[`exporter_carte()`](https://tfeuillet.github.io/fondcarto/reference/exporter_carte.md)
utilisent alors la police ; dans RStudio, choisissez aussi Tools \>
Global Options \> General \> Graphics \> Backend : AGG (indispensable
sous Windows pour le panneau Plots). Les polices sont aussi copiées dans
le dossier de polices de l'utilisateur (Linux, macOS, Windows), pour les
autres périphériques graphiques. Sans systemfonts, une police à
empattements ordinaire est utilisée.
