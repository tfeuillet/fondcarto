# Télécharger toutes les couches d'un fond de carte

La fonction centrale du package : à partir d'un territoire, elle
récupère le relief (MNT RGE ALTI de l'IGN) et les couches demandées (BD
TOPO de l'IGN), découpées à l'emprise de la zone plus une marge. Tout
est gardé en cache : la deuxième fois, c'est instantané.

## Utilisation

``` r
get_carto(
  zone,
  agglo = FALSE,
  voisinage = 0,
  marge_km = NULL,
  mnt = TRUE,
  eau = TRUE,
  vegetation = FALSE,
  courbes = FALSE,
  urbain = FALSE,
  routes = FALSE,
  voies_ferrees = FALSE,
  communes = FALSE,
  departements = "auto",
  iris = FALSE,
  villes = FALSE,
  ajouter_villes = NULL,
  sommets = FALSE,
  detail = c("auto", "fin", "grossier"),
  res_mnt = "auto"
)
```

## Arguments

- zone:

  Le territoire :
  [`dep()`](https://tfeuillet.github.io/fondcarto/reference/zones.md),
  [`commune()`](https://tfeuillet.github.io/fondcarto/reference/zones.md),
  [`region()`](https://tfeuillet.github.io/fondcarto/reference/zones.md),
  [`pnr()`](https://tfeuillet.github.io/fondcarto/reference/zones.md),
  [`bbox()`](https://tfeuillet.github.io/fondcarto/reference/zones.md),
  un objet `sf` quelconque (on prend son contour, ou l'emprise s'il
  s'agit de points), ou directement un nom : `"Calvados"`,
  `"Normandie"`, `"Bayeux"`, `"Valence (26)"`, `"Chartreuse"`… Le type
  de territoire est reconnu tout seul (voir
  [`territoire()`](https://tfeuillet.github.io/fondcarto/reference/territoire.md))
  ; `"France"` donne la France métropolitaine
  ([`france()`](https://tfeuillet.github.io/fondcarto/reference/zones.md)).

- agglo:

  `TRUE` : étendre la zone à son intercommunalité (métropole, communauté
  urbaine, d'agglomération ou de communes, d'après ADMIN EXPRESS), par
  exemple `get_carto("Caen", agglo = TRUE)` pour Caen la Mer. Les
  limites communales sont alors dessinées (sauf `communes = FALSE`).

- voisinage:

  Montrer aussi les communes voisines (départements voisins autour d'un
  département ou d'une région) : `1` = communes qui touchent la zone,
  `2` = aussi leurs voisines, etc. (0 par défaut). L'emprise s'élargit,
  mais le contour, le titre et le masque restent ceux du territoire
  choisi. Se combine avec `agglo` (voisines de l'intercommunalité).

- marge_km:

  Marge autour de la zone, en km. Par défaut (`NULL`), 5 % du plus grand
  côté de la zone (1 km au minimum) : environ 1 km pour une commune, 5
  km pour un département.

- mnt:

  Relief (MNT RGE ALTI, résolution adaptée à la taille de la zone).

- eau:

  Cours d'eau et plans d'eau (BD TOPO). Sur un grand territoire (plus de
  2500 km² d'emprise), seules les rivières d'une certaine importance
  sont gardées (ordre de Strahler de la BD TOPO : 5 et plus sur un
  département, 6 et plus sur une région), sur tout leur cours.

- vegetation:

  Forêts et bois (BD TOPO, zones de végétation) : `TRUE` ou une surface
  minimale en hectares (`vegetation = 100`). Avec `TRUE`, le seuil suit
  la taille du territoire : les bois de plus de 2 ha sur une commune ou
  un PNR, les massifs de plus de 50 ha environ sur un département (la
  couche complète est très lourde).

- courbes:

  Courbes de niveau calculées sur le MNT : `FALSE` (par défaut), `TRUE`
  (équidistance choisie selon le relief, une quinzaine de courbes : 10 m
  en plaine, 100 m ou plus en montagne) ou une équidistance en mètres
  (`courbes = 50`). Une courbe sur cinq est une courbe maîtresse, plus
  épaisse.

- urbain:

  Zones d'habitation (BD TOPO) : `TRUE`, ou `"centre"` pour ne garder
  que le bâti continu de la ville choisie (centre et agglomération qui
  la prolonge), sans les taches des bourgs voisins. Utile avec
  `voisinage`.

- routes:

  Routes (BD TOPO). `TRUE` : niveaux choisis selon la taille du
  territoire (seules les plus importantes sur un grand territoire). Un
  nombre de 1 à 5 : toutes les routes jusqu'à ce niveau d'importance
  (`routes = 3` = niveaux 1, 2 et 3). Un vecteur : exactement ces
  niveaux (`routes = c(1, 3)`). Importance BD TOPO : 1 = grands axes
  (autoroutes, nationales), 2 = liaisons entre grandes villes, 3 =
  liaisons entre villes moyennes, 4 = desserte locale, 5 = petites
  routes et chemins.

- voies_ferrees:

  Voies ferrées en service (BD TOPO : voies principales et lignes à
  grande vitesse), `FALSE` par défaut.

- communes:

  Limites des communes (ADMIN EXPRESS).

- departements:

  Limites départementales (ADMIN EXPRESS). `"auto"` (défaut) : dessinées
  quand le territoire est une région ; `TRUE` ou `FALSE` pour choisir.

- iris:

  Limites des IRIS (Contours IRIS, INSEE et IGN) : les quartiers
  d'environ 2 000 habitants des communes de plus de 5 000 habitants (une
  petite commune forme un seul IRIS). Attributs `code_iris`, `nom_iris`,
  `type_iris` (H habitat, A activité, D divers, Z commune non découpée),
  `code_insee`, `nom_commune` : de quoi joindre vos données.

- villes:

  Villes à étiqueter : `TRUE` (les 8 plus peuplées de la zone, 12 sur un
  grand territoire), un nombre, `FALSE`, ou des noms de communes
  (`villes = c("Bayeux", "Honfleur")` : exactement celles-là), ou
  `"prefectures"` (préfecture et sous-préfectures de la zone,
  préfectures seules au-delà de 6 départements ; aussi possible dans
  `ajouter_villes`). Un point est placé au chef-lieu de chaque commune ;
  préfectures et sous-préfectures ont leur propre symbole (dessinés par
  [`plot_carto()`](https://tfeuillet.github.io/fondcarto/reference/plot_carto.md)).

- ajouter_villes:

  Communes à étiqueter en plus des plus peuplées (noms ou codes INSEE) :
  `villes = 5, ajouter_villes = "Honfleur"`.

- sommets:

  Sommets à étiqueter (nom et altitude) : `TRUE` (les 5 plus hauts de la
  zone), un nombre, ou `FALSE`. Sommets nommés de la BD TOPO ; altitude
  précise donnée par le service d'altimétrie de l'IGN (RGE ALTI).

- detail:

  Niveau de détail des couches. `"auto"` (par défaut) vaut `"fin"` quand
  l'emprise fait moins de 2500 km² (une commune, un PNR) et `"grossier"`
  au-delà (un département) : cours d'eau nommés seulement, plans d'eau
  de plus de quelques hectares, grandes zones d'habitation, routes
  principales. `"fin"` force tout le détail (long sur un grand
  territoire).

- res_mnt:

  Résolution du MNT en mètres, ou `"auto"` (environ 2000 pixels sur le
  plus grand côté : 5 m pour une commune, 75 m pour un département).

## Valeur de retour

Un objet `fondcarto` : une liste avec `zone` (sf), `emprise` (bbox
Lambert-93), `mnt` (SpatRaster terra), `communes`, `eau_lignes`,
`eau_surfaces`, `glaciers`, `urbain`, `routes`, `voies_ferrees`,
`departements`, `villes` (sf ou `NULL`). Tout est en Lambert-93
(EPSG:2154) en métropole, en UTM local outre-mer (EPSG:2975 La Réunion,
5490 Antilles, 2972 Guyane, 4471 Mayotte). À dessiner avec
[`plot_carto()`](https://tfeuillet.github.io/fondcarto/reference/plot_carto.md).

## Exemples

``` r
if (FALSE) { # \dontrun{
fond <- get_carto("Loire-Atlantique", communes = TRUE)
plot_carto(fond)
} # }
```
