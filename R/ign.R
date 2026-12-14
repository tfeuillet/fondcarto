# Accès aux services de la Géoplateforme IGN (data.geopf.fr), sans clé.
# Fonctions internes : rien ici n'est exporté.

url_wfs <- "https://data.geopf.fr/wfs/ows"
url_wmsr <- "https://data.geopf.fr/wms-r"

# Nom lisible de ce qu'une URL IGN télécharge, pour les messages
.noms_couches <- c(
  troncon_hydrographique = "cours d'eau", surface_hydrographique = "plans d'eau",
  zone_d_habitation = "zones b\u00e2ties", troncon_de_route = "routes",
  zone_de_vegetation = "for\u00eats", troncon_de_voie_ferree = "voies ferr\u00e9es", detail_orographique = "sommets",
  commune = "communes", departement = "d\u00e9partements", region = "r\u00e9gions",
  chef_lieu_de_commune = "chefs-lieux", contours_iris = "IRIS",
  pnr = "parcs naturels r\u00e9gionaux", parc_national = "parcs nationaux",
  ELEVATIONGRIDCOVERAGE = "relief (MNT)", SRTM3 = "relief (SRTM)")
quoi_url <- function(url) {
  c <- regmatches(url, regexpr("(TYPENAMES|LAYERS)=[^&]+", url))
  if (!length(c)) return("donn\u00e9es IGN")
  c <- utils::URLdecode(sub("^[A-Z]+=", "", c))
  for (k in names(.noms_couches)) if (grepl(k, c, fixed = TRUE))
    return(paste0(.noms_couches[[k]], " (", c, ")"))
  c
}

quoi_court <- function(couche) {
  for (k in names(.noms_couches)) if (grepl(k, couche, fixed = TRUE))
    return(.noms_couches[[k]])
  couche
}

# Nombre d'objets annoncé à la fin d'une réponse GeoJSON (GeoServer)
nombre_annonce <- function(f) {
  n <- file.size(f)
  con <- file(f, "rb"); on.exit(close(con))
  seek(con, max(0, n - 600))
  fin <- rawToChar(readBin(con, "raw", 600))
  m <- regmatches(fin, regexpr('"(numberMatched|totalFeatures)"\\s*:\\s*[0-9]+', fin))
  if (!length(m)) return(NA_real_)
  as.numeric(sub(".*:\\s*", "", m))
}

# Durée maximale de chaque essai : une requête IGN répond d'habitude en
# quelques secondes ; quand elle reste bloquée, la relancer aussitôt est
# souvent instantané. Délais courts d'abord, le dernier essai sans limite
# courte (connexion lente, très grosse page).
delais_ign <- function(essais, premier = 12) {
  c(utils::head(c(premier, 2 * premier, 4 * premier), essais - 1), getOption("timeout"))
}

# Téléchargement d'une URL vers un fichier, avec plusieurs essais
telecharger <- function(url, fichier, essais = 4, attente = 2, delais = NULL) {
  # delais : durée maximale de chaque essai (s). Une page WFS arrive d'habitude
  # en quelques secondes ; quand le serveur IGN « s'endort » sur une requête
  # (2 minutes et plus), mieux vaut l'abandonner et la relancer tout de suite.
  # Le dernier essai garde le délai long (connexions lentes).
  quoi <- NULL
  derniere <- ""
  for (i in seq_len(essais)) {
    d <- if (is.null(delais)) NA else delais[min(i, length(delais))]
    if (!is.na(d)) {
      ancien <- options(timeout = d)
      on.exit(options(ancien), add = TRUE)
    }
    ok <- tryCatch({
      suppressWarnings(utils::download.file(url, fichier, mode = "wb",
                                            quiet = TRUE))
      file.exists(fichier) && file.size(fichier) > 0
    }, error = function(e) {
      derniere <<- conditionMessage(e)
      quoi <<- quoi %||% quoi_url(url)
      if (i < essais) {
        if (!is.na(d) && grepl("[Tt]imeout|d\u00e9lai", derniere))
          message("    Le serveur IGN (data.geopf.fr) met plus de ", d, " s \u00e0 envoyer ",
                  quoi, " : requ\u00eate relanc\u00e9e (essai ", i + 1, "/", essais, ").\n",
                  "    C'est une lenteur du serveur, pas une erreur de votre part : ",
                  "rien \u00e0 faire, le calcul continue.")
        else
          message("    Pas de r\u00e9ponse du serveur IGN (data.geopf.fr) pour ", quoi,
                  " (essai ", i, "/", essais, ") : nouvel essai dans ", attente * i,
                  " s. Rien \u00e0 faire, le calcul continue.")
      }
      FALSE
    })
    if (!is.na(d)) options(ancien)
    if (ok) return(invisible(TRUE))
    # délai dépassé : on relance tout de suite (souvent la réponse arrive
    # alors en une seconde) ; autre erreur : courte pause
    if (i < essais && !grepl("[Tt]imeout|d\u00e9lai", derniere)) Sys.sleep(attente * i)
  }
  stop("T\u00e9l\u00e9chargement impossible apr\u00e8s ", essais, " essais : ",
       quoi %||% quoi_url(url), ".\n",
       "Causes probables :\n",
       "  - le serveur IGN (data.geopf.fr) est surcharg\u00e9 ou en maintenance ",
       "(fr\u00e9quent, quelques minutes) ;\n",
       "  - pas d'acc\u00e8s \u00e0 Internet depuis R (connexion, proxy, pare-feu).\n",
       "\u00c0 faire : relancez la m\u00eame commande dans quelques minutes ; ",
       "ce qui est d\u00e9j\u00e0 t\u00e9l\u00e9charg\u00e9 est gard\u00e9 en cache.\n",
       "D\u00e9tail technique : ", substr(derniere, 1, 200), "\n  ", url,
       call. = FALSE)
}

# Système de coordonnées de travail : Lambert-93 en métropole, UTM local
# outre-mer (fixé par get_carto() d'après la zone, le temps du calcul)
.etat <- new.env(parent = emptyenv())
.etat$crs <- 2154
crs_travail <- function() .etat$crs

# Projection adaptée à une zone (n'importe quel CRS) d'après sa position
crs_local <- function(g) {
  b <- sf::st_bbox(sf::st_transform(sf::st_geometry(g), 4326))
  lon <- mean(b[c("xmin", "xmax")]); lat <- mean(b[c("ymin", "ymax")])
  if (lon > 54 && lon < 57 && lat > -22 && lat < -20) return(2975)        # La R\u00e9union
  if (lon > -63.5 && lon < -60 && lat > 13.5 && lat < 18.5) return(5490)  # Antilles
  if (lon > -55.5 && lon < -51 && lat > 1.5 && lat < 6.5) return(2972)    # Guyane
  if (lon > 44.5 && lon < 45.8 && lat > -13.5 && lat < -12) return(4471)  # Mayotte
  2154
}

# Encodage d'une valeur dans une URL
enc <- function(x) utils::URLencode(x, reserved = TRUE)

# Construit l'URL d'une page WFS GetFeature (résultat en Lambert-93)
url_getfeature <- function(couche, bbox_l93 = NULL, cql = NULL,
                           page = 5000, debut = 0, tri = NULL, proprietes = NULL) {
  u <- paste0(url_wfs, "?SERVICE=WFS&VERSION=2.0.0&REQUEST=GetFeature",
              "&TYPENAMES=", couche,
              "&OUTPUTFORMAT=application/json&SRSNAME=EPSG:", crs_travail(),
              "&COUNT=", format(page, scientific = FALSE),
              "&STARTINDEX=", format(debut, scientific = FALSE))
  if (!is.null(cql)) {
    u <- paste0(u, "&CQL_FILTER=", enc(cql))
  } else if (!is.null(bbox_l93)) {
    # BBOX en WGS84 (EPSG:4326 = latitude d'abord en WFS 2.0)
    bb_ll <- sf::st_bbox(sf::st_transform(sf::st_as_sfc(bbox_l93), 4326))
    u <- paste0(u, "&BBOX=",
                paste(sprintf("%.5f", bb_ll[c("ymin", "xmin", "ymax", "xmax")]),
                      collapse = ","), ",urn:ogc:def:crs:EPSG::4326")
  }
  if (!is.null(tri)) u <- paste0(u, "&SORTBY=", tri)
  # seulement certains attributs (sans "geometrie" : réponse très légère)
  if (!is.null(proprietes)) u <- paste0(u, "&PROPERTYNAME=", paste(proprietes, collapse = ","))
  u
}

# Lit une réponse GeoJSON ; renvoie NULL (avec le début du message du serveur)
# si ce n'est pas du GeoJSON (exception WFS : couche ou attribut inconnus…)
lire_geojson <- function(f) {
  debut <- readChar(f, min(file.size(f), 400), useBytes = TRUE)
  if (!grepl("^\\s*\\{", debut)) {
    attr_msg <- gsub("\\s+", " ", debut)
    return(structure(list(), class = "erreur_wfs", msg = attr_msg))
  }
  # certains objets (grandes surfaces en eau, côte) dépassent la limite de
  # taille par objet du lecteur GeoJSON de GDAL (200 Mo) : on la lève
  ancien <- Sys.getenv("OGR_GEOJSON_MAX_OBJ_SIZE", NA)
  Sys.setenv(OGR_GEOJSON_MAX_OBJ_SIZE = "0")
  on.exit(if (is.na(ancien)) Sys.unsetenv("OGR_GEOJSON_MAX_OBJ_SIZE")
          else Sys.setenv(OGR_GEOJSON_MAX_OBJ_SIZE = ancien), add = TRUE)
  x <- tryCatch(sf::st_read(f, quiet = TRUE),
                error = function(e) structure(list(), class = "erreur_wfs",
                                              msg = conditionMessage(e)))
  x
}

#' Téléchargement d'une couche WFS de la Géoplateforme (paginé par 5000).
#' Renvoie un sf en Lambert-93, éventuellement vide. Erreur si le serveur
#' refuse la requête.
#' @noRd
wfs_ign <- function(couche, bbox_l93 = NULL, cql = NULL, page = 5000,
                    tri = NULL, verbeux = TRUE, max_objets = Inf, essais = 4,
                    proprietes = NULL) {
  morceaux <- list(); debut <- 0
  t0 <- Sys.time()
  pb <- NULL
  # attributs demandés inconnus du serveur (versions IGN) : on retombe une
  # fois sur la couche complète
  if (!is.null(proprietes) && isTRUE(.memo[[paste0("sans_prop_", couche)]]))
    proprietes <- NULL
  repeat {
    url <- url_getfeature(couche, bbox_l93, cql, page, debut, tri, proprietes)
    # on dit ce qu'on attend : une requête IGN peut rester muette un moment
    if (verbeux && debut == 0)
      message("  IGN ", quoi_court(couche), " : demande envoy\u00e9e au serveur, ",
              "t\u00e9l\u00e9chargement en cours...")
    f <- tempfile(fileext = ".json")
    on.exit(unlink(f), add = TRUE)
    # pages WFS : relancées après 12, 24 puis 48 s, le dernier essai sans limite courte
    telecharger(url, f, essais = essais,
                delais = delais_ign(essais))
    x <- lire_geojson(f)
    if (inherits(x, "erreur_wfs") && !is.null(proprietes) && debut == 0) {
      .memo[[paste0("sans_prop_", couche)]] <- TRUE
      proprietes <- NULL
      next
    }
    if (inherits(x, "erreur_wfs"))
      stop("Le serveur IGN (data.geopf.fr) a refus\u00e9 la demande de ",
           quoi_url(paste0("TYPENAMES=", couche)), ".\n",
           "Souvent passager (serveur en maintenance) : relancez dans quelques ",
           "minutes. Si cela dure, la couche a peut-\u00eatre chang\u00e9 de nom ",
           "\u00e0 l'IGN : signalez-le sur https://github.com/tfeuillet/fondcarto/issues.\n",
           "R\u00e9ponse du serveur : ", substr(attr(x, "msg"), 1, 300), call. = FALSE)
    if (nrow(x) > 0) morceaux[[length(morceaux) + 1]] <- x
    fin <- nrow(x) < page || debut + nrow(x) >= max_objets
    # nombre total d'objets annoncé par le serveur : barre en pages
    if (debut == 0 && !fin && verbeux) {
      tot <- nombre_annonce(f)
      pb <- barre(paste0("  ", quoi_court(couche)),
                  if (is.na(tot)) NA else ceiling(min(tot, max_objets) / page))
    }
    avancer(pb)
    if (fin) {
      if (verbeux) message("  IGN ", couche, " : ", debut + nrow(x), " objets (",
                           round(as.numeric(difftime(Sys.time(), t0, units = "secs"))), " s)")
      break
    }
    debut <- debut + page
  }
  if (length(morceaux) == 0) return(NULL)
  # les pages peuvent avoir des colonnes différentes : on les aligne
  cols <- Reduce(union, lapply(morceaux, function(m) names(sf::st_drop_geometry(m))))
  morceaux <- lapply(morceaux, function(m) {
    for (cl in setdiff(cols, names(m))) m[[cl]] <- NA
    sf::st_sf(sf::st_drop_geometry(m)[, cols, drop = FALSE],
              geometry = sf::st_geometry(m))
  })
  x <- sf::st_zm(do.call(rbind, morceaux))
  if ("cleabs" %in% names(x)) x <- x[!duplicated(x$cleabs), ]
  if (is.na(sf::st_crs(x))) sf::st_crs(x) <- crs_travail()
  sf::st_transform(x, crs_travail())
}

# Essaie plusieurs couches / filtres CQL dans l'ordre et renvoie le premier
# résultat non vide (les noms de couches et d'attributs varient selon les
# versions IGN). Un seul essai par variante (une requête refusée par le
# serveur ne sert à rien de la répéter) ; la variante qui marche est retenue
# pour la suite de la session.
.memo <- new.env(parent = emptyenv())

wfs_premier <- function(essais, cle = NULL, verbeux = FALSE) {
  if (!is.null(cle) && !is.null(.memo[[cle]])) {
    k <- .memo[[cle]]
    essais <- c(essais[k], essais[-k])
  }
  for (k in seq_along(essais)) {
    e <- essais[[k]]
    x <- tryCatch(wfs_ign(e$couche, bbox_l93 = e$bbox, cql = e$cql,
                          verbeux = verbeux, essais = 1, proprietes = e$proprietes),
                  error = function(err) NULL)
    if (!is.null(x) && nrow(x) > 0) {
      if (!is.null(cle)) .memo[[cle]] <- e$id %||% k
      return(x)
    }
  }
  NULL
}

# MNT RGE ALTI (IGN) via le WMS-R : altitudes brutes en float 32 bits,
# demandées dans le CRS de travail par dalles de max_px (limite du serveur :
# 5010 px). Les trous du RGE ALTI (pays voisins, zones non couvertes comme
# une partie de l'intérieur de la Guyane) sont comblés avec le MNT SRTM
# (90 m, mondial) de la même Géoplateforme ; la mer reste sans donnée.
mnt_ign <- function(bb, res = 25, max_px = 4000, completer = TRUE) {
  r <- mnt_wmsr(bb, res, max_px, "ELEVATION.ELEVATIONGRIDCOVERAGE.HIGHRES")
  if (completer && anyNA(terra::values(r, mat = FALSE))) {
    srtm <- tryCatch({
      message("  MNT incomplet : trous combl\u00e9s avec le SRTM (90 m)")
      mnt_wmsr(bb, res, max_px, "ELEVATION.ELEVATIONGRIDCOVERAGE.SRTM3",
               terre_seule = TRUE)
    }, error = function(e) {
      message("  (SRTM indisponible : trous laiss\u00e9s vides)")
      NULL
    })
    if (!is.null(srtm)) r <- terra::cover(r, terra::resample(srtm, r))
  }
  nettoyer_mnt(r) %|n|% r
}

`%|n|%` <- function(a, b) if (is.null(a)) b else a

# Valeurs aberrantes du MNT mises à NA :
# - codes « sans donnée » (-99999, -990…) : rien en France sous -100 m ;
# - pics impossibles : rien au-dessus du Mont Blanc (4 809 m) ;
# - mer à 0 m pile en grandes plaques (dalles du service au large d'une
#   île) : une vraie terre n'a jamais des dizaines de cases à 0,00 m.
# Renvoie NULL si rien n'est à corriger.
nettoyer_mnt <- function(r) {
  mm <- terra::minmax(r, compute = TRUE)
  zero <- terra::ifel(r == 0, 1, NA)
  plaques <- NULL
  if (!is.na(terra::global(zero, "max", na.rm = TRUE)[1, 1])) {
    pa <- terra::patches(zero, directions = 8)
    tf <- terra::freq(pa)
    grandes <- tf$value[tf$count >= 20]
    if (length(grandes)) plaques <- terra::classify(pa, cbind(grandes, 1), others = NA)
  }
  if (!isTRUE(mm[1] < -100) && !isTRUE(mm[2] > 4850) && is.null(plaques)) return(NULL)
  r <- terra::ifel(r < -100 | r > 4850, NA, r)
  if (!is.null(plaques)) r <- terra::mask(r, plaques, inverse = TRUE)
  r
}

mnt_wmsr <- function(bb, res, max_px, couche, terre_seule = FALSE) {
  pas <- res * max_px
  xs <- seq(bb[["xmin"]], bb[["xmax"]], by = pas)
  ys <- seq(bb[["ymin"]], bb[["ymax"]], by = pas)
  xs <- xs[xs < bb[["xmax"]]]; ys <- ys[ys < bb[["ymax"]]]
  dalles <- list()
  n_tot <- length(xs) * length(ys)
  for (x0 in xs) for (y0 in ys) {
    x1 <- min(x0 + pas, bb[["xmax"]]); y1 <- min(y0 + pas, bb[["ymax"]])
    w <- max(1, round((x1 - x0) / res)); h <- max(1, round((y1 - y0) / res))
    url <- paste0(
      url_wmsr, "?SERVICE=WMS&VERSION=1.3.0&REQUEST=GetMap",
      "&LAYERS=", couche, "&STYLES=normal",
      "&FORMAT=image/x-bil;bits=32&CRS=EPSG:", crs_travail(),
      "&BBOX=", paste(sprintf("%.1f", c(x0, y0, x1, y1)), collapse = ","),
      "&WIDTH=", w, "&HEIGHT=", h)
    f <- tempfile(fileext = ".bil")
    if (length(dalles) == 0) {
      message("  MNT IGN : ", n_tot, if (n_tot > 1) " dalles" else " dalle",
              " (", res, " m)")
      pb <- barre("  relief, dalles", n_tot)
    }
    telecharger(url, f, delais = delais_ign(4, 20))
    if (file.size(f) != 4 * w * h)
      stop("R\u00e9ponse inattendue du WMS IGN (pas un MNT de ", w, " x ", h,
           " px) :\n", paste(readLines(f, warn = FALSE, n = 5), collapse = "\n"),
           call. = FALSE)
    v <- readBin(f, "numeric", size = 4, n = w * h, endian = "little")
    if (stats::median(abs(v), na.rm = TRUE) > 1e5)
      v <- readBin(f, "numeric", size = 4, n = w * h, endian = "big")
    unlink(f)
    v[v < -100] <- NA                       # « sans donnée » (mer, -99999, -990…)
    if (terre_seule) v[v <= 0] <- NA        # SRTM : la mer vaut 0
    r <- terra::rast(nrows = h, ncols = w, xmin = x0, xmax = x1, ymin = y0,
                     ymax = y1, crs = crs_pour_terra())
    terra::values(r) <- v                   # lignes du nord vers le sud
    dalles[[length(dalles) + 1]] <- r
    avancer(pb)
  }
  if (length(dalles) == 1) dalles[[1]] else do.call(terra::merge, unname(dalles))
}

# Résolution automatique du MNT : ~2000 px sur le plus grand côté,
# arrondie à une valeur « ronde », 5 m au minimum
res_auto <- function(bb, px = 2000) {
  cote <- max(bb[["xmax"]] - bb[["xmin"]], bb[["ymax"]] - bb[["ymin"]])
  r <- cote / px
  ronds <- c(5, 10, 15, 25, 50, 75, 100, 150, 200, 250, 500, 1000)
  ronds[which(ronds >= r)[1]] %||% 1000
}

`%||%` <- function(a, b) if (is.null(a) || length(a) == 0 || is.na(a[1])) b else a


# Système de coordonnées pour terra. « EPSG:2154 » demande la base proj.db ;
# si terra ne la trouve pas (PROJ_LIB détourné par PostGIS ou QGIS sous
# Windows), on passe la définition complète (WKT) fournie par sf.
crs_pour_terra <- function(code = crs_travail()) {
  cle <- paste0("crs_terra_", code)
  if (!is.null(.memo[[cle]])) return(.memo[[cle]])
  essai <- function(x) tryCatch({
    r <- terra::rast(nrows = 1, ncols = 1, crs = x)
    if (nzchar(terra::crs(r))) x else NULL
  }, error = function(e) NULL)
  res <- essai(paste0("EPSG:", code)) %||%
    essai(tryCatch(sf::st_crs(code)$wkt, error = function(e) NULL) %||% "")
  if (is.null(res)) stop(message_proj(), call. = FALSE)
  .memo[[cle]] <- res
  res
}

message_proj <- function() {
  v <- c(PROJ_LIB = Sys.getenv("PROJ_LIB"), PROJ_DATA = Sys.getenv("PROJ_DATA"))
  v <- v[nzchar(v)]
  paste0(
    "Erreur de projection (\u00ab empty srs \u00bb) : terra ne trouve pas une base ",
    "proj.db compatible, et ne sait donc pas ce qu'est le Lambert-93.\n",
    if (length(v)) paste0("Cause probable : ", paste(names(v), "=", v, collapse = ", "),
                          " pointe vers la base d'un autre logiciel (PostGIS, QGIS, OSGeo4W).\n")
    else "Cause probable : installation de terra ou de sf incompl\u00e8te.\n",
    "\u00c0 faire : ex\u00e9cutez\n",
    "  Sys.unsetenv(c(\"PROJ_LIB\", \"PROJ_DATA\"))\n",
    "puis Session > Restart R, et relancez. Pour que ce soit d\u00e9finitif, ajoutez ",
    "cette ligne en t\u00eate de vos scripts, ou supprimez la variable PROJ_LIB dans ",
    "les variables d'environnement de Windows.",
    if (!length(v)) "\nSinon, r\u00e9installez : install.packages(c(\"terra\", \"sf\")).")
}

# Vecteur terra -> sf avec le CRS de travail tel que sf l'écrit. Le CRS que
# terra transmet (WKT) peut ne pas être reconnu égal à « EPSG:2154 » quand la
# base PROJ de la machine diffère (Windows, PROJ_LIB) : sf refuse alors les
# intersections (« st_crs(x) == st_crs(y) n'est pas TRUE »).
sf_depuis_terra <- function(v, crs = sf::st_crs(crs_travail())) {
  x <- sf::st_as_sf(v)
  suppressWarnings(sf::st_set_crs(sf::st_set_crs(x, NA), crs))
}
