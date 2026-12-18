#' Relief ombré en image RGB
#'
#' Le relief de [plot_carto()] (teintes d'altitude et ombrage) sous forme de
#' raster à trois bandes rouge, vert, bleu (0 à 255), en Lambert-93. Utile
#' pour d'autres outils : `terra::plotRGB()`, `tmap::tm_rgb()`, `mapsf`,
#' `leaflet`... C'est le fond qu'utilise [tm_carto()].
#'
#' @param fond Résultat de [get_carto()] (avec `mnt = TRUE`), ou un MNT
#'   (`SpatRaster`).
#' @param style,transparence,exag Comme dans [plot_carto()].
#' @return Un `SpatRaster` à trois bandes (`rouge`, `vert`, `bleu`).
#' @examples
#' \dontrun{
#' fond <- get_carto("Calvados")
#' terra::plotRGB(relief_rgb(fond))
#' }
#' @export
relief_rgb <- function(fond, style = "couleur", transparence = NULL, exag = "auto") {
  mnt <- if (inherits(fond, "SpatRaster")) fond else fond$mnt
  if (is.null(mnt)) stop("Pas de MNT : get_carto(..., mnt = TRUE).", call. = FALSE)
  style <- match.arg(style, names(.styles))
  st <- .styles[[style]]
  tr <- if (is.null(transparence)) st$transparence else transparence
  img <- image_relief(mnt, st, 0, exag)
  v <- grDevices::col2rgb(t(img))                # pixels ligne par ligne
  v <- 255 - (255 - v) * (1 - tr)                # transparence = mélange avec le blanc
  r <- terra::rast(mnt, nlyrs = 3)
  terra::values(r) <- t(round(v))
  names(r) <- c("rouge", "vert", "bleu")
  r
}

#' Le fond de carte en tmap (statique ou interactif)
#'
#' Même fond que [plot_carto()], mais sous forme d'objet **tmap** (version 4) :
#' on y ajoute ses couches avec `+ tm_shape(...)`, et `tmap_mode("view")`
#' donne une carte interactive (zoom, fonds OpenStreetMap, clic sur les
#' objets).
#'
#' @param fond Résultat de [get_carto()].
#' @param style,masque,transparence,exag Comme dans [plot_carto()].
#' @param contour Contour de la zone (`TRUE`/`FALSE`), ou sa couleur.
#' @param villes,sommets Étiqueter les villes et les sommets s'ils ont été
#'   téléchargés.
#' @param legende Légende des couches (cours d'eau, villes, sommets...).
#' @param echelle,nord Barre d'échelle et flèche du nord. La flèche n'est
#'   ajoutée qu'en mode `"plot"` : appelez `tmap_mode()` avant `tm_carto()`.
#' @param titre `TRUE` pour le nom de la zone, ou un texte.
#' @param source Mention des sources IGN en bas à droite (`TRUE` par défaut,
#'   ou un texte). Voir [sources_ign()].
#' @param px_max Taille maximale de l'image du relief, en pixels sur le plus
#'   grand côté : 1200 par défaut (800 en mode `"view"`), pour que tmap reste
#'   rapide et ne fasse pas planter R. `Inf` garde toute la résolution.
#' @return Un objet tmap.
#' @examples
#' \dontrun{
#' library(tmap)
#' fond <- get_carto(pnr("Chartreuse"), villes = TRUE, sommets = 5)
#' tm_carto(fond) +
#'   tm_shape(mes_sites) + tm_dots(fill = "type", size = 0.5)
#'
#' tmap_mode("view")          # la même carte, interactive
#' tm_carto(fond, style = "publi")
#' }
#' @export
tm_carto <- function(fond, style = c("couleur", "publi", "sobre", "relief"),
                    masque = c("voile", "blanc", "aucun"), transparence = NULL,
                    exag = "auto", contour = TRUE, villes = TRUE, sommets = TRUE,
                    legende = TRUE, echelle = TRUE, nord = TRUE, titre = NULL,
                    source = TRUE, px_max = NULL) {
  if (is.null(px_max)) px_max <- if (identical(tryCatch(suppressMessages(
    as.character(tmap::tmap_mode())[1]), error = function(e) "plot"), "view")) 800 else 1200
  if (!requireNamespace("tmap", quietly = TRUE))
    stop("tm_carto() demande le package tmap (version 4) : install.packages(\"tmap\").",
         call. = FALSE)
  if (utils::packageVersion("tmap") < "4.0")
    stop("tm_carto() demande tmap 4 ou plus r\u00e9cent (vous avez la ",
         utils::packageVersion("tmap"), ").", call. = FALSE)
  if (!inherits(fond, "fondcarto"))
    stop("fond doit venir de get_carto().", call. = FALSE)
  style <- match.arg(style)
  masque <- match.arg(masque)
  # couleurs en hexadécimal : en mode "view" (leaflet), les noms R comme
  # "grey15" ne sont pas compris et l'objet disparaît de la légende
  hexa <- function(x) grDevices::rgb(t(grDevices::col2rgb(x)), maxColorValue = 255)
  # seuls les champs de couleur (pas la police, ni les réglages)
  st <- style_complet(.styles[[style]])
  for (n in setdiff(names(st), .non_couleurs))
    if (is.character(st[[n]])) st[[n]] <- hexa(st[[n]])
  noir <- hexa("grey10"); fonce <- hexa("grey15"); blanc <- "#FFFFFF"
  tr <- if (is.null(transparence)) st$transparence else transparence
  a_des <- function(x) !is.null(x) && nrow(x) > 0
  mode <- tryCatch(suppressMessages(as.character(tmap::tmap_mode())[1]),
                   error = function(e) "plot")
  interactif <- identical(mode, "view")
  # étiquettes placées automatiquement à côté des symboles, sans se chevaucher
  # (tm_labels de tmap 4) ; à défaut, texte décalé au-dessus du symbole
  etiquettes <- function(...) {
    # en mode "view", tm_labels coupe parfois les noms : texte simple décalé
    tl <- if (interactif) NULL else
      tryCatch(getExportedValue("tmap", "tm_labels"), error = function(e) NULL)
    if (!is.null(tl)) tl(...) else tmap::tm_text(..., ymod = 1)
  }
  zone <- fond$zone
  cadre <- sf::st_as_sfc(fond$emprise)
  # en mode "view", la carte est reprojetée pour le web (Mercator) : le cadre
  # rectangulaire du Lambert-93 y apparaît de travers. On découpe alors tout
  # à la forme de la zone, sur le fond OpenStreetMap.
  decoupe <- function(x) {
    if (!interactif || is.null(x) || nrow(x) == 0) return(x)
    x <- suppressWarnings(sf::st_intersection(x, sf::st_geometry(zone)))
    x[!sf::st_is_empty(x), ]
  }
  for (n in c("urbain", "iris", "communes", "glaciers", "eau_surfaces", "routes"))
    fond[[n]] <- decoupe(fond[[n]])
  leg_l <- list()                 # légende : traits
  leg_s <- list()                 # légende : symboles

  carte <- tmap::tm_shape(cadre, name = "Emprise", is.main = TRUE) +
    tmap::tm_borders(col_alpha = 0)
  if (!is.null(fond$mnt))
  {
    # relief allégé (px_max pixels sur le grand côté) : tmap, et surtout
    # leaflet en mode "view", peinent sur un raster RGB de plusieurs millions
    # de pixels (lenteur, plantage de R)
    m <- fond$mnt
    if (!is.null(px_max)) {
      fa <- ceiling(max(terra::ncol(m), terra::nrow(m)) / px_max)
      if (fa > 1) m <- terra::aggregate(m, fact = fa, fun = "mean", na.rm = TRUE)
    }
    rgb <- relief_rgb(m, style, tr, exag)
    if (interactif) rgb <- terra::mask(rgb, terra::vect(sf::st_geometry(zone)))
    carte <- carte + tmap::tm_shape(rgb, name = "Relief") +
      tmap::tm_rgb()
  }
  if (a_des(fond$urbain))
    carte <- carte + tmap::tm_shape(fond$urbain, name = "Zones d'habitation") +
      tmap::tm_fill(fill = st$urbain, fill_alpha = 0.6 * (1 - tr / 2))
  if (a_des(fond$iris))
    carte <- carte + tmap::tm_shape(fond$iris, name = "IRIS") +
      tmap::tm_borders(col = st$commune, lwd = 0.3, col_alpha = 0.5, lty = "dashed")
  if (a_des(fond$communes))
    carte <- carte + tmap::tm_shape(fond$communes, name = "Communes") +
      tmap::tm_borders(col = st$commune, lwd = 0.4, col_alpha = 0.6)
  if (a_des(fond$glaciers))
    carte <- carte + tmap::tm_shape(fond$glaciers, name = "Glaciers") +
      tmap::tm_polygons(fill = "#F7FBFD", fill_alpha = 0.85, col = "#9FBFD6", lwd = 0.3)
  if (a_des(fond$eau_surfaces))
    carte <- carte + tmap::tm_shape(fusion_eau(fond$eau_surfaces), name = "Plans d'eau") +
      tmap::tm_polygons(fill = st$eau, col = st$riv, lwd = 0.3)
  if (a_des(fond$eau_lignes)) {
    riv <- decoupe(hors_plans_eau(hors_mer(fond$eau_lignes, fond$mnt), fond$eau_surfaces,
                                   marge = max(diff(sf::st_bbox(fond$emprise)[c(1, 3)]),
                                               diff(sf::st_bbox(fond$emprise)[c(2, 4)])) / 250))
    for (cl in c("ruisseau", "riviere", "principal")) {
      r <- riv[riv$classe == cl, ]
      if (nrow(r) == 0) next
      carte <- carte + tmap::tm_shape(r, name = paste("Cours d'eau :", cl)) +
        tmap::tm_lines(col = if (cl == "principal") st$riv_principal else st$riv,
                       lwd = c(ruisseau = 0.5, riviere = 1, principal = 2)[[cl]],
                       col_alpha = if (cl == "principal") 1 else 1 - tr / 2)
    }
    leg_l$eau <- list(label = "Cours d'eau", col = st$riv_principal, lwd = 2)
  }
  if (a_des(fond$routes)) {
    carte <- carte + tmap::tm_shape(fond$routes, name = "Routes") +
      tmap::tm_lines(col = st$route, lwd = 1, col_alpha = 0.8)
    leg_l$routes <- list(label = "Routes principales", col = st$route, lwd = 1)
  }
  if (masque != "aucun" && !interactif) {
    hors <- sf::st_difference(cadre, sf::st_union(sf::st_geometry(zone)))
    if (length(hors) > 0)
      carte <- carte + tmap::tm_shape(hors, name = "Hors zone") +
        tmap::tm_fill(fill = blanc, fill_alpha = if (masque == "blanc") 1 else 0.45)
  }
  if (is.character(contour)) { st$contour <- hexa(contour[1]); contour <- TRUE }
  if (isTRUE(contour)) {
    carte <- carte + tmap::tm_shape(zone, name = zone$nom[1]) +
      tmap::tm_borders(col = st$contour, lwd = 2)
    leg_l$zone <- list(label = zone$nom[1], col = st$contour, lwd = 2)
  }
  if (sommets && a_des(fond$sommets)) {
    s <- fond$sommets
    s$etiquette <- paste0(s$nom, "\n", format(s$altitude, big.mark = " ", trim = TRUE), " m")
    carte <- carte + tmap::tm_shape(s, name = "Sommets") +
      tmap::tm_symbols(shape = 24, fill = fonce, col = blanc, size = 0.5) +
      etiquettes(text = "etiquette", size = 0.6, fontface = "italic", col = fonce)
    leg_s$sommets <- list(label = "Sommets (altitude en m)", shape = 24, fill = fonce,
                          col = blanc)
  }
  if (villes && a_des(fond$villes)) {
    carte <- carte + tmap::tm_shape(fond$villes, name = "Villes") +
      tmap::tm_symbols(fill = blanc, col = noir, size = 0.4, shape = 21, lwd = 1.5) +
      etiquettes(text = "nom", size = 0.7, col = noir)
    leg_s$villes <- list(label = "Villes", shape = 21, fill = blanc, col = noir)
  }
  if (legende && length(leg_l) > 0)
    carte <- carte + tmap::tm_add_legend(
      type = "lines", labels = vapply(leg_l, `[[`, "", "label"),
      col = vapply(leg_l, `[[`, "", "col"), lwd = vapply(leg_l, `[[`, 1, "lwd"),
      title = "")
  if (legende && length(leg_s) > 0) {
    args <- list(type = "symbols", labels = vapply(leg_s, `[[`, "", "label"),
                 shape = vapply(leg_s, `[[`, 1, "shape"),
                 fill = vapply(leg_s, `[[`, "", "fill"), size = 0.5, lwd = 1.5, title = "")
    # en mode "view", une légende ne peut pas faire varier fill et col à la fois
    args$col <- if (interactif) noir else vapply(leg_s, `[[`, "", "col")
    carte <- carte + do.call(tmap::tm_add_legend, args)
  }
  if (echelle) {
    # barre en trois graduations rondes (0, moitié, longueur), lisible
    lk <- longueur_echelle(diff(sf::st_bbox(fond$emprise)[c(1, 3)]))
    carte <- carte + tmap::tm_scalebar(breaks = c(0, lk / 2, lk), text.size = 0.6,
                                       position = c("left", "bottom"))
  }
  txt_src <- if (isTRUE(source)) sources_ign(fond) else if (is.character(source)) source
  # sources sous la carte, hors du cadre : elles ne chevauchent plus
  # l'échelle ni les noms (en mode "view", dans le coin de la carte)
  if (!is.null(txt_src))
    carte <- carte + tmap::tm_credits(
      couper_source(txt_src), size = 0.55, col = "grey35",
      position = if (interactif) c("right", "bottom") else
        tmap::tm_pos_out("center", "bottom", pos.h = "right"))
  # la flèche du nord n'a pas de sens sur une carte interactive (et s'y
  # affiche mal) : seulement en mode "plot"
  if (nord && !interactif)
    carte <- carte + tmap::tm_compass(position = c("right", "top"))
  if (isTRUE(titre)) titre <- zone$nom[1]
  if (is.character(titre)) carte <- carte + tmap::tm_title(titre)
  carte
}

#' @rdname tm_carto
#' @details `tm_fond()` est l'ancien nom de `tm_carto()`, toujours accepté.
#' @export
tm_fond <- function(...) tm_carto(...)
