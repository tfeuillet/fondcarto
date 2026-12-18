# Dessiner un fond de carte

Transforme le résultat de
[`get_carto()`](https://tfeuillet.github.io/fondcarto/reference/get_carto.md)
en carte `ggplot2`, à laquelle on peut ajouter ses propres couches :
`plot_carto(fond) + geom_sf(data = mes_points)`.

## Utilisation

``` r
plot_carto(
  fond,
  style = "couleur",
  couleurs = NULL,
  police = NULL,
  relief = NULL,
  cours_eau = c("tous", "rivieres", "principaux"),
  masque = c("voile", "blanc", "aucun"),
  contour = TRUE,
  communes = TRUE,
  noms = NULL,
  villes = TRUE,
  sommets = TRUE,
  titre = NULL,
  legende = TRUE,
  echelle = TRUE,
  nord = TRUE,
  cadre = NULL,
  graticule = NULL,
  source = TRUE,
  vieillissement = NULL,
  exporter = NULL,
  ...
)

plot_fond(...)
```

## Arguments

- fond:

  Un objet renvoyé par
  [`get_carto()`](https://tfeuillet.github.io/fondcarto/reference/get_carto.md).

- style:

  Nom du style (liste :
  [`styles_fond()`](https://tfeuillet.github.io/fondcarto/reference/styles_fond.md)).

  **Modernes**

  - `"couleur"` (par défaut) : teintes d'altitude et ombrage.

  - `"publi"` : style atlas, crème et sépia, discret sous vos données.

  - `"sobre"` : gris neutre légèrement ombré.

  - `"relief"` : ombrage seul, contrasté.

  - `"suisse"` : relief à la manière d'Imhof, lumières chaudes et ombres
    bleutées.

  - `"vif"` : couleurs vives d'atlas, du vert franc des plaines au
    brun-rouge des sommets, mer bleu vif.

  - `"nuit"` : bleu nuit, routes lumineuses, eaux cyan (plus beau avec
    `routes = TRUE` et `urbain = TRUE`).

  **Anciens**

  - `"ecole"` : carte murale d'école des années 1950, teintes en
    paliers, lignes d'eau le long des côtes.

  - `"cassini"` : XVIIIe siècle, relief en hachures, papier vieilli,
    forêts en petits arbres, villes rouge-brun (plus beau avec
    `vegetation = TRUE` et `urbain = TRUE` dans
    [`get_carto()`](https://tfeuillet.github.io/fondcarto/reference/get_carto.md)).

  - `"panorama"` : carte en relief du début du XXe siècle, vallées
    vertes, versants ocre et rouille ; fait pour la montagne.

  - `"vidal"` : carte murale de Vidal de la Blache, aplats vert et
    bistre (bornes adaptées au territoire), fleuves épais et leurs noms
    en capitales, villes en points noirs.

  - `"etat_major"` : XIXe siècle, hachures noires, bois verts, bâti
    rose, routes en deux traits noirs parallèles, noms noirs et gras.

- couleurs:

  Pour modifier le style choisi : une liste de couleurs qui remplacent
  celles du style, par exemple
  `list(urbain = "#E8A87C", route = "black")`. Éléments : `urbain`,
  `route`, `riv` (cours d'eau), `riv_principal`, `eau` (plans d'eau),
  `foret`, `courbe`, `commune`, `contour` (limite de la zone),
  `departement`, `rail` (voies ferrées), `na` (mer et hors MNT), `pal`
  (palette des altitudes, plusieurs couleurs). Voir
  [`couleurs_style()`](https://tfeuillet.github.io/fondcarto/reference/couleurs_style.md).

- police:

  Police de tous les textes, à la place de celle du style : une police
  installée sur l'ordinateur, ou l'une de celles que `fondcarto`
  télécharge (`"Kalam"`, écriture à la main ; `"Cabin Condensed"` ;
  `"Patrick Hand"` ; `"PT Sans Narrow"`, `"IM FELL English"`…).

- relief:

  Réglages de l'image du relief, en
  [`list()`](https://rdrr.io/r/base/list.html) :

  - `exag` : exagération verticale de l'ombrage, `"auto"` (par défaut,
    plus forte pour les reliefs doux) ou un nombre (1 = aucune) ;

  - `transparence` : éclaircit tout le fond (0 = couleurs pleines, 0.6 =
    très pâle ; par défaut, celle du style) ;

  - `px_max` : taille maximale de l'image en pixels sur le plus grand
    côté (1500 par défaut ; `NULL` garde toute la résolution du MNT).

  Exemple : `relief = list(exag = 2, transparence = 0.3)`.

- cours_eau:

  Cours d'eau dessinés : `"tous"` (par défaut), `"rivieres"` (sans les
  ruisseaux) ou `"principaux"`. Le style `"cassini"` ne garde par défaut
  que les rivières. Avec une
  [`list()`](https://rdrr.io/r/base/list.html), `taille_noms` agrandit
  (\> 1) ou réduit (\< 1) les noms des cours d'eau :
  `cours_eau = list("tous", taille_noms = 1.3)`.

- masque:

  Hors de la zone : `"voile"` (légèrement blanchi), `"blanc"` (rien
  n'est dessiné hors de la zone) ou `"aucun"`.

- contour:

  Dessiner le contour de la zone (`TRUE`/`FALSE`), ou sa couleur :
  `contour = "red"`.

- communes:

  Limites communales (si `get_carto(communes = TRUE)`) : `TRUE` (par
  défaut), `FALSE`, une couleur (`communes = "darkred"`) ou
  `list(couleur = "darkred", epaisseur = 2)` (épaisseur : facteur, 1 par
  défaut).

- noms:

  Les noms à écrire, parmi `"villes"`, `"sommets"`, `"mers"` (mers et
  golfes, au large), `"massifs"` (grands ensembles du relief et « pays
  », comme sur les cartes de Vidal de la Blache : « Massif Central », «
  Lévézou », « Pays d'Auge »…, choisis selon l'échelle) et `"rivieres"`
  (noms des principaux cours d'eau, en capitales espacées le long du
  cours). Par défaut (`NULL`), ceux du style : massifs, mers et rivières
  pour `"vidal"`, massifs et mers pour `"ecole"`. `noms = FALSE` n'écrit
  aucun nom. Exemple : `noms = c("villes", "rivieres")`.

- villes:

  Réglages des villes choisies par `get_carto(villes = ...)` :
  `TRUE`/`FALSE`, la couleur de leurs noms (`villes = "navy"`), ou
  `list(couleur = "navy", taille = 4.5)` (taille du texte, 4 par défaut,
  4,8 en `"vidal"`). Utilise ggrepel s'il est installé.

- sommets:

  Afficher les sommets (`TRUE` par défaut) ou les cacher (`FALSE`).
  Chaque sommet est dessiné par un petit triangle, avec son nom et son
  altitude. Le nombre de sommets se choisit au téléchargement, dans
  [`get_carto()`](https://tfeuillet.github.io/fondcarto/reference/get_carto.md)
  : `get_carto("Isère", sommets = 10)` garde les 10 plus hauts (5 par
  défaut). Ici, on peut seulement les montrer ou non.

- titre:

  Titre de la carte : un texte, `TRUE` (nom de la zone), `NULL`/`FALSE`
  (aucun), ou une [`list()`](https://rdrr.io/r/base/list.html) :
  `list("L'Aveyron", taille = 1.5, couleur = "grey20", pos = "dedans")`.
  `taille` : 1 = 12 points (14 sur les styles anciens) ; `pos` :
  `"dehors"` (par défaut, au-dessus de la carte) ou `"dedans"` (dans le
  cadre, sur un cartouche ; les noms s'en écartent) ; `couleur` : par
  défaut l'encre du style.

- legende:

  Légende (couches présentes et altitudes) : `TRUE`/`FALSE`, ou
  `list(pos = "haut-gauche", taille = 0.9)`. `pos` : `"auto"` (le coin
  qui cache le moins de sommets et de villes), `"bas-droite"`,
  `"bas-gauche"`, `"haut-droite"` ou `"haut-gauche"` ; `taille` agrandit
  (\> 1) ou réduit (\< 1) toute la légende.

- echelle:

  Barre d'échelle : `TRUE` (longueur ronde choisie selon la carte),
  `FALSE`, une longueur en km (`echelle = 10`), ou
  `list(km = 10, taille = 1.2, fond = FALSE)` (`taille` agrandit toute
  la barre ; `fond` : cartouche blanc dessous, `TRUE` par défaut).

- nord:

  Flèche du nord.

- cadre:

  Cadre gradué autour de la carte (bande de segments noirs et blancs aux
  degrés ou minutes ronds). Par défaut (`NULL`), celui du style : oui
  pour `"ecole"`, `"panorama"` et `"vidal"`.

- graticule:

  Parallèles et méridiens en traits fins. Par défaut (`NULL`), celui du
  style (oui pour `"vidal"`). Une couleur l'active dans cette couleur :
  `graticule = "grey30"`.

- source:

  Mention des sources sous la carte (IGN : RGE ALTI, BD TOPO…, demandée
  par la licence ouverte Etalab) : `TRUE` par défaut, `FALSE`, ou un
  texte de votre choix. Voir
  [`sources_ign()`](https://tfeuillet.github.io/fondcarto/reference/sources_ign.md).

- vieillissement:

  Papier vieilli sur toute la carte : un nombre de 0 (aucun) à 3 (au
  maximum ; 1 = réglage du style `"cassini"`), ou
  `list(1, pliures = TRUE)` pour ajouter les traces d'une carte pliée.
  Par défaut (`NULL`), celui du style.

- exporter:

  Pour enregistrer la carte en même temps : un format (`"png"`, `"pdf"`,
  `"svg"`, `"jpg"`, `"tiff"`), un nom de fichier
  (`"figures/calvados.pdf"`), `"gpkg"` (les données pour QGIS, voir
  [`exporter_gpkg()`](https://tfeuillet.github.io/fondcarto/reference/exporter_gpkg.md)),
  plusieurs à la fois (`c("png", "gpkg")`), ou
  `list("carte.jpg", largeur_cm = 30, dpi = 300)` (16 cm et 300 dpi par
  défaut). Après avoir ajouté vos couches :
  [`exporter_carte()`](https://tfeuillet.github.io/fondcarto/reference/exporter_carte.md).

- ...:

  Anciens noms d'arguments, toujours acceptés : `exag`, `transparence`,
  `px_max`, `taille_villes`, `mers`, `noms_massifs`, `noms_rivieres`,
  `taille_titre`, `pos_titre`, `couleur_titre`, `taille_legende`,
  `pos_legende`, `taille_echelle`, `fond_echelle`, `pliures`,
  `largeur_cm`, `dpi`, `taille_rivieres`.

## Valeur de retour

Un objet `ggplot`, en Lambert-93.

## Détails

Chaque élément de la carte a un seul argument, qui accepte
`TRUE`/`FALSE` (l'afficher ou non), souvent une couleur, ou une
[`list()`](https://rdrr.io/r/base/list.html) de réglages :
`titre = list("L'Aveyron", taille = 1.5, pos = "dedans")`.

`plot_fond()` est l'ancien nom de `plot_carto()`, toujours accepté.

## Exemples

``` r
if (FALSE) { # \dontrun{
fond <- get_carto("Aveyron", villes = "prefectures")
plot_carto(fond, style = "vidal", titre = "L'Aveyron")
plot_carto(fond, style = "vidal",
          titre   = list("L'Aveyron", taille = 1.5, pos = "dedans"),
          legende = list(pos = "haut-gauche"),
          echelle = list(taille = 1.2),
          noms    = c("villes", "rivieres"),
          exporter = list("aveyron.jpg", largeur_cm = 30))
plot_carto(fond, couleurs = list(urbain = "#D98C6A"), cours_eau = "principaux")
} # }
```
