# Sélecteurs de territoire : dep(), commune(), region(), pnr(), bbox().
# Chacun renvoie un objet sf (Lambert-93) d'une seule entité, avec une
# colonne `nom`, prêt à être passé à get_carto().

# Normalise un nom pour la comparaison : minuscules, sans accents ni
# tirets/apostrophes/espaces (« Côte-d'Or » == « cote dor »)
normaliser <- function(x) {
  x <- tolower(enc2utf8(as.character(x)))
  x <- gsub("\u0153", "oe", gsub("\u00e6", "ae", x))   # ligatures (C\u0153ur)
  x <- chartr("\u00e0\u00e2\u00e4\u00e1\u00e3\u00e5\u00e7\u00e9\u00e8\u00ea\u00eb\u00ed\u00ec\u00ee\u00ef\u00f1\u00f3\u00f2\u00f4\u00f6\u00f5\u00fa\u00f9\u00fb\u00fc\u00fd\u00ff\u0153\u00e6",
              "aaaaaaceeeeiiiinooooouuuuyyoa", x)
  x <- gsub("^(saint|sainte)\\b", "st", x)
  x <- gsub("\\b(saint|sainte)\\b", "st", x)
  gsub("[^a-z0-9]", "", x)
}

# Retrouve des codes dans une table (code, nom) à partir de codes ou de noms
trouver_codes <- function(x, table, quoi) {
  x <- as.character(x)
  vapply(x, function(v) {
    v0 <- toupper(trimws(v))
    if (grepl("^[0-9]$", v0)) v0 <- paste0("0", v0)
    if (v0 %in% table$code) return(v0)
    i <- which(normaliser(table$nom) == normaliser(v))
    if (length(i) == 1) return(table$code[i])
    i <- grep(normaliser(v), normaliser(table$nom), fixed = TRUE)
    if (length(i) == 1) return(table$code[i])
    stop(quoi, " introuvable : \u00ab ", v, " \u00bb",
         if (length(i) > 1) paste0(" (plusieurs possibilit\u00e9s : ",
                                    paste(table$nom[i], collapse = ", "), ")"),
         call. = FALSE)
  }, character(1), USE.NAMES = FALSE)
}

# Fusionne plusieurs entités en une seule zone
fusionner <- function(x, nom, type) {
  g <- sf::st_union(sf::st_make_valid(sf::st_geometry(x)))
  structure(sf::st_sf(nom = nom, type = type, geometry = g),
            fondcarto_zone = TRUE)
}

cql_egal <- function(champ, valeurs) {
  v <- gsub("'", "''", valeurs)
  if (length(v) == 1) sprintf("%s='%s'", champ, v)
  else sprintf("%s IN (%s)", champ, paste0("'", v, "'", collapse = ","))
}

# Filtre CQL tolérant sur le nom d'une commune : « caen », « CAEN », « Caen »,
# « saint-lo » trouvent la commune (nom tel quel, en capitales initiales, et
# nom en majuscules avec ou sans accents). Le tri exact se fait ensuite.
cql_nom_commune <- function(n) {
  n <- trimws(enc2utf8(n))
  sans_acc <- chartr("\u00e0\u00e2\u00e4\u00e9\u00e8\u00ea\u00eb\u00ee\u00ef\u00f4\u00f6\u00f9\u00fb\u00fc\u00ff\u00e7\u00c0\u00c2\u00c9\u00c8\u00ca\u00cb\u00ce\u00cf\u00d4\u00d9\u00db\u00dc\u00c7",
                     "aaaeeeeiioouuuycAAEEEEIIOUUUC", n)
  titre <- gsub("(^|[- '])([[:alpha:]])", "\\1\\U\\2", tolower(n), perl = TRUE)
  titre <- gsub("(^|-)(Sur|Sous|Les|La|Le|Lès|Du|De|Des|En|Et|Aux|Au)(?=-)", "\\1\\L\\2",
                titre, perl = TRUE)
  noms <- unique(c(n, titre))
  maj <- unique(c(toupper(n), toupper(sans_acc)))
  paste0("(", cql_egal("nom_officiel", noms), " OR ",
         cql_egal("nom_officiel_en_majuscules", maj), ")")
}

couches_admin <- function(niveau) {
  c(paste0("LIMITES_ADMINISTRATIVES_EXPRESS.LATEST:", niveau),
    paste0("ADMINEXPRESS-COG-CARTO.LATEST:", niveau),
    paste0("ADMINEXPRESS-COG.LATEST:", niveau),
    paste0("BDTOPO_V3:", niveau))
}

# Télécharge des entités administratives par code INSEE (avec cache).
# Les noms d'attributs diffèrent selon les produits et versions IGN : on
# essaie les plus courants.
admin_par_code <- function(niveau, codes, champs) {
  f <- fichier_cache(paste("admin", niveau, paste(sort(codes), collapse = "-"),
                           sep = "_"))
  if (nchar(basename(f)) > 120)
    f <- fichier_cache(paste("admin", niveau,
                             substr(paste(sort(codes), collapse = ""), 1, 60),
                             length(codes), sep = "_"))
  en_cache(f, garder_vide = FALSE, calcul = function() {
    essais <- list()
    for (couche in couches_admin(niveau)) for (ch in champs)
      essais[[length(essais) + 1]] <- list(couche = couche,
                                           cql = cql_egal(ch, codes))
    x <- wfs_premier(essais, cle = paste("admin", niveau))
    if (is.null(x))
      stop("Impossible de r\u00e9cup\u00e9rer ", niveau, " ",
           paste(codes, collapse = ", "), " sur le WFS IGN (connexion, ou ",
           "noms de couches IGN modifi\u00e9s).", call. = FALSE)
    x
  })
}

#' Choisir un territoire d'étude
#'
#' Ces fonctions renvoient le contour d'un territoire (un objet `sf` en
#' Lambert-93), à passer ensuite à [get_carto()]. Les contours viennent
#' d'ADMIN EXPRESS (IGN) et du contour officiel des PNR, téléchargés une fois
#' puis gardés en cache. Plusieurs valeurs sont fusionnées en une seule zone :
#' `dep(c("Isère", "Savoie"))`.
#'
#' @param x Pour `dep()` et `region()` : nom(s) ou code(s) INSEE, avec ou sans
#'   accents (`"Loire-Atlantique"`, `"loire atlantique"`, `44`).
#'   Pour `commune()` : nom(s) ou code(s) INSEE à 5 chiffres (`"38185"`).
#'   Pour `pnr()` : tout ou partie du nom du parc (`"Chartreuse"`).
#' @param dep Pour `commune()` : département (nom ou code), utile quand
#'   plusieurs communes portent le même nom.
#' @return Un objet `sf` d'une ligne (colonnes `nom` et `type`).
#' @examples
#' \dontrun{
#' dep("Loire-Atlantique")
#' dep(c(38, 73))
#' commune("Grenoble", dep = "Isère")
#' region("Bretagne")
#' pnr("Chartreuse")
#' bbox(c(5.6, 45.2, 6.0, 45.5))
#' bbox(centre = c(5.72, 45.19), rayon_km = 15)
#' }
#' @name zones
NULL

#' @rdname zones
#' @export
dep <- function(x) {
  codes <- trouver_codes(x, departements, "D\u00e9partement")
  g <- admin_par_code("departement", codes,
                      c("code_insee", "insee_dep", "code_insee_du_departement"))
  noms <- departements$nom[match(codes, departements$code)]
  fusionner(g, paste(noms, collapse = " + "), "departement")
}

#' @rdname zones
#' @export
region <- function(x) {
  codes <- trouver_codes(x, regions, "R\u00e9gion")
  g <- admin_par_code("region", codes,
                      c("code_insee", "insee_reg", "code_insee_de_la_region"))
  noms <- regions$nom[match(codes, regions$code)]
  fusionner(g, paste(noms, collapse = " + "), "region")
}

#' @rdname zones
#' @export
france <- function() {
  z <- region(regions$code[!regions$code %in% c("01", "02", "03", "04", "06")])
  z$nom <- "France m\u00e9tropolitaine"
  z
}

#' @rdname zones
#' @param voisinage,agglo Élargir à l'intercommunalité (`agglo = TRUE`) et/ou
#'   aux communes voisines (`voisinage = 1`, `2`…) : voir [get_carto()].
#' @export
commune <- function(x, dep = NULL, voisinage = 0, agglo = FALSE) {
  x <- as.character(x)
  # Le département sert de filtre : donné par l'utilisateur, ou déduit du
  # code INSEE. On télécharge alors les communes de son emprise (requête
  # simple, toujours acceptée par le serveur) et on cherche localement par
  # nom ou par code : pas de dépendance aux noms d'attributs IGN.
  morceaux <- list(); noms <- character(0)
  for (v in x) {
    code <- toupper(trimws(v))
    par_code <- grepl("^(97[1-6][0-9]{2}|[0-9][0-9AB][0-9]{3})$", code)
    d <- if (par_code) (if (startsWith(code, "97")) substr(code, 1, 3) else substr(code, 1, 2))
         else dep
    if (is.null(d)) {
      g <- commune_par_nom_cql(v)
    } else {
      zd <- fondcarto::dep(d)
      com <- communes_emprise(sf::st_bbox(zd))
      ok <- if (par_code) com$code == code else normaliser(com$nom) == normaliser(v)
      ok[is.na(ok)] <- FALSE
      # dans le département (et pas seulement dans son emprise)
      if (any(ok)) {
        cand <- com[ok, ]
        pt <- suppressWarnings(sf::st_point_on_surface(cand))
        dedans <- lengths(sf::st_intersects(pt, zd)) > 0
        g <- if (any(dedans)) cand[dedans, ] else cand
      } else {
        proches <- com$nom[agrepl(v, com$nom, max.distance = 0.2, ignore.case = TRUE)]
        stop("Commune introuvable dans ", zd$nom, " : \u00ab ", v, " \u00bb",
             if (length(proches)) paste0(" (vouliez-vous dire : ",
                                         paste(utils::head(unique(proches), 5),
                                               collapse = ", "), " ?)"),
             call. = FALSE)
      }
    }
    if (nrow(g) > 1)
      stop("Plusieurs communes \u00ab ", v, " \u00bb",
           if ("dep" %in% names(g) && any(!is.na(g$dep)))
             paste0(" (d\u00e9partements ", paste(g$dep, collapse = ", "), ")"),
           " : pr\u00e9cisez dep = ...", call. = FALSE)
    morceaux[[length(morceaux) + 1]] <- sf::st_sf(geometry = sf::st_geometry(g))
    noms <- c(noms, if ("nom" %in% names(g) && !is.na(g$nom[1])) g$nom[1] else v)
  }
  z <- fusionner(do.call(rbind, morceaux), paste(noms, collapse = " + "), "commune")
  z <- etendre_zone(z, 0, agglo)
  # voisinage : la commune reste la zone (contour, titre) ; ses voisines sont
  # gardées à part, pour l'emprise et le voile de get_carto()/plot_carto()
  verifier_voisinage(voisinage)
  if (voisinage > 0) attr(z, "fondcarto_voisinage") <- zone_voisinage(z, voisinage)
  z
}

# Recherche d'une commune par son nom sans département : filtre CQL sur les
# champs de nom les plus courants (exact, puis en majuscules pour nom_m)
commune_par_nom_cql <- function(n) {
  f <- fichier_cache(paste("admin_commune_nom2", normaliser(n), sep = "_"))
  g <- en_cache(f, garder_vide = FALSE, calcul = function() {
    essais <- list(list(couche = couches_admin("commune")[1], cql = cql_nom_commune(n)))
    for (couche in couches_admin("commune"))
      for (ch in c("nom_officiel", "nom", "nom_m"))
        essais[[length(essais) + 1]] <- list(
          couche = couche, cql = cql_egal(ch, if (ch == "nom_m") toupper(n) else n))
    x <- wfs_premier(essais, cle = "commune nom")
    if (is.null(x)) return(NULL)
    nm <- col_texte(x, c("nom_officiel", "nom", "nom_m"))
    x <- x[!is.na(nm) & normaliser(nm) == normaliser(n), ]
    if (nrow(x) == 0) return(NULL)
    sf::st_sf(nom = col_texte(x, c("nom_officiel", "nom", "nom_m")),
              dep = col_texte(x, c("code_insee_du_departement", "insee_dep")),
              geometry = sf::st_geometry(x))
  })
  if (is.null(g)) stop("Commune introuvable : \u00ab ", n, " \u00bb. Pr\u00e9cisez le ",
                       "d\u00e9partement (dep = ...) ou donnez le code INSEE.", call. = FALSE)
  g
}

# Couches d'espaces protégés (PatriNat, sur la Géoplateforme), avec cache
espaces <- function(type) {
  couche <- switch(type, pnr = "patrinat_pnr:pnr", pn = "patrinat_pn:parc_national")
  en_cache(fichier_cache(paste0(type, "_france_v2")), function() {
    x <- wfs_ign(couche, verbeux = TRUE)
    if (is.null(x)) stop("Couche ", couche, " indisponible sur le WFS IGN.", call. = FALSE)
    x
  })
}

# Nom d'un espace protégé : colonne nom_site (repli : première colonne texte
# qui contient « parc »)
noms_espaces <- function(x) {
  a <- sf::st_drop_geometry(x)
  if ("nom_site" %in% names(a))      # sans le suffixe « [Aire D'Adhésion] »
    return(trimws(sub("\\s*\\[.*\\]\\s*$", "", enc2utf8(as.character(a$nom_site)))))
  cols <- names(a)[vapply(a, is.character, logical(1))]
  cl <- cols[which.max(vapply(cols, function(c) sum(grepl("[Pp]arc", a[[c]])), numeric(1)))]
  as.character(a[[cl]])
}

choisir_espace <- function(tous, x, quoi, liste) {
  noms <- noms_espaces(tous)
  trouve <- rep(FALSE, nrow(tous))
  for (v in x) trouve <- trouve | grepl(normaliser(v), normaliser(noms), fixed = TRUE)
  if (!any(trouve))
    stop(quoi, " introuvable : \u00ab ", paste(x, collapse = ", "), " \u00bb. ",
         "Voir la liste avec ", liste, "().", call. = FALSE)
  fusionner(tous[trouve, ], paste(unique(noms[trouve]), collapse = " + "), quoi)
}

#' @rdname zones
#' @export
pnr <- function(x) {
  choisir_espace(espaces("pnr"), x, "PNR", "liste_pnr")
}

#' @rdname zones
#' @param partie Pour `parc_national()` : `"coeur"` (le cœur du parc, par
#'   défaut) ou `"tout"` (cœur et aire d'adhésion).
#' @export
parc_national <- function(x, partie = c("coeur", "tout")) {
  partie <- match.arg(partie)
  tous <- espaces("pn")
  if (partie == "coeur" && "zone" %in% names(tous)) {
    # zone = « Cœur » ou « Adhesion » : on écarte les aires d'adhésion
    adh <- grepl("adh", normaliser(tous$zone)) |
      grepl("adh", normaliser(sf::st_drop_geometry(tous)$nom_site %||% ""))
    if (any(!adh)) tous <- tous[!adh, ]
  }
  choisir_espace(tous, x, "parc national", "liste_parcs_nationaux")
}

#' Listes des parcs naturels régionaux et des parcs nationaux
#'
#' Noms utilisables dans [pnr()] et [parc_national()] (un morceau du nom
#' suffit : `pnr("Vercors")`).
#' @return Un vecteur de noms.
#' @export
liste_pnr <- function() sort(unique(noms_espaces(espaces("pnr"))))

#' @rdname liste_pnr
#' @export
liste_parcs_nationaux <- function() sort(unique(noms_espaces(espaces("pn"))))

#' @rdname zones
#' @param centre,rayon_km Pour `bbox()` : alternative à `x`, un point
#'   `c(lon, lat)` et un rayon en km.
#' @param crs Pour `bbox()` : système de coordonnées de `x` (4326 = lon/lat
#'   WGS84 par défaut, 2154 = Lambert-93).
#' @export
bbox <- function(x = NULL, centre = NULL, rayon_km = 10, crs = 4326) {
  if (!is.null(centre)) {
    p <- sf::st_sfc(sf::st_point(centre), crs = 4326)
    p <- sf::st_transform(p, crs_local(p))        # UTM local outre-mer
    g <- sf::st_as_sfc(sf::st_bbox(sf::st_buffer(p, rayon_km * 1000)))
    nom <- sprintf("%g km autour de (%g, %g)", rayon_km, centre[1], centre[2])
  } else {
    if (inherits(x, c("sf", "sfc", "bbox"))) {
      g <- sf::st_as_sfc(sf::st_bbox(x))
    } else {
      stopifnot(length(x) == 4)
      b <- sf::st_bbox(c(xmin = x[1], ymin = x[2], xmax = x[3], ymax = x[4]),
                       crs = sf::st_crs(crs))
      g <- sf::st_as_sfc(b)
    }
    # points répartis sur le bord : l'emprise reste juste après reprojection
    b <- sf::st_bbox(g)
    s <- seq(0, 1, length.out = 50)
    xs <- b[["xmin"]] + s * (b[["xmax"]] - b[["xmin"]])
    ys <- b[["ymin"]] + s * (b[["ymax"]] - b[["ymin"]])
    pts <- sf::st_multipoint(rbind(cbind(xs, b[["ymin"]]), cbind(xs, b[["ymax"]]),
                                   cbind(b[["xmin"]], ys), cbind(b[["xmax"]], ys)))
    cible <- crs_local(g)
    g <- sf::st_as_sfc(sf::st_bbox(sf::st_transform(
      sf::st_sfc(pts, crs = sf::st_crs(g)), cible)))
    nom <- "emprise"
  }
  structure(sf::st_sf(nom = nom, type = "bbox", geometry = sf::st_transform(g, crs_local(g))),
            fondcarto_zone = TRUE)
}

# Convertit ce que l'utilisateur donne (zone fondcarto, sf, sfc, nom de dép.)
# en zone d'une seule entité en Lambert-93
en_zone <- function(zone) {
  if (isTRUE(attr(zone, "fondcarto_zone"))) return(zone)
  if (is.character(zone) || is.numeric(zone)) return(territoire(zone))
  if (inherits(zone, c("sf", "sfc"))) {
    g <- sf::st_geometry(zone)
    if (is.na(sf::st_crs(g))) stop("La zone n'a pas de syst\u00e8me de coordonn\u00e9es ",
                                   "(st_crs) : impossible de la situer.", call. = FALSE)
    g <- sf::st_transform(g, crs_local(g))   # Lambert-93, ou UTM outre-mer
    # des points ou des lignes : on prend leur emprise
    if (!all(sf::st_dimension(g) == 2, na.rm = TRUE))
      g <- sf::st_as_sfc(sf::st_bbox(g))
    return(fusionner(sf::st_sf(geometry = g), "zone", "sf"))
  }
  stop("zone doit \u00eatre dep(), commune(), region(), pnr(), bbox() ou un objet sf.",
       call. = FALSE)
}

#' Trouver un territoire à partir de son seul nom
#'
#' Reconnaît tout seul le type de territoire : département (nom ou code),
#' région, commune (nom ou code INSEE), parc naturel régional ou parc
#' national. C'est ce que fait [get_carto()] quand on lui donne un simple
#' texte : `get_carto("Calvados")`, `get_carto("Bayeux")`.
#'
#' Ordre de recherche : code (département ou INSEE), nom exact de
#' département, de région, préfixe explicite (`"PNR ..."`, `"parc national
#' ..."`), commune portant exactement ce nom, puis PNR et parcs nationaux dont
#' le nom contient le texte. Pour une commune homonyme d'un département ou
#' présente dans plusieurs départements, précisez le département entre
#' parenthèses (`"Valence (26)"`) ou utilisez [commune()].
#'
#' @param x Un ou plusieurs noms (ou codes), fusionnés en une seule zone.
#' @return Une zone, comme [dep()] ou [commune()].
#' @examples
#' \dontrun{
#' territoire("Calvados")        # département
#' territoire("Normandie")       # région
#' territoire("Bayeux")          # commune
#' territoire("Valence (26)")    # commune, département précisé
#' territoire("Chartreuse")      # PNR
#' territoire(c("Calvados", "Manche"))
#' }
#' @export
territoire <- function(x) {
  x <- as.character(x)
  zones <- lapply(x, territoire_un)
  if (length(zones) == 1) return(zones[[1]])
  types <- unique(vapply(zones, function(z) z$type[1], ""))
  fusionner(do.call(rbind, lapply(zones, function(z) sf::st_sf(geometry = sf::st_geometry(z)))),
            paste(vapply(zones, function(z) z$nom[1], ""), collapse = " + "),
            if (length(types) == 1) types else "zone")
}

territoire_un <- function(v) {
  dit <- function(type, z) {
    message("\u00ab ", v, " \u00bb : ", type, " (", z$nom[1], ")")
    z
  }
  v0 <- toupper(trimws(v))
  if (grepl("^[0-9]$", v0)) v0 <- paste0("0", v0)
  # codes
  if (v0 %in% departements$code) return(dit("d\u00e9partement", dep(v0)))
  if (grepl("^(97[1-6][0-9]{2}|[0-9][0-9AB][0-9]{3})$", v0))
    return(dit("commune", commune(v0)))
  # « Nom (dd) » : commune dans un département
  m <- regmatches(v, regexec("^\\s*(.+?)\\s*\\(\\s*([0-9]{1,3}|2[AB])\\s*\\)\\s*$", v))[[1]]
  if (length(m) == 3) return(dit("commune", commune(m[2], dep = m[3])))
  n <- normaliser(v)
  if (n %in% normaliser(c("France", "France m\u00e9tropolitaine", "M\u00e9tropole")))
    return(dit("France m\u00e9tropolitaine", france()))
  if (n %in% normaliser(departements$nom)) return(dit("d\u00e9partement", dep(v)))
  if (n %in% normaliser(regions$nom)) return(dit("r\u00e9gion", region(v)))
  # sans l'article : « Réunion » = « La Réunion », « Vosges » = « Les Vosges »…
  # (avant les parcs : le parc national s'appelle lui aussi « Réunion »)
  sans_art <- function(x) normaliser(sub("^\\s*(les|la|le)\\s+|^\\s*l['\u2019]\\s*", "", x,
                                         ignore.case = TRUE))
  i <- match(sans_art(v), sans_art(departements$nom))
  if (!is.na(i)) return(dit("d\u00e9partement", dep(departements$code[i])))
  i <- match(sans_art(v), sans_art(regions$nom))
  if (!is.na(i)) return(dit("r\u00e9gion", region(regions$nom[i])))
  # préfixes explicites
  if (grepl("^(pnr|parcnaturelregional)", n))
    return(dit("PNR", pnr(sub("^\\s*(PNR|parc naturel r\u00e9gional)\\s*(du|des|de la|de l'|de|d')?\\s*",
                              "", v, ignore.case = TRUE))))
  if (grepl("^parcnational", n))
    return(dit("parc national", parc_national(sub("^\\s*parc national\\s*(du|des|de la|de l'|de|d')?\\s*",
                                                  "", v, ignore.case = TRUE))))
  # PNR et parcs nationaux (listes en cache, sans requête une fois téléchargées)
  z <- tryCatch(pnr(v), error = function(e) NULL)
  if (!is.null(z)) return(dit("PNR", z))
  z <- tryCatch(parc_national(v), error = function(e) NULL)
  if (!is.null(z)) return(dit("parc national", z))
  # commune portant exactement ce nom : une seule requête légère
  message("(recherche d'une commune \u00ab ", v, " \u00bb...)")
  erreur_ign <- NULL
  com <- tryCatch(commune_par_nom_simple(v), error = function(e) {
    erreur_ign <<- conditionMessage(e); NULL })
  if (!is.null(com) && nrow(com) == 1) return(dit("commune", commune(v, dep = if (!is.na(com$dep[1])) com$dep[1])))
  if (!is.null(com) && nrow(com) > 1)
    stop("Plusieurs communes \u00ab ", v, " \u00bb",
         if (any(!is.na(com$dep))) paste0(" (d\u00e9partements ",
                                          paste(sort(unique(com$dep)), collapse = ", "), ")"),
         ". Pr\u00e9cisez le d\u00e9partement : \u00ab ", v, " (",
         com$dep[!is.na(com$dep)][1] %||% "dd", ") \u00bb.", call. = FALSE)
  # recherche complète de commune(), plus tolérante (second avis)
  if (is.null(com)) {
    z <- tryCatch(suppressMessages(commune(v)), error = function(e) NULL)
    if (!is.null(z) && nrow(z) >= 1) return(dit("commune", z))
  }
  # morceau d'un nom de département ou de région
  z <- tryCatch(dep(v), error = function(e) NULL)
  if (!is.null(z)) return(dit("d\u00e9partement", z))
  z <- tryCatch(region(v), error = function(e) NULL)
  if (!is.null(z)) return(dit("r\u00e9gion", z))
  if (!is.null(erreur_ign))
    stop("Le serveur IGN n'a pas r\u00e9pondu \u00e0 la recherche de la commune \u00ab ", v,
         " \u00bb (", substr(erreur_ign, 1, 200), "). R\u00e9essayez dans un moment.",
         call. = FALSE)
  stop("Territoire introuvable : \u00ab ", v, " \u00bb (ni d\u00e9partement, ni r\u00e9gion, ",
       "ni commune, ni parc). Essayez commune(), pnr() ou bbox().", call. = FALSE)
}

# Recherche rapide d'une commune par son nom exact (ADMIN EXPRESS, attributs
# seuls, une requête), résultat négatif gardé en cache
commune_par_nom_simple <- function(n) {
  # v2 : les versions précédentes gardaient aussi en cache les échecs dus à
  # une panne passagère du serveur (« introuvable » ensuite pour toujours)
  # v3 : recherche insensible à la casse (« caen » était « introuvable »)
  # v4 : plus de résultat négatif en cache (une réponse vide passagère du
  # serveur rendait une commune « introuvable » pour toujours)
  f <- fichier_cache(paste("commune_nom_simple_v4", normaliser(n), sep = "_"))
  en_cache(f, garder_vide = FALSE, calcul = function() {
    # une erreur du serveur remonte (rien n'est mis en cache) ; seul un vrai
    # « aucune commune de ce nom » est retenu
    x <- wfs_ign(couches_admin("commune")[1], cql = cql_nom_commune(n),
                 essais = 3, verbeux = FALSE,
                 proprietes = c("nom_officiel", "code_insee_du_departement"))
    if (is.null(x) || nrow(x) == 0) return(NULL)
    nm <- col_texte(x, "nom_officiel")
    x <- x[!is.na(nm) & normaliser(nm) == normaliser(n), ]
    if (nrow(x) == 0) return(NULL)
    d <- col_texte(x, c("code_insee_du_departement", "insee_dep"))
    sf::st_sf(nom = col_texte(x, "nom_officiel"), dep = d,
              geometry = sf::st_sfc(lapply(seq_len(nrow(x)), function(i) sf::st_point(c(0, 0))),
                                    crs = crs_travail()))
  })
}

# --- Agglomération et voisinage --------------------------------------------------

# Élargit une zone : à son intercommunalité (agglo = TRUE), puis aux communes
# voisines jusqu'à l'ordre de contiguïté voulu (voisinage = 1, 2…).
etendre_zone <- function(zone, voisinage = 0, agglo = FALSE) {
  verifier_voisinage(voisinage)
  if (isTRUE(agglo)) zone <- zone_epci(zone)
  if (voisinage > 0) zone <- zone_voisinage(zone, voisinage)
  zone
}

verifier_voisinage <- function(voisinage) {
  if (!is.numeric(voisinage) || length(voisinage) != 1 || is.na(voisinage) ||
      voisinage < 0 || voisinage != round(voisinage))
    stop("voisinage doit être 0, 1, 2… (ordre de contiguïté : 1 = communes ",
         "voisines, 2 = voisines des voisines).", call. = FALSE)
  invisible(TRUE)
}

# Intercommunalité (EPCI : métropole, communauté urbaine, d'agglomération ou
# de communes) qui contient le centre de la zone (ADMIN EXPRESS, couche epci)
zone_epci <- function(zone) {
  pt <- suppressWarnings(sf::st_point_on_surface(sf::st_geometry(zone)))
  bb <- sf::st_bbox(sf::st_buffer(pt, 300))
  x <- wfs_premier(lapply(couches_admin("epci"), function(cn) list(couche = cn, bbox = bb)),
                   cle = "epci")
  if (!is.null(x)) {
    x <- sf::st_transform(x, sf::st_crs(pt))
    x <- x[lengths(sf::st_intersects(x, pt)) > 0, ]
  }
  if (is.null(x) || nrow(x) == 0) {
    message("(intercommunalité introuvable pour ", zone$nom[1],
            " : zone gardée telle quelle)")
    return(zone)
  }
  x <- x[1, ]
  nom <- col_texte(x, c("nom_officiel", "nom"))
  membres <- if ("codes_insee_des_communes_membres" %in% names(x))
    length(regmatches(x$codes_insee_des_communes_membres,
                      gregexpr("[0-9][0-9AB][0-9]{3}", x$codes_insee_des_communes_membres))[[1]])
  nature <- if ("nature" %in% names(x)) col_texte(x, "nature") else NA
  message("Intercommunalité de ", zone$nom[1], " : ", nom,
          if (!is.na(nature)) paste0(" (", nature, ")"),
          if (length(membres) && membres > 0) paste0(", ", membres, " communes"))
  fusionner(x, nom, "epci")
}

# Communes voisines jusqu'à l'ordre n (contiguïté « reine » : un point commun suffit)
zone_voisinage <- function(zone, n) {
  g <- sf::st_geometry(zone)
  rayon <- 6000 * n + 4000
  for (essai in 1:3) {
    bb <- sf::st_bbox(sf::st_buffer(g, rayon))
    com <- communes_emprise(bb)
    com <- sf::st_transform(com, sf::st_crs(g))
    # communes de la zone de départ (centre dedans), puis couronnes successives
    pts <- suppressWarnings(sf::st_point_on_surface(sf::st_geometry(com)))
    sel <- lengths(sf::st_intersects(pts, g)) > 0
    if (!any(sel)) sel <- lengths(sf::st_intersects(com, g)) > 0
    for (k in seq_len(n)) {
      u <- sf::st_buffer(sf::st_union(sf::st_geometry(com)[sel]), 20)
      sel <- sel | lengths(sf::st_intersects(com, u)) > 0
    }
    # la dernière couronne touche-t-elle le bord du téléchargement ? on élargit
    bord <- sf::st_cast(sf::st_as_sfc(bb), "LINESTRING")
    if (!any(lengths(sf::st_intersects(com[sel, ], sf::st_buffer(bord, 50))) > 0)) break
    rayon <- rayon * 2
  }
  message("Voisinage d'ordre ", n, " de ", zone$nom[1], " : ", sum(sel), " communes")
  z <- fusionner(com[sel, ], paste0(zone$nom[1], if (n == 1) " et communes voisines" else
    paste0(" et voisinage (ordre ", n, ")")), "voisinage")
  z
}


# Voisinage d'un département ou d'une région : départements contigus
# (ordre 1), puis leurs voisins (ordre 2)…
zone_voisinage_dep <- function(zone, n) {
  g <- sf::st_union(sf::st_geometry(zone))
  rayon <- 120000 * n
  for (essai in 1:3) {
    bb <- sf::st_bbox(sf::st_buffer(g, rayon))
    d <- departements_emprise(bb)
    if (is.null(d) || !nrow(d)) stop("D\u00e9partements voisins introuvables (serveur IGN).",
                                     call. = FALSE)
    d <- sf::st_transform(d, sf::st_crs(g))
    d <- d[!is.na(d$code) & !grepl("^97", d$code), ]
    pts <- suppressWarnings(sf::st_point_on_surface(sf::st_geometry(d)))
    sel <- lengths(sf::st_intersects(pts, g)) > 0
    for (k in seq_len(n)) {
      u <- sf::st_buffer(sf::st_union(sf::st_geometry(d)[sel]), 500)
      sel <- sel | lengths(sf::st_intersects(d, u)) > 0
    }
    bord <- sf::st_cast(sf::st_as_sfc(bb), "LINESTRING")
    if (!any(lengths(sf::st_intersects(d[sel, ], sf::st_buffer(bord, 500))) > 0)) break
    rayon <- rayon * 2
  }
  message("Voisinage d'ordre ", n, " de ", zone$nom[1], " : ", sum(sel), " d\u00e9partements (",
          paste(sort(d$nom[sel]), collapse = ", "), ")")
  fusionner(d[sel, ], paste0(zone$nom[1], " et d\u00e9partements voisins"), "voisinage")
}
