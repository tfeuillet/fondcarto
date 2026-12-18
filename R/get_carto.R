#' Télécharger toutes les couches d'un fond de carte
#'
#' La fonction centrale du package : à partir d'un territoire, elle récupère
#' le relief (MNT RGE ALTI de l'IGN) et les couches demandées (BD TOPO de
#' l'IGN), découpées à l'emprise de la zone plus une marge. Tout est gardé en
#' cache : la deuxième fois, c'est instantané.
#'
#' @param zone Le territoire : [dep()], [commune()], [region()], [pnr()],
#'   [bbox()], un objet `sf` quelconque (on prend son contour, ou l'emprise
#'   s'il s'agit de points), ou directement un nom : `"Calvados"`,
#'   `"Normandie"`, `"Bayeux"`, `"Valence (26)"`, `"Chartreuse"`… Le type
#'   de territoire est reconnu tout seul (voir [territoire()]) ; `"France"` donne
#'   la France métropolitaine ([france()]).
#' @param communes Limites des communes (ADMIN EXPRESS).
#' @param iris Limites des IRIS (Contours IRIS, INSEE et IGN) : les
#'   quartiers d'environ 2 000 habitants des communes de plus de 5 000
#'   habitants (une petite commune forme un seul IRIS). Attributs `code_iris`,
#'   `nom_iris`, `type_iris` (H habitat, A activité, D divers, Z commune non
#'   découpée), `code_insee`, `nom_commune` : de quoi joindre vos données.
#' @param mnt Relief (MNT RGE ALTI, résolution adaptée à la taille de la zone).
#' @param eau Cours d'eau et plans d'eau (BD TOPO). Sur un grand territoire
#'   (plus de 2500 km² d'emprise), seules les rivières d'une certaine
#'   importance sont gardées (ordre de Strahler de la BD TOPO : 5 et plus sur
#'   un département, 6 et plus sur une région), sur tout leur cours.
#' @param urbain Zones d'habitation (BD TOPO) : `TRUE`, ou `"centre"` pour
#'   ne garder que le bâti continu de la ville choisie (centre et
#'   agglomération qui la prolonge), sans les taches des bourgs voisins.
#'   Utile avec `voisinage`.
#' @param routes Routes (BD TOPO). `TRUE` : niveaux choisis selon la taille
#'   du territoire (seules les plus importantes sur un grand territoire). Un
#'   nombre de 1 à 5 : toutes les routes jusqu'à ce niveau d'importance
#'   (`routes = 3` = niveaux 1, 2 et 3). Un vecteur : exactement ces niveaux
#'   (`routes = c(1, 3)`). Importance BD TOPO : 1 = grands axes (autoroutes,
#'   nationales), 2 = liaisons entre grandes villes, 3 = liaisons entre
#'   villes moyennes, 4 = desserte locale, 5 = petites routes et chemins.
#' @param voies_ferrees Voies ferrées en service (BD TOPO : voies
#'   principales et lignes à grande vitesse), `FALSE` par défaut.
#' @param departements Limites départementales (ADMIN EXPRESS). `"auto"`
#'   (défaut) : dessinées quand le territoire est une région ; `TRUE` ou
#'   `FALSE` pour choisir.
#' @param villes Villes à étiqueter : `TRUE` (les 8 plus peuplées de la zone,
#'   12 sur un grand territoire), un nombre, `FALSE`, ou des noms de
#'   communes (`villes = c("Bayeux", "Honfleur")` : exactement celles-là),
#'   ou `"prefectures"` (préfecture et sous-préfectures de la zone,
#'   préfectures seules au-delà de 6 départements ; aussi possible dans
#'   `ajouter_villes`).
#'   Un point est placé au chef-lieu de chaque commune ; préfectures et
#'   sous-préfectures ont leur propre symbole (dessinés par [plot_carto()]).
#' @param ajouter_villes Communes à étiqueter en plus des plus peuplées
#'   (noms ou codes INSEE) : `villes = 5, ajouter_villes = "Honfleur"`.
#' @param courbes Courbes de niveau calculées sur le MNT : `FALSE` (par
#'   défaut), `TRUE` (équidistance choisie selon le relief, une quinzaine de
#'   courbes : 10 m en plaine, 100 m ou plus en montagne) ou une équidistance
#'   en mètres (`courbes = 50`). Une courbe sur cinq est une courbe maîtresse,
#'   plus épaisse.
#' @param vegetation Forêts et bois (BD TOPO, zones de végétation) : `TRUE`
#'   ou une surface minimale en hectares (`vegetation = 100`). Avec `TRUE`,
#'   le seuil suit la taille du territoire : les bois de plus de 2 ha
#'   sur une commune ou un PNR, les massifs de plus de 50 ha environ sur un
#'   département (la couche complète est très lourde).
#' @param sommets Sommets à étiqueter (nom et altitude) : `TRUE` (les 5 plus
#'   hauts de la zone), un nombre, ou `FALSE`. Sommets nommés de la BD TOPO ;
#'   altitude précise donnée par le service d'altimétrie de l'IGN (RGE ALTI).
#' @param marge_km Marge autour de la zone, en km. Par défaut (`NULL`), 5 %
#'   du plus grand côté de la zone (1 km au minimum) : environ 1 km pour une
#'   commune, 5 km pour un département.
#' @param res_mnt Résolution du MNT en mètres, ou `"auto"` (environ 2000
#'   pixels sur le plus grand côté : 5 m pour une commune, 75 m pour un
#'   département).
#' @param detail Niveau de détail des couches. `"auto"` (par défaut) vaut
#'   `"fin"` quand l'emprise fait moins de 2500 km² (une commune, un PNR) et
#'   `"grossier"` au-delà (un département) : cours d'eau nommés seulement,
#'   plans d'eau de plus de quelques hectares, grandes zones d'habitation,
#'   routes principales. `"fin"` force tout le détail (long sur un grand
#'   territoire).
#' @param agglo `TRUE` : étendre la zone à son intercommunalité (métropole,
#'   communauté urbaine, d'agglomération ou de communes, d'après ADMIN
#'   EXPRESS), par exemple `get_carto("Caen", agglo = TRUE)` pour Caen la Mer.
#'   Les limites communales sont alors dessinées (sauf `communes = FALSE`).
#' @param voisinage Montrer aussi les communes voisines (départements
#'   voisins autour d'un département ou d'une région) : `1` = communes qui
#'   touchent la zone, `2` = aussi leurs voisines, etc. (0 par défaut).
#'   L'emprise s'élargit, mais le contour, le titre et le masque restent
#'   ceux du territoire choisi.
#'   Se combine avec `agglo` (voisines de l'intercommunalité).
#' @return Un objet `fondcarto` : une liste avec `zone` (sf), `emprise`
#'   (bbox Lambert-93), `mnt` (SpatRaster terra), `communes`, `eau_lignes`,
#'   `eau_surfaces`, `glaciers`, `urbain`, `routes`, `voies_ferrees`,
#'   `departements`, `villes` (sf ou `NULL`). Tout est en
#'   Lambert-93 (EPSG:2154) en métropole, en UTM local outre-mer
#'   (EPSG:2975 La Réunion, 5490 Antilles, 2972 Guyane, 4471 Mayotte). À dessiner avec [plot_carto()].
#' @examples
#' \dontrun{
#' fond <- get_carto("Loire-Atlantique", communes = TRUE)
#' plot_carto(fond)
#' }
#' @export
get_carto <- function(zone, agglo = FALSE, voisinage = 0, marge_km = NULL,
                      # couches
                      mnt = TRUE, eau = TRUE, vegetation = FALSE, courbes = FALSE,
                      urbain = FALSE, routes = FALSE, voies_ferrees = FALSE,
                      communes = FALSE, departements = "auto", iris = FALSE,
                      # noms
                      villes = FALSE, ajouter_villes = NULL, sommets = FALSE,
                      # précision
                      detail = c("auto", "fin", "grossier"), res_mnt = "auto") {
  # une agglomération ou un voisinage se lit mieux avec ses limites communales
  if (missing(communes) && (isTRUE(agglo) || (is.numeric(voisinage) && any(voisinage > 0))))
    communes <- "auto"     # limites communales, sauf autour d'un département ou d'une région
  # sf avertit (min/max sans valeur) quand une couche est vide après
  # découpage : sans conséquence, on masque ces avertissements-là seulement
  tryCatch(withCallingHandlers(
    get_carto_calcul(zone, communes, mnt, eau, urbain, routes, villes, sommets,
                     marge_km, res_mnt, match.arg(detail), courbes = courbes,
                     vegetation = vegetation, ajouter_villes = ajouter_villes,
                     iris = iris, voisinage = voisinage, agglo = agglo,
                     voies_ferrees = voies_ferrees, departements = departements),
    warning = function(w) {
      if (any(grepl("bb\\[", deparse(conditionCall(w)))))
        invokeRestart("muffleWarning")
    }),
    # message clair pour les erreurs de projection (PROJ_LIB sous Windows)
    error = function(e) {
      if (grepl("empty srs|proj\\.db|DATABASE\\.LAYOUT|PROJ_LIB|cannot create crs",
                conditionMessage(e), ignore.case = TRUE) &&
          !grepl("^Erreur de projection", conditionMessage(e)))
        stop(message_proj(), "\n(Message d'origine : ", conditionMessage(e), ")",
             call. = FALSE)
      stop(e)
    })
}

get_carto_calcul <- function(zone, communes, mnt, eau, urbain, routes, villes,
                             sommets, marge_km, res_mnt, detail, courbes = FALSE,
                             vegetation = FALSE, ajouter_villes = NULL,
                             iris = FALSE, voisinage = 0, agglo = FALSE,
                             voies_ferrees = FALSE, departements = "auto") {
  old <- options(timeout = max(900, getOption("timeout")))
  on.exit(options(old), add = TRUE)
  t_debut <- Sys.time()
  # urbain = "centre" : seulement le bâti continu de la ville choisie
  urbain_centre <- identical(urbain, "centre")
  if (!isTRUE(urbain) && !isFALSE(urbain) && !urbain_centre)
    stop("urbain : TRUE, FALSE ou \"centre\" (bâti de la ville choisie et de son ",
         "agglomération continue).", call. = FALSE)
  urbain <- isTRUE(urbain) || urbain_centre

  # le territoire cible (éventuellement son intercommunalité) reste la zone :
  # contour, titre, masque. Le voisinage élargit seulement l'emprise et le
  # choix des villes et sommets.
  verifier_voisinage(voisinage)
  zone <- etendre_zone(en_zone(zone), 0, agglo)
  grand_niveau <- isTRUE(zone$type[1] %in% c("departement", "region"))
  if (identical(communes, "auto")) communes <- !grand_niveau
  if (identical(departements, "auto"))
    departements <- isTRUE(zone$type[1] == "region") || (grand_niveau && voisinage > 0)
  v_attr <- attr(zone, "fondcarto_voisinage")
  etendue <- if (voisinage > 0 && grand_niveau) zone_voisinage_dep(zone, voisinage) else
    if (voisinage > 0) zone_voisinage(zone, voisinage) else
    if (!is.null(v_attr)) v_attr else zone
  voisinage <- max(voisinage, if (!is.null(attr(zone, "fondcarto_voisinage"))) 1 else 0)
  # outre-mer : projection UTM locale au lieu du Lambert-93
  crs <- crs_local(zone)
  ancien <- .etat$crs; .etat$crs <- crs
  on.exit(.etat$crs <- ancien, add = TRUE)
  if (crs != 2154) {
    zone <- sf::st_transform(zone, crs)
    etendue <- sf::st_transform(etendue, crs)
    message("(outre-mer : coordonn\u00e9es en EPSG:", crs, ")")
  }
  bz <- emprise_principale(etendue)
  if (is.null(marge_km))
    marge_km <- max(1, round(0.05 * max(bz$xmax - bz$xmin, bz$ymax - bz$ymin) / 1000))
  m <- marge_km * 1000
  bb <- arrondir_km(bz + c(-m, -m, m, m))
  emprise <- sf::st_as_sfc(bb)
  aire_km2 <- as.numeric((bb$xmax - bb$xmin) * (bb$ymax - bb$ymin)) / 1e6
  grand <- switch(detail, auto = aire_km2 > 2500, fin = FALSE, grossier = TRUE)

  message("fondcarto : ", zone$nom[1], " (emprise ",
          round((bb$xmax - bb$xmin) / 1000), " x ", round((bb$ymax - bb$ymin) / 1000),
          " km)")
  # étapes numérotées : « [2/6] villes (ADMIN EXPRESS) »
  n_etapes <- sum(isTRUE(mnt), !isFALSE(courbes) && isTRUE(mnt), !isFALSE(vegetation),
                  isTRUE(communes), isTRUE(iris), !isFALSE(sommets),
                  !isFALSE(villes) || length(ajouter_villes) > 0,
                  2 * isTRUE(eau), isTRUE(urbain), !isFALSE(routes),
                  isTRUE(voies_ferrees), isTRUE(departements))
  k_etape <- 0
  message <- function(...) {
    txt <- paste0(...)
    if (startsWith(txt, "- ")) {
      k_etape <<- k_etape + 1
      txt <- paste0("[", k_etape, "/", max(n_etapes, k_etape), "] ", substring(txt, 3))
    }
    base::message(txt)
  }
  res <- list(zone = zone, voisinage = if (voisinage > 0) etendue, emprise = bb, mnt = NULL, communes = NULL,
              eau_lignes = NULL, eau_surfaces = NULL, glaciers = NULL, urbain = NULL, routes = NULL,
              villes = NULL, sommets = NULL)

  # --- Relief -------------------------------------------------------------
  if (isTRUE(mnt)) {
    r <- if (identical(res_mnt, "auto")) res_auto(bb) else as.numeric(res_mnt)
    message("- relief (RGE ALTI, ", r, " m)")
    f_mnt <- fichier_cache("mnt", bb, "tif", paste0(r, "m_v2"))
    res$mnt <- en_cache(f_mnt, function() mnt_ign(bb, res = r))
    # valeurs aberrantes (codes « sans donnée », pics, mer à 0) : voir
    # nettoyer_mnt() ; le fichier en cache est corrigé sur place
    propre <- if (!is.null(res$mnt)) nettoyer_mnt(res$mnt)
    if (!is.null(propre)) {
      tmp <- paste0(f_mnt, ".tmp.tif")
      terra::writeRaster(propre, tmp, overwrite = TRUE)
      file.rename(tmp, f_mnt)
      res$mnt <- terra::rast(f_mnt)
    }
    res$infos$res_mnt <- r
  }

  # --- Courbes de niveau (calculées sur le MNT, sans téléchargement) -------
  if (!isFALSE(courbes)) {
    if (is.null(res$mnt)) {
      message("(courbes de niveau : il faut mnt = TRUE)")
    } else {
      eq <- if (isTRUE(courbes)) NULL else as.numeric(courbes)
      res$courbes <- courbes_niveau(res$mnt, eq)
      eq_courbes <- attr(res$courbes, "equidistance")
      if (!is.null(res$courbes))
        message("- courbes de niveau (\u00e9quidistance ", attr(res$courbes, "equidistance"),
                " m, ma\u00eetresses tous les ", 5 * attr(res$courbes, "equidistance"), " m)")
    }
  }

  # --- Végétation : forêts et bois (BD TOPO) --------------------------------
  if (!isFALSE(vegetation)) {
    # seuil de surface : donné en ha, ou selon la taille du territoire
    # (2 ha sur un PNR ; ~50 ha sur un département ; plus sur une région),
    # filtré par le serveur IGN : la couche complète est très lourde
    seuil_ha <- if (is.numeric(vegetation)) vegetation else
      if (grand) max(20, round(aire_km2 * 8e-3, -1)) else 2
    message("- for\u00eats et bois (BD TOPO, > ", seuil_ha, " ha)")
    res$vegetation <- en_cache(
      fichier_cache("vegetation", bb, suffixe = paste0(seuil_ha, "ha")),
      function() telecharger_vegetation(bb, seuil_ha * 1e4))
  }

  # --- Communes -------------------------------------------------------------
  if (isTRUE(communes)) {
    message("- communes (ADMIN EXPRESS)")
    res$communes <- communes_emprise(bb)
  }
  if (isTRUE(departements)) {
    message("- d\u00e9partements (ADMIN EXPRESS)")
    res$departements <- departements_emprise(bb)
  }
  if (isTRUE(iris)) {
    message("- IRIS (Contours IRIS)")
    res$iris <- iris_emprise(bb)
  }

  # --- Sommets ---------------------------------------------------------------
  if (!isFALSE(sommets)) {
    message("- sommets (BD TOPO + altim\u00e9trie IGN)")
    n_s <- if (isTRUE(sommets)) 5 else as.integer(sommets)
    res$sommets <- choisir_sommets(bb, etendue, n_s, res$mnt)
    if (is.null(res$sommets)) message("  (aucun sommet nomm\u00e9 trouv\u00e9)")
    else message("  ", paste0(res$sommets$nom, " (", res$sommets$altitude, " m)", collapse = ", "))
  }

  # --- Villes : chefs-lieux (points) + population des communes, sans
  # télécharger les contours des communes (beaucoup plus rapide) ----------
  if (!isFALSE(villes) || length(ajouter_villes)) {
    message("- villes (ADMIN EXPRESS)")
    pts <- villes_emprise(bb, res$communes)
    n_v <- if (isTRUE(villes)) (if (grand) 12 else 8) else
      if (is.character(villes)) 0 else as.integer(villes)
    ajout <- c(if (is.character(villes)) villes, ajouter_villes)
    if (!is.null(pts))
      res$villes <- choisir_villes(pts, etendue, bb, n = n_v, ajout = ajout)
    if (is.null(res$villes)) message("  (aucune ville trouv\u00e9e)")
    else message("  ", paste(res$villes$nom, collapse = ", "))
  }

  # --- Eau ------------------------------------------------------------------
  if (isTRUE(eau)) {
    message("- cours d'eau (BD TOPO", if (grand) ", rivi\u00e8res principales", ")")
    res$eau_lignes <- en_cache(
      fichier_cache("hydro", bb, suffixe = if (grand) "strahler4" else "tous"),
      function() telecharger_rivieres(bb, grand))
    seuil_m2 <- max(5000, aire_km2 * 1e6 * if (grand) 3e-5 else 2e-6)
    message("- plans d'eau (BD TOPO, > ", signif(seuil_m2 / 1e4, 2), " ha)")
    surf <- en_cache(
      fichier_cache("surfaces_eau_v2", bb, suffixe = if (grand) "grandes" else "toutes"),
      function() telecharger_surfaces_eau(bb, if (grand) seuil_m2 else NULL))
    if (!is.null(surf)) {
      surf <- surf[as.numeric(sf::st_area(surf)) > seuil_m2, ]
      # glaciers et névés à part (BD TOPO : nature = « Glacier, névé »)
      gl <- grepl("glacier|neve", normaliser(surf$nature %||% rep("", nrow(surf))))
      if (any(gl)) res$glaciers <- surf[gl, ]
      surf <- surf[!gl, ]
    }
    res$eau_surfaces <- surf
  }

  # --- Zones d'habitation ----------------------------------------------------
  if (isTRUE(urbain)) {
    message("- zones d'habitation (BD TOPO)")
    # grand territoire : les îlots de moins de 2 ha (lieux-dits, fermes) sont
    # écartés par le serveur, beaucoup moins d'objets à télécharger
    res$urbain <- en_cache(fichier_cache("urbain", bb, suffixe = if (grand) "f2ha" else NULL),
                           function() {
      x <- if (grand) tryCatch({
        lat <- mean(sf::st_bbox(sf::st_transform(sf::st_as_sfc(bb), 4326))[c(2, 4)])
        cql <- sprintf("area(geometrie) > %.3e AND BBOX(geometrie,%.0f,%.0f,%.0f,%.0f,'EPSG:%d')",
                       2e4 / (111320^2 * cos(lat * pi / 180)), bb[["xmin"]], bb[["ymin"]],
                       bb[["xmax"]], bb[["ymax"]], crs_travail())
        wfs_ign("BDTOPO_V3:zone_d_habitation", cql = cql, essais = 2,
                proprietes = c("cleabs", "geometrie"))
      }, error = function(e) NULL)
      if (is.null(x))
        x <- wfs_ign("BDTOPO_V3:zone_d_habitation", bb, proprietes = c("cleabs", "geometrie"))
      if (is.null(x)) return(NULL)
      g <- sf::st_geometry(x)
      g <- g[sf::st_dimension(g) == 2]
      g <- sf::st_union(sf::st_make_valid(g))
      g <- sf::st_simplify(sf::st_cast(g, "POLYGON"), dTolerance = 10)
      sf::st_sf(geometry = g)
    })
    if (!is.null(res$urbain)) {
      seuil_m2 <- if (grand) 2e5 else 2e4      # 20 ha ou 2 ha
      res$urbain <- res$urbain[as.numeric(sf::st_area(res$urbain)) > seuil_m2, ]
      if (urbain_centre) res$urbain <- bati_continu(res$urbain, zone)
    }
  }

  # --- Routes ---------------------------------------------------------------
  if (is.numeric(routes)) {
    niv <- sort(unique(as.integer(routes)))
    if (length(niv) == 0 || anyNA(niv) || any(niv < 1 | niv > 5))
      stop("routes : TRUE, FALSE, ou des niveaux d'importance de 1 \u00e0 5", call. = FALSE)
    if (length(niv) == 1) niv <- seq_len(niv)
    imp <- as.character(niv)
    message("- routes (BD TOPO, importance ", paste(imp, collapse = ","), ")")
    res$routes <- en_cache(
      fichier_cache("routes", bb, suffixe = paste(imp, collapse = "")),
      function() telecharger_routes(bb, imp))
  } else if (isTRUE(routes)) {
    imp <- if (detail == "fin") as.character(1:5) else
      if (aire_km2 > 8000) "1" else if (aire_km2 > 2500) c("1", "2")
      else if (aire_km2 > 500) c("1", "2", "3")
      else c("1", "2", "3", "4")
    message("- routes (BD TOPO, importance ", paste(imp, collapse = ","), ")")
    res$routes <- en_cache(
      fichier_cache("routes", bb, suffixe = paste(imp, collapse = "")),
      function() telecharger_routes(bb, imp))
  }

  # --- Voies ferrées -----------------------------------------------------------
  if (isTRUE(voies_ferrees)) {
    message("- voies ferr\u00e9es (BD TOPO)")
    res$voies_ferrees <- en_cache(fichier_cache("voies_ferrees", bb),
                                  function() telecharger_voies_ferrees(bb))
  }

  # découpe finale à l'emprise
  for (n in c("communes", "departements", "iris", "eau_lignes", "eau_surfaces", "glaciers",
              "urbain", "routes", "voies_ferrees",
              "villes", "sommets", "courbes", "vegetation"))
    if (!is.null(res[[n]])) res[[n]] <- decouper(res[[n]], bb)
  if (!is.null(res$courbes)) attr(res$courbes, "equidistance") <- eq_courbes
  # fichier du MNT gardé : un fond sauvegardé (save, saveRDS, cache knitr)
  # retrouve son relief au rechargement (voir `$.fondcarto`)
  if (!is.null(res$mnt)) res$infos$mnt_fichier <- terra::sources(res$mnt)[1]
  if (!is.null(res$mnt)) res$mnt <- terra::crop(res$mnt, terra::ext(
    bb[["xmin"]], bb[["xmax"]], bb[["ymin"]], bb[["ymax"]]))

  res$infos$aire_km2 <- aire_km2
  res$infos$date <- Sys.Date()
  res$infos$grand <- grand
  duree <- as.numeric(difftime(Sys.time(), t_debut, units = "secs"))
  message("Fond pr\u00eat en ", if (duree < 90) paste(round(duree), "s") else
    paste(round(duree / 60, 1), "min"), " (les appels suivants viendront du cache).")
  structure(res, class = "fondcarto")
}

# Première colonne trouvée parmi des candidates, en texte UTF-8
col_texte <- function(x, candidats) {
  cl <- intersect(candidats, names(x))
  v <- if (length(cl)) as.character(x[[cl[1]]]) else rep(NA_character_, nrow(x))
  Encoding(v) <- "UTF-8"
  v
}

decouper <- function(x, bb) {
  x <- suppressWarnings(sf::st_crop(sf::st_make_valid(x), bb))
  x[!sf::st_is_empty(x), ]
}

# Cours d'eau : tous les tronçons (petite zone) ou les cours d'eau nommés
# (grande zone). Colonnes : nom, classe (principal / riviere / ruisseau).
telecharger_rivieres <- function(bb, grand) {
  if (grand) {
    # Grand territoire : tronçons d'ordre 5 ou plus (6 sur une région ; la
    # BD TOPO numérote l'Orne 7), filtrés côté serveur. La couche cours_d_eau ne convient pas :
    # sa géométrie saute les passages où la rivière est une surface d'eau
    # (tronçons « fictifs »), si bien que l'Orne ou la Truyère n'y sont plus
    # que des morceaux épars.
    aire <- (bb[["xmax"]] - bb[["xmin"]]) * (bb[["ymax"]] - bb[["ymin"]]) / 1e6
    # ordre de Strahler minimal selon la taille : France entière = grands
    # cours d'eau seulement
    ordre_min <- if (aire > 400000) 8 else if (aire > 150000) 7 else if (aire > 25000) 6 else 5
    # numero_d_ordre est un texte côté serveur : « >= 5 » écarterait « 10 »
    # (la Loire), d'où une liste de valeurs
    cql <- sprintf("numero_d_ordre IN (%s) AND BBOX(geometrie,%.0f,%.0f,%.0f,%.0f,'EPSG:%d')",
                   paste0("'", ordre_min:20, "'", collapse = ","), bb[["xmin"]], bb[["ymin"]], bb[["xmax"]], bb[["ymax"]],
                   crs_travail())
    x <- tryCatch(wfs_ign("BDTOPO_V3:troncon_hydrographique", cql = cql,
                          proprietes = c("cleabs", "cpx_toponyme_de_cours_d_eau",
                                         "classe_de_largeur", "numero_d_ordre", "type_de_bras",
                                         "geometrie")),
                  error = function(e) {
                    if (grepl("T\u00e9l\u00e9chargement impossible", conditionMessage(e))) stop(e)
                    NULL
                  })
    if (!is.null(x) && nrow(x) > 0) {
      x <- x[sf::st_dimension(x) == 1, ]
      nom <- col_texte(x, c("cpx_toponyme_de_cours_d_eau", "toponyme", "nom"))
      larg <- col_texte(x, "classe_de_largeur")
      ordre <- suppressWarnings(as.integer(as.character(x$numero_d_ordre)))
      ordre[is.na(ordre)] <- ordre_min
      if (length(ordre) != nrow(x)) ordre <- rep(ordre_min, nrow(x))
      if (length(nom) != nrow(x)) nom <- rep(NA_character_, nrow(x))
      if (length(larg) != nrow(x)) larg <- rep(NA_character_, nrow(x))
      larg[is.na(larg)] <- ""
      # « Fleuve la Loire », « Rivière l'Èvre » : même nom que le cours lui-même
      nom <- sub("^(Fleuve|Rivi\u00e8re|Ruisseau)\\s+", "", nom)
      # aqueducs (souterrains pour l'essentiel) : hors de la carte
      garder <- !grepl("^Aqueduc", nom)
      x <- x[garder, ]; nom <- nom[garder]; larg <- larg[garder]; ordre <- ordre[garder]
      artificiel <- grepl("^(Canal|Rigole|Bief|Foss\u00e9|D\u00e9rivation)", nom)
      classe <- ifelse(grepl("Plus de 50|50 m et plus", larg), "principal",
                       ifelse(ordre >= 6 | grepl("5 et 15|15 et 50", larg), "riviere", "ruisseau"))
      # un cours d'eau nommé garde la même classe sur toute sa longueur (pas
      # de rivière qui change d'épaisseur en chemin) ; les plus longs du
      # territoire (au moins 60 % du plus long, et 40 km) sont « principaux »
      a_nom <- !is.na(nom)
      if (any(a_nom)) {
        rang <- c(ruisseau = 1, riviere = 2, principal = 3)
        r <- unname(rang[classe])
        lg <- tapply(as.numeric(sf::st_length(x))[a_nom], nom[a_nom], sum) / 1000
        mx <- tapply(r[a_nom], nom[a_nom], max)
        classe[a_nom] <- names(rang)[mx[nom[a_nom]]]
        longs <- names(lg)[lg >= max(40, 0.6 * max(lg))]
        classe[a_nom & nom %in% longs & !artificiel] <- "principal"
        classe[artificiel & classe == "principal"] <- "riviere"
      }
      # bras principal (le nom des fleuves suit ce bras, sans les bras
      # secondaires autour des îles)
      bras <- col_texte(x, "type_de_bras")
      if (length(bras) != nrow(x)) bras <- rep(NA_character_, nrow(x))
      return(sf::st_sf(nom = nom, classe = classe,
                       bras_principal = is.na(bras) | grepl("^Principal", bras),
                       geometry = sf::st_geometry(x)))
    }
    message("  (filtre serveur refus\u00e9 : couche cours_d_eau)")
    x <- tryCatch(wfs_ign("BDTOPO_V3:cours_d_eau", bb,
                          proprietes = c("cleabs", "toponyme", "importance", "geometrie")),
                  error = function(e) NULL)
    if (!is.null(x) && nrow(x) > 0) {
      x <- x[sf::st_dimension(x) == 1, ]
      nom <- col_texte(x, c("toponyme", "cpx_toponyme", "nom"))
      lg <- as.numeric(sf::st_length(x)) / 1000
      classe <- ifelse(lg > 40, "principal", ifelse(lg > 8, "riviere", "ruisseau"))
      # importance IGN (1 = fleuves ... 6 = ruisseaux), si elle est renseignée
      imp <- suppressWarnings(as.integer(as.character(x$importance %||% NA)))
      if (length(imp) == nrow(x) && any(!is.na(imp)))
        classe <- ifelse(is.na(imp), classe, ifelse(imp <= 2, "principal",
                                                    ifelse(imp <= 4, "riviere", "ruisseau")))
      return(sf::st_sf(nom = nom, classe = classe, geometry = sf::st_geometry(x)))
    }
    message("  (couche cours_d_eau indisponible : tron\u00e7ons nomm\u00e9s)")
  }
  x <- wfs_ign("BDTOPO_V3:troncon_hydrographique", bb,
               proprietes = c("cleabs", "cpx_toponyme_de_cours_d_eau",
                              "classe_de_largeur", "geometrie"))
  if (is.null(x)) return(NULL)
  x <- x[sf::st_dimension(x) == 1, ]
  nom <- col_texte(x, c("cpx_toponyme_de_cours_d_eau", "toponyme", "nom"))
  larg <- col_texte(x, "classe_de_largeur")
  classe <- ifelse(grepl("50|Plus", larg), "principal",
                   ifelse(grepl("5 et 15|15 et", larg), "riviere", "ruisseau"))
  # sur un grand territoire, on ne garde que les cours d'eau nommés
  garde <- if (grand) !is.na(nom) else rep(TRUE, length(nom))
  # les plus longs cours d'eau nommés passent en « principal »
  if (any(!is.na(nom))) {
    lg <- tapply(as.numeric(sf::st_length(x)), nom, sum) / 1000
    classe[nom %in% names(lg)[lg > 40] & classe != "principal"] <- "principal"
  }
  sf::st_sf(nom = nom, classe = classe, geometry = sf::st_geometry(x))[garde, ]
}

# Routes : filtre sur l'importance côté serveur si possible (CQL), sinon
# téléchargement complet puis filtre local
# attributs utiles seulement : réponses du WFS bien plus légères
props_routes <- c("cleabs", "importance", "cpx_numero", "geometrie")
props_surf <- c("cleabs", "cpx_toponyme_de_plan_d_eau", "cpx_toponyme_de_cours_d_eau",
                "nature", "geometrie")

telecharger_routes <- function(bb, imp) {
  cql <- sprintf("importance IN (%s) AND BBOX(geometrie,%.0f,%.0f,%.0f,%.0f,'EPSG:%d')",
                 paste0("'", imp, "'", collapse = ","),
                 bb[["xmin"]], bb[["ymin"]], bb[["xmax"]], bb[["ymax"]], crs_travail())
  x <- tryCatch(wfs_ign("BDTOPO_V3:troncon_de_route", cql = cql, proprietes = props_routes),
                error = function(e) {
                  if (grepl("T\u00e9l\u00e9chargement impossible", conditionMessage(e)))
                    stop(e)
                  message("  (filtre serveur refus\u00e9 : t\u00e9l\u00e9chargement complet)")
                  NULL
                })
  if (is.null(x)) {
    x <- wfs_ign("BDTOPO_V3:troncon_de_route", bb, proprietes = props_routes)
    if (is.null(x)) return(NULL)
  }
  x <- x[as.character(x$importance) %in% imp, ]
  sf::st_sf(importance = as.integer(as.character(x$importance)),
            nom = col_texte(x, c("cpx_numero", "numero", "cpx_toponyme_route_nommee")),
            geometry = sf::st_geometry(x))
}

# Voies ferrées en service : voies principales et LGV (pas les voies de
# service, tramways, métros ni funiculaires). Filtre côté serveur si possible.
props_fer <- c("cleabs", "nature", "etat_de_l_objet", "position_par_rapport_au_sol",
               "geometrie")
telecharger_voies_ferrees <- function(bb) {
  cql <- sprintf(paste0("nature IN ('Voie ferr\u00e9e principale','LGV') AND ",
                        "BBOX(geometrie,%.0f,%.0f,%.0f,%.0f,'EPSG:%d')"),
                 bb[["xmin"]], bb[["ymin"]], bb[["xmax"]], bb[["ymax"]], crs_travail())
  x <- tryCatch(wfs_ign("BDTOPO_V3:troncon_de_voie_ferree", cql = cql, proprietes = props_fer),
                error = function(e) {
                  if (grepl("T\u00e9l\u00e9chargement impossible", conditionMessage(e)))
                    stop(e)
                  message("  (filtre serveur refus\u00e9 : t\u00e9l\u00e9chargement complet)")
                  NULL
                })
  if (is.null(x) || nrow(x) == 0) {
    x <- wfs_ign("BDTOPO_V3:troncon_de_voie_ferree", bb, proprietes = props_fer)
    if (is.null(x)) return(NULL)
  }
  x <- x[sf::st_dimension(x) == 1, ]
  nat <- normaliser(col_texte(x, "nature"))
  etat <- normaliser(col_texte(x, "etat_de_l_objet"))
  garde <- grepl("principale|lgv", nat) & (is.na(etat) | grepl("service", etat))
  if (!any(garde)) garde <- !grepl("service|tram|metro|funic|transport urbain", nat)
  x <- x[garde, ]
  if (nrow(x) == 0) return(NULL)
  pos <- suppressWarnings(as.numeric(as.character(x$position_par_rapport_au_sol %||% 0)))
  sf::st_sf(nature = ifelse(grepl("lgv", nat[garde]), "LGV", "Voie principale"),
            tunnel = !is.na(pos) & pos < 0,
            geometry = sf::st_geometry(x))
}

# Départements de l'emprise (limites seulement)
departements_emprise <- function(bb) {
  bb <- arrondir_km(bb)
  en_cache(fichier_cache("departements", bb), garder_vide = FALSE, calcul = function() {
    essais <- c(list(list(couche = couches_admin("departement")[1], bbox = bb,
                          proprietes = c("nom_officiel", "code_insee", "geometrie"))),
                lapply(couches_admin("departement"), function(cn) list(couche = cn, bbox = bb)))
    x <- wfs_premier(essais, cle = "d\u00e9partements bbox", verbeux = TRUE)
    if (is.null(x)) return(NULL)
    sf::st_sf(nom = col_texte(x, c("nom_officiel", "nom", "nom_m")),
              code = col_texte(x, c("code_insee", "insee_dep")),
              geometry = sf::st_geometry(x))
  })
}

#' @export
print.fondcarto <- function(x, ...) {
  b <- x$emprise
  cat("<fondcarto> ", x$zone$nom[1], "\n", sep = "")
  epsg <- sf::st_crs(x$zone)$epsg
  cat(sprintf("  emprise : %.0f x %.0f km (%s)\n",
              (b$xmax - b$xmin) / 1000, (b$ymax - b$ymin) / 1000,
              if (isTRUE(epsg == 2154)) "Lambert-93" else paste0("EPSG:", epsg)))
  if (!is.null(x$mnt))
    cat(sprintf("  mnt          : %d x %d px, %g m, altitude %s m\n",
                terra::ncol(x$mnt), terra::nrow(x$mnt), terra::res(x$mnt)[1],
                paste(round(terra::minmax(x$mnt)), collapse = " \u00e0 ")))
  for (n in c("communes", "departements", "iris", "eau_lignes", "eau_surfaces", "glaciers",
              "urbain", "routes", "voies_ferrees", "villes", "sommets", "courbes", "vegetation"))
    if (!is.null(x[[n]])) cat(sprintf("  %-12s : %d objets\n", n, nrow(x[[n]])))
  invisible(x)
}

# Plans d'eau : sur un grand territoire, filtre de surface côté serveur
# (fonction CQL area()), sinon téléchargement complet puis filtre local
telecharger_surfaces_eau <- function(bb, seuil_m2 = NULL) {
  x <- NULL
  if (!is.null(seuil_m2)) {
    # la géométrie native du service est en degrés : seuil converti en degrés²
    lat <- mean(sf::st_bbox(sf::st_transform(sf::st_as_sfc(bb), 4326))[c(2, 4)])
    seuil_deg2 <- seuil_m2 / (111320^2 * cos(lat * pi / 180))
    cql <- sprintf("area(geometrie) > %.3e AND BBOX(geometrie,%.0f,%.0f,%.0f,%.0f,'EPSG:%d')",
                   seuil_deg2 * 0.5, bb[["xmin"]], bb[["ymin"]], bb[["xmax"]], bb[["ymax"]], crs_travail())
    x <- tryCatch(wfs_ign("BDTOPO_V3:surface_hydrographique", cql = cql, essais = 1,
                          proprietes = props_surf),
                  error = function(e) NULL)
    if (is.null(x)) message("  (filtre serveur refus\u00e9 : t\u00e9l\u00e9chargement complet)")
  }
  if (is.null(x)) x <- wfs_ign("BDTOPO_V3:surface_hydrographique", bb, proprietes = props_surf)
  if (is.null(x)) return(NULL)
  x <- sf::st_make_valid(x)
  x <- x[sf::st_dimension(x) == 2, ]
  if (!is.null(seuil_m2)) x <- x[as.numeric(sf::st_area(x)) > seuil_m2, ]
  sf::st_sf(nom = col_texte(x, c("cpx_toponyme_de_plan_d_eau",
                                 "cpx_toponyme_de_cours_d_eau", "toponyme")),
            nature = col_texte(x, "nature"),
            geometry = sf::st_geometry(x))
}

# IRIS d'une emprise (attributs utiles seulement, plus léger)
iris_emprise <- function(bb) {
  bb <- arrondir_km(bb)
  en_cache(fichier_cache("iris", bb), garder_vide = FALSE, calcul = function() {
    x <- wfs_ign("STATISTICALUNITS.IRIS:contours_iris", bb, verbeux = TRUE,
                 proprietes = c("code_iris", "nom_iris", "type_iris", "code_insee",
                                "nom_commune", "geometrie"))
    if (is.null(x)) stop("IRIS indisponibles sur le WFS IGN.", call. = FALSE)
    sf::st_sf(code_iris = col_texte(x, "code_iris"), nom_iris = col_texte(x, "nom_iris"),
              type_iris = col_texte(x, "type_iris"), code_insee = col_texte(x, "code_insee"),
              nom_commune = col_texte(x, "nom_commune"), geometry = sf::st_geometry(x))
  })
}

# Villes à étiqueter : les communes les plus peuplées de la zone (à défaut de
# population, préfectures et sous-préfectures), un point au centre de chacune
choisir_villes <- function(com, zone, bb, n, ajout = NULL) {
  if (is.null(com) || nrow(com) == 0 || (n <= 0 && length(ajout) == 0)) return(NULL)
  pts <- if (all(sf::st_geometry_type(com) == "POINT")) com else
    suppressWarnings(sf::st_point_on_surface(sf::st_make_valid(com)))
  # candidates : les communes dont le centre est sur la carte (un peu en
  # retrait des bords) ; les plus peuplées d'abord, celles de la zone
  # comptant triple (une grande ville voisine reste étiquetée)
  m <- 0.04 * min(bb[["xmax"]] - bb[["xmin"]], bb[["ymax"]] - bb[["ymin"]])
  xy <- sf::st_coordinates(pts)
  visible <- xy[, 1] > bb[["xmin"]] + m & xy[, 1] < bb[["xmax"]] - m &
             xy[, 2] > bb[["ymin"]] + m & xy[, 2] < bb[["ymax"]] - m
  dans <- lengths(sf::st_intersects(pts, zone)) > 0
  if (any(!is.na(com$population))) {
    rang <- -com$population * ifelse(dans, 3, 1)
  } else if (any(!is.na(com$statut))) {
    rang <- match(normaliser(com$statut), c("prefecturederegion", "prefecture",
                                            "sousprefecture"), nomatch = 9) - dans / 2
  } else {
    message("  (ni population ni statut dans la couche communes : villes non choisies)")
    return(NULL)
  }
  rang[!visible] <- NA
  ordre <- utils::head(order(rang, na.last = NA), max(0, n))
  # « prefectures » : préfecture(s) et sous-préfectures de la zone
  if (any(normaliser(ajout) == "prefectures")) {
    st <- categorie_ville(pts$statut, nrow(pts))
    pf <- which(st != "autre" & dans)
    # grand territoire (plus de 6 préfectures : région, France) : préfectures
    # seules, les sous-préfectures chargeraient trop la carte
    if (sum(st[pf] == "pref") > 6) pf <- pf[st[pf] == "pref"]
    pf <- pf[order(st[pf] != "pref", -ifelse(is.na(pts$population[pf]), 0, pts$population[pf]))]
    ordre <- unique(c(pf, ordre))
    ajout <- ajout[normaliser(ajout) != "prefectures"]
  }
  # communes ajoutées à la main (par nom ou code INSEE), même petites
  if (length(ajout)) {
    cle <- normaliser(pts$nom)
    codes <- if (is.null(pts$code)) rep(NA_character_, nrow(pts)) else as.character(pts$code)
    for (a in ajout) {
      i <- which(cle == normaliser(a) | codes %in% a)
      if (length(i) > 1) {               # homonymes : celle de la zone, la plus peuplée
        i <- i[order(!dans[i], -ifelse(is.na(pts$population[i]), 0, pts$population[i]))][1]
      }
      if (length(i) == 0) {
        message("  (ville \u00ab ", a, " \u00bb introuvable sur la carte)")
      } else if (!i %in% ordre) ordre <- c(ordre, i)
    }
  }
  if (length(ordre) == 0) return(NULL)
  garde <- intersect(c("nom", "population", "statut"), names(pts))
  v <- pts[ordre, garde]
  if (!"statut" %in% names(v)) v$statut <- NA_character_
  v$rang <- seq_len(nrow(v))
  v
}

# Communes d'une emprise (Lambert-93), colonnes harmonisées : nom, code,
# population, statut. Requête par emprise seulement (sans filtre sur des
# attributs dont le nom change selon les versions IGN). Avec cache.
communes_emprise <- function(bb) {
  bb <- arrondir_km(bb)
  com <- en_cache(fichier_cache("communes_v2", bb), garder_vide = FALSE, calcul = function() {
    # la couche principale avec seulement les attributs utiles (plus léger)
    essais <- c(list(list(couche = couches_admin("commune")[1], bbox = bb,
                          proprietes = c("nom_officiel", "code_insee", "population",
                                         "statut", "geometrie"))),
                lapply(couches_admin("commune"), function(cn) list(couche = cn, bbox = bb)))
    x <- wfs_premier(essais, cle = "communes bbox", verbeux = TRUE)
    if (is.null(x)) stop("Communes indisponibles sur le WFS IGN.", call. = FALSE)
    pop <- intersect(c("population", "population_municipale"), names(x))
    sf::st_sf(nom = col_texte(x, c("nom_officiel", "nom", "nom_m")),
              code = col_texte(x, c("code_insee", "insee_com")),
              population = if (length(pop)) suppressWarnings(
                as.numeric(as.character(x[[pop[1]]]))) else NA_real_,
              statut = col_texte(x, c("statut", "statut_commune")),
              geometry = sf::st_geometry(x))
  })
  # surface de la commune entière (avant découpe à l'emprise), pour les densités
  if (!is.null(com) && !"surface_km2" %in% names(com))
    com$surface_km2 <- as.numeric(sf::st_area(com)) / 1e6
  com
}

# Points des villes d'une emprise : chefs-lieux de commune (points) joints à
# la population des communes (attributs seuls, sans géométrie). Repli : centre
# des contours de communes.
villes_emprise <- function(bb, com = NULL) {
  bb <- arrondir_km(bb)
  en_cache(fichier_cache("villes", bb), garder_vide = FALSE, calcul = function() {
    couche <- "LIMITES_ADMINISTRATIVES_EXPRESS.LATEST:"
    att <- tryCatch(wfs_ign(paste0(couche, "commune"), bb, verbeux = TRUE,
                            proprietes = c("nom_officiel", "code_insee", "population", "statut")),
                    error = function(e) NULL)
    cl <- tryCatch(wfs_ign(paste0(couche, "chef_lieu_de_commune"), bb, verbeux = TRUE,
                           proprietes = c("nom_officiel", "code_insee_de_la_commune",
                                          "geometrie")),
                   error = function(e) NULL)
    if (!is.null(att) && !is.null(cl) && nrow(cl) > 0) {
      att <- sf::st_drop_geometry(att)
      i <- match(as.character(cl$code_insee_de_la_commune), as.character(att$code_insee))
      return(sf::st_sf(nom = col_texte(cl, "nom_officiel"),
                       code = as.character(cl$code_insee_de_la_commune),
                       population = if ("population" %in% names(att))
                         suppressWarnings(as.numeric(att$population[i])) else NA_real_,
                       statut = if ("statut" %in% names(att))
                         as.character(att$statut[i]) else NA_character_,
                       geometry = sf::st_geometry(cl)))
    }
    message("  (chefs-lieux indisponibles : centres des communes)")
    if (is.null(com)) com <- communes_emprise(bb)
    com
  })
}

# Sommets nommés de l'emprise (BD TOPO, détail orographique). Cache brut.
sommets_emprise <- function(bb) {
  bb <- arrondir_km(bb)
  en_cache(fichier_cache("sommets_v2", bb), garder_vide = FALSE, calcul = function() {
    cql <- sprintf("nature IN ('Sommet','Pic','Volcan') AND BBOX(geometrie,%.0f,%.0f,%.0f,%.0f,'EPSG:%d')",
                   bb[["xmin"]], bb[["ymin"]], bb[["xmax"]], bb[["ymax"]], crs_travail())
    x <- tryCatch(wfs_ign("BDTOPO_V3:detail_orographique", cql = cql, essais = 1,
                          proprietes = c("nature", "toponyme", "geometrie")),
                  error = function(e) NULL)
    if (is.null(x)) {
      x <- wfs_ign("BDTOPO_V3:detail_orographique", bb)
      if (is.null(x)) return(NULL)
      x <- x[grepl("sommet|pic|volcan", normaliser(x$nature)), ]
    }
    nom <- col_texte(x, "toponyme")
    x <- x[!is.na(nom) & nzchar(nom), ]
    if (nrow(x) == 0) return(NULL)
    sf::st_sf(nom = col_texte(x, "toponyme"), geometry = sf::st_geometry(x))
  })
}

# Altitudes précises (RGE ALTI) par le service d'altimétrie de la
# Géoplateforme, par paquets de 100 points. NA si le service ne répond pas.
altitudes_ign <- function(pts) {
  ll <- sf::st_coordinates(sf::st_transform(pts, 4326))
  z <- rep(NA_real_, nrow(ll))
  for (k in split(seq_len(nrow(ll)), ceiling(seq_len(nrow(ll)) / 100))) {
    url <- paste0("https://data.geopf.fr/altimetrie/1.0/calcul/alti/rest/elevation.json?",
                  "lon=", paste(sprintf("%.6f", ll[k, 1]), collapse = "%7C"),
                  "&lat=", paste(sprintf("%.6f", ll[k, 2]), collapse = "%7C"),
                  "&resource=ign_rge_alti_wld&zonly=true")
    f <- tempfile(fileext = ".json")
    ok <- tryCatch({ telecharger(url, f, essais = 2); TRUE }, error = function(e) FALSE)
    if (!ok) next
    txt <- paste(readLines(f, warn = FALSE), collapse = "")
    v <- suppressWarnings(as.numeric(strsplit(
      gsub(".*\\[|\\].*", "", txt), ",")[[1]]))
    if (length(v) == length(k)) z[k] <- v
    unlink(f)
  }
  z[z < -500] <- NA     # « sans donnée »
  z
}

# Les n plus hauts sommets nommés de la zone : tri grossier sur le MNT, puis
# altitude précise par le service IGN pour les meilleurs candidats
choisir_sommets <- function(bb, zone, n, mnt = NULL) {
  # résultat gardé en cache (les altitudes précises demandent un appel réseau)
  en_cache(fichier_cache(paste0("sommets2_top", n), arrondir_km(bb)), garder_vide = FALSE,
           calcul = function() choisir_sommets_calcul(bb, zone, n, mnt))
}

choisir_sommets_calcul <- function(bb, zone, n, mnt = NULL) {
  s <- sommets_emprise(bb)
  if (is.null(s) || n <= 0) return(NULL)
  dans <- lengths(sf::st_intersects(s, zone)) > 0
  if (any(dans)) s <- s[dans, ]
  # un seul point par nom (certains sommets sont saisis plusieurs fois)
  if (!is.null(mnt)) {
    z0 <- terra::extract(mnt, terra::vect(s))[, 2]
    s <- s[order(-z0), ]
    s <- s[!duplicated(s$nom), ]
    s <- utils::head(s, max(3 * n, 15))
  } else if (nrow(s) > 500) {
    message("  (sans MNT : seuls 500 sommets sont compar\u00e9s)")
    s <- s[seq_len(500), ]
  }
  s$altitude <- round(altitudes_ign(s))
  if (all(is.na(s$altitude)) && !is.null(mnt))
    s$altitude <- round(terra::extract(mnt, terra::vect(s))[, 2])
  s <- s[!is.na(s$altitude), ]
  s <- s[order(-s$altitude), ]
  s <- s[!duplicated(s$nom), ]
  s <- utils::head(s, n)
  if (nrow(s) == 0) return(NULL)
  s$rang <- seq_len(nrow(s))
  s
}

# Équidistance « ronde » : une quinzaine de courbes sur l'étendue du relief
equidistance_auto <- function(mnt) {
  q <- as.numeric(terra::global(mnt, function(v)
    stats::quantile(v, c(0.01, 0.99), na.rm = TRUE)))
  etendue <- diff(q)
  if (!is.finite(etendue) || etendue <= 0) return(NA_real_)
  ronds <- c(1, 2, 5, 10, 20, 25, 50, 100, 200, 250, 500)
  ronds[which.min(abs(ronds - etendue / 15))]
}

# Courbes de niveau tirées du MNT, lissé pour des tracés propres.
# Colonnes : altitude, maitresse (TRUE tous les 5 intervalles).
courbes_niveau <- function(mnt, equidistance = NULL) {
  eq <- equidistance %||% equidistance_auto(mnt)
  if (!is.finite(eq) || eq <= 0) return(NULL)
  m <- terra::focal(mnt, w = 5, fun = "mean", na.rm = TRUE, na.policy = "omit")
  rg <- as.numeric(terra::global(m, "range", na.rm = TRUE))
  niveaux <- seq(ceiling(max(rg[1], 0.1) / eq) * eq, floor(rg[2] / eq) * eq, by = eq)
  niveaux <- niveaux[niveaux > 0]
  if (length(niveaux) == 0) return(NULL)
  if (length(niveaux) > 400) niveaux <- niveaux[seq(1, length(niveaux), by = 5)]
  ct <- sf_depuis_terra(terra::as.contour(m, levels = niveaux))
  if (nrow(ct) == 0) return(NULL)
  # une ligne par tracé ; on écarte les petites boucles (buttes, creux, bruit
  # du MNT), qui feraient des points sur la carte : moins de 1/80 du côté
  ct <- suppressWarnings(sf::st_cast(sf::st_cast(ct, "MULTILINESTRING"), "LINESTRING"))
  e <- terra::ext(mnt)
  lg_min <- max(e$xmax - e$xmin, e$ymax - e$ymin) / 80
  ct <- ct[as.numeric(sf::st_length(ct)) >= lg_min, ]
  if (nrow(ct) == 0) return(NULL)
  alt <- as.numeric(ct$level)
  x <- sf::st_sf(altitude = alt, maitresse = (round(alt / eq) %% 5) == 0,
                 geometry = sf::st_geometry(ct))
  x <- suppressWarnings(sf::st_simplify(x, dTolerance = terra::res(mnt)[1] / 2))
  structure(x, equidistance = eq)
}

# Forêts et bois (BD TOPO, zone_de_vegetation : nature « Forêt … » ou
# « Bois »), fusionnés et allégés. Filtres côté serveur si possible.
telecharger_vegetation <- function(bb, seuil_m2) {
  lat <- mean(sf::st_bbox(sf::st_transform(sf::st_as_sfc(bb), 4326))[c(2, 4)])
  seuil_deg2 <- seuil_m2 / (111320^2 * cos(lat * pi / 180))
  cql <- sprintf(paste0("(nature LIKE 'For%%' OR nature='Bois') AND area(geometrie) > %.3e",
                        " AND BBOX(geometrie,%.0f,%.0f,%.0f,%.0f,'EPSG:%d')"),
                 seuil_deg2 * 0.5, bb[["xmin"]], bb[["ymin"]], bb[["xmax"]], bb[["ymax"]],
                 crs_travail())
  x <- tryCatch(wfs_ign("BDTOPO_V3:zone_de_vegetation", cql = cql, essais = 2,
                        proprietes = c("cleabs", "nature", "geometrie")),
                error = function(e) NULL)
  if (is.null(x)) {
    message("  (filtre serveur refus\u00e9 : t\u00e9l\u00e9chargement complet, long)")
    x <- wfs_ign("BDTOPO_V3:zone_de_vegetation", bb,
                 proprietes = c("cleabs", "nature", "geometrie"))
    if (is.null(x)) return(NULL)
  }
  x <- x[grepl("^for|^bois", normaliser(x$nature)), ]
  if (nrow(x) == 0) return(NULL)
  g <- sf::st_geometry(sf::st_make_valid(x))
  g <- g[sf::st_dimension(g) == 2]
  g <- g[as.numeric(sf::st_area(g)) > seuil_m2]
  if (length(g) == 0) return(NULL)
  tol <- max(5, sqrt(seuil_m2) / 20)
  g <- sf::st_simplify(sf::st_union(g), dTolerance = tol)
  g <- sf::st_cast(g, "POLYGON")
  sf::st_sf(geometry = g)
}

# Un SpatRaster (terra) ne survit pas à save() / saveRDS() : au rechargement
# d'un fond, le MNT est relu dans son fichier du cache et redécoupé
#' @export
`$.fondcarto` <- function(x, name) {
  v <- .subset2(x, name)
  if (identical(name, "mnt") && !is.null(v) && !raster_valide(v)) {
    f <- .subset2(x, "infos")$mnt_fichier
    b <- .subset2(x, "emprise")
    if (!is.null(f) && nzchar(f) && file.exists(f)) {
      v <- terra::crop(terra::rast(f), terra::ext(b[["xmin"]], b[["xmax"]],
                                                  b[["ymin"]], b[["ymax"]]))
    } else {
      warning("Relief introuvable (fond recharg\u00e9 sans son fichier de cache) : ",
              "relancez get_carto().", call. = FALSE)
      v <- NULL
    }
  }
  v
}

raster_valide <- function(r) {
  isTRUE(tryCatch({ terra::ncol(r); TRUE }, error = function(e) FALSE))
}


# Emprise d'une commune sans ses îlots lointains : Cayenne compte des îlets
# en mer, à des dizaines de km, qui faisaient une emprise de 50 km pour une
# commune de quelques km. On garde les morceaux importants (au moins 5 % du
# plus grand) ou proches (moins de 3 km du plus grand).
emprise_principale <- function(zone) {
  if (!identical(zone$type[1], "commune")) return(sf::st_bbox(zone))
  parts <- tryCatch(sf::st_cast(sf::st_geometry(zone), "POLYGON"), error = function(e) NULL)
  if (is.null(parts) || length(parts) < 2) return(sf::st_bbox(zone))
  aire <- as.numeric(sf::st_area(parts))
  grand <- parts[which.max(aire)]
  garde <- aire >= 0.05 * max(aire) |
    as.numeric(sf::st_distance(parts, grand))[seq_along(parts)] < 3000
  if (all(garde)) return(sf::st_bbox(zone))
  message("(", sum(!garde), " \u00eelot", if (sum(!garde) > 1) "s",
          " \u00e9loign\u00e9", if (sum(!garde) > 1) "s", " de la commune laiss\u00e9",
          if (sum(!garde) > 1) "s", " hors du cadre)")
  sf::st_bbox(parts[garde])
}


# Bâti continu d'une ville : taches reliées entre elles (écart de moins de
# 120 m : une rue, une voie ferrée, une petite rivière) et touchant la zone
bati_continu <- function(u, zone, ecart = 120) {
  if (is.null(u) || !nrow(u)) return(u)
  z <- sf::st_union(sf::st_transform(sf::st_geometry(zone), sf::st_crs(u)))
  amas <- suppressWarnings(sf::st_cast(sf::st_union(sf::st_buffer(sf::st_geometry(u), ecart / 2)),
                                       "POLYGON"))
  amas <- amas[lengths(sf::st_intersects(amas, z)) > 0]
  if (!length(amas)) return(u[0, ])
  # une seule tache : l'agglomération qui couvre le plus la ville choisie
  commun <- vapply(seq_along(amas), function(i)
    sum(as.numeric(sf::st_area(suppressWarnings(sf::st_intersection(amas[i], z))))), 0)
  amas <- amas[which.max(commun)]
  garde <- u[lengths(sf::st_intersects(u, amas)) > 0, ]
  # taches réunies (les rues entre deux quartiers comblées puis rendues)
  g <- sf::st_union(sf::st_buffer(sf::st_union(sf::st_geometry(garde)), ecart / 2))
  g <- sf::st_buffer(g, -ecart / 2)
  sf::st_sf(geometry = sf::st_sfc(g, crs = sf::st_crs(u)))
}
