#' Palette des altitudes de fondcarto
#'
#' Les couleurs hypsométriques des styles `"couleur"` et `"publi"`, pour
#' les réutiliser avec tmap, mapsf ou terra (voir la vignette).
#'
#' @param n Nombre de couleurs.
#' @param style `"couleur"` ou `"sobre"`.
#' @return Un vecteur de couleurs, des basses vers les hautes altitudes.
#' @export
palette_altitude <- function(n = 100, style = "couleur") {
  style <- match.arg(style, c("couleur", "sobre"))
  grDevices::colorRampPalette(.styles[[style]]$pal)(n)
}

#' Styles disponibles
#'
#' - `"couleur"` : teintes d'altitude (vert, beige, gris clair) et ombrage.
#' - `"publi"` : style « atlas », relief crème et sépia, eau gris-bleu, sans
#'   teintes vertes : un fond discret qui fait ressortir vos propres données.
#' - `"sobre"` : fond gris neutre légèrement ombré, eau gris-bleu.
#' - `"relief"` : ombrage seul, en niveaux de gris, bien contrasté.
#'
#' @return Les noms des styles.
#' @export
styles_fond <- function() names(.styles)

.styles <- list(
  couleur = list(
    pal = c("#DCE9C8", "#C9DDB0", "#E4DDB4", "#D8C59E", "#C9B49A", "#D9D2CB", "#F4F2EF"),
    lum = c(0.45, 0.55), transparence = 0, na = "#E3EEF6",
    riv = "#4A90C8", riv_principal = "#3A78B5", eau = "#A9CDEB",
    urbain = "#8C817D", route = "#C4664A", commune = "grey45", contour = "grey15",
    foret = "#6FA05E", courbe = "#8A6A4B", police = "Fira Sans"),
  publi = list(
    pal = c("#F4EFE6", "#EEE6D7", "#E7DCC8", "#E2D5C0"),
    lum = c(0.62, 0.38), transparence = 0.1, na = "#E8EFF3",
    riv = "#7FA3BF", riv_principal = "#5F87A8", eau = "#C9DCE8",
    urbain = "#B9ADA3", route = "#C99A82", commune = "grey65", contour = "grey25",
    foret = "#B7C49C", courbe = "#A68C74", police = "Alegreya Sans"),
  sobre = list(
    pal = c("#ECECEC", "#F3F3F3", "#FAFAFA"),
    lum = c(0.62, 0.38), transparence = 0, na = "#E6ECF0",
    riv = "#A9BCCB", riv_principal = "#5E8DB8", eau = "#D3DEE7",
    urbain = "#A9A4A0", route = "#9A8F88", commune = "grey60", contour = "grey25",
    foret = "#C3CCBC", courbe = "#9A9A9A", police = "PT Sans"),
  relief = list(
    pal = c("#FFFFFF", "#FFFFFF"),
    lum = c(0.2, 0.8), transparence = 0, na = "#DDE6EC",
    riv = "#6F9CC0", riv_principal = "#3F73A3", eau = "#BFD4E4",
    urbain = "#7A7370", route = "#8C5A46", commune = "grey50", contour = "black",
    foret = "#8FAE86", courbe = "#6B5544", police = "Fira Sans"),
  # relief « à la suisse » (Eduard Imhof) : lumières chaudes et jaunâtres,
  # ombres bleu-violet, teintes d'altitude très douces
  suisse = list(
    pal = c("#A9BC98", "#C3CCA4", "#DCD9B4", "#ECE6CA", "#F6F2E6"),
    lum = c(0.62, 0.48), transparence = 0, na = "#DCE7EE",
    riv = "#5C8FBF", riv_principal = "#3F77AD", eau = "#A7C7E2",
    urbain = "#A39A95", route = "#B0705A", commune = "grey55", contour = "grey15",
    foret = "#7FA070", courbe = "#8A7A66", teinte_ombre = "#2F3D66",
    police = "Fira Sans Condensed"),
  # carte murale d'école des années 1950 : teintes hypsométriques en paliers,
  # mer bleue soulignée de lignes d'eau, caractères à empattements
  ecole = list(
    # échelle d'altitude fixe, en mètres, comme sur les cartes murales : une
    # plaine reste verte, le blanc est réservé aux très hauts sommets
    bornes = c(0, 100, 200, 400, 700, 1000, 1500, 2000, 3000),
    pal = c("#7FB46F", "#A5C97F", "#CFDB8E", "#EDD98A", "#EBBF72", "#DD9C5C",
            "#C27A48", "#A35E3C", "#E4D8CC"),
    lum = c(0.62, 0.42), transparence = 0, na = "#A9CFE3",
    riv = "#2C6FAE", riv_principal = "#1D5A99", eau = "#8DBFDD",
    urbain = "#C0685A", route = "#B0302A", commune = "#6E5A4A", contour = "#2B2118",
    foret = "#5E8F4E", courbe = "#7A5A3A", papier = "#F2E8CF", encre = "#2B2118",
    ville = "#A3242B", police = "Old Standard TT", grain = 0.025, paliers = 0, vieillissement = 0.3,
    hachures = FALSE, lignes_eau = TRUE, arbres = FALSE, pointille = FALSE),
  # carte de Cassini (XVIIIe siècle) : relief en hachures à l'encre sur un
  # papier vieilli, forêts en petits arbres, villes en rose
  cassini = list(
    pal = c("#EFE4C8", "#EADDBE"),
    lum = c(0.66, 0.38), transparence = 0, na = "#DCDCC4",
    riv = "#3F6A86", riv_principal = "#2F5874", eau = "#B4C6BC",
    urbain = "#C98C7A", route = "#7A5636", commune = "#8B7355", contour = "#3B2A1A",
    foret = "#6F7F45", courbe = "#7A5A3A", papier = "#EDE1C4", encre = "#3B2A1A",
    ville = "#3B2A1A", police = "IM FELL English", grain = 0.06, paliers = 0, vieillissement = 1,
    hachures = TRUE, lignes_eau = TRUE, arbres = TRUE, pointille = TRUE,
    cours_eau = "rivieres", ville_rouge = "#B04A3C"),
  # vue panoramique des cartes en relief américaines du début du XXe siècle :
  # vallées vertes, versants ocre et rouille, ombres rouge sombre, lacs turquoise
  panorama = list(
    pal = c("#8A9B74", "#A3A479", "#BE9C70", "#C4825E", "#B5694C", "#A3563F", "#D2BFAC"),
    lum = c(0.46, 0.62), transparence = 0, na = "#6FAAB0",
    riv = "#4E96A2", riv_principal = "#3F8794", eau = "#62A9B2",
    urbain = "#9C7B6B", route = "#7A4A35", commune = "#7D6A58", contour = "#3B2A1A",
    foret = "#5F8456", courbe = "#7A4A35", papier = "#E8DCC0", encre = "#3B2A1A",
    ville = "#3B2A1A", teinte_ombre = "#4A1E22", police = "Crimson Text", grain = 0.018, vieillissement = 0.3,
    paliers = 0, hachures = FALSE, lignes_eau = FALSE, arbres = FALSE, pointille = FALSE)
)

# réglages qui ne sont pas des couleurs, et valeurs par défaut des styles
# « modernes »
.non_couleurs <- c("lum", "transparence", "police", "grain", "paliers", "hachures",
                   "lignes_eau", "arbres", "pointille", "ancien", "bornes", "cours_eau",
                   "vieillissement")
style_complet <- function(st) {
  defaut <- list(papier = "white", encre = "grey10", ville = st$encre %||% "grey10",
                 police = "", grain = 0, paliers = 0, hachures = FALSE,
                 lignes_eau = FALSE, arbres = FALSE, pointille = FALSE,
                 vieillissement = 0, ancien = !is.null(st$papier))
  for (n in names(defaut)) if (is.null(st[[n]])) st[[n]] <- defaut[[n]]
  st
}

# indice de couleur (1..200) ramené à des paliers (teintes en aplats)
en_paliers <- function(i, paliers) {
  if (!paliers) return(i)
  b <- floor((i - 1) / 200 * paliers)
  round(b / max(1, paliers - 1) * 199) + 1
}

# grain du papier : fines taches + marbrures + bords assombris (vieillissement)
grain_papier <- function(nr, nc, force) {
  if (!exists(".Random.seed", envir = globalenv())) stats::runif(1)
  graine <- get(".Random.seed", envir = globalenv())
  on.exit(assign(".Random.seed", graine, envir = globalenv()))
  set.seed(1789)
  fin <- stats::rnorm(nr * nc)
  # marbrures : bruit grossier agrandi
  g <- 24
  gr <- matrix(stats::rnorm((g + 1)^2), g + 1)
  ii <- (seq_len(nr) - 1) / max(1, nr - 1) * g + 1
  jj <- (seq_len(nc) - 1) / max(1, nc - 1) * g + 1
  i0 <- pmin(floor(ii), g); j0 <- pmin(floor(jj), g)
  fi <- ii - i0; fj <- jj - j0
  marb <- outer(seq_len(nr), seq_len(nc), function(a, b)
    gr[cbind(i0[a], j0[b])] * (1 - fi[a]) * (1 - fj[b]) +
      gr[cbind(i0[a] + 1, j0[b])] * fi[a] * (1 - fj[b]) +
      gr[cbind(i0[a], j0[b] + 1)] * (1 - fi[a]) * fj[b] +
      gr[cbind(i0[a] + 1, j0[b] + 1)] * fi[a] * fj[b])
  # bords : jusqu'à force x 2 plus sombres dans les coins
  dy <- abs(seq(-1, 1, length.out = nr)); dx <- abs(seq(-1, 1, length.out = nc))
  bord <- outer(dy, dx, function(a, b) pmax(a, b)^6)
  m <- 1 + force * (0.35 * fin + 0.9 * marb) - force * 2 * bord
  as.vector(t(m))                      # ordre des pixels du raster (par lignes)
}

#' Ombrage du relief
#'
#' Calcule l'ombrage multidirectionnel (moyenne de 4 éclairages, du sud-ouest
#' au nord) utilisé par [plot_fond()]. Utile pour faire son propre rendu avec
#' tmap, mapsf ou terra : voir la vignette.
#'
#' @param mnt Un MNT (`SpatRaster`), par exemple `fond$mnt`.
#' @param exag Exagération verticale : `"auto"` (plus forte pour les reliefs
#'   doux) ou un nombre (1 = aucune).
#' @param alt_lim Plage d'altitudes servant à l'exagération automatique
#'   (par défaut, 1 % - 99 % des valeurs).
#' @return Un `SpatRaster` de valeurs entre 0 (ombre) et 1 (lumière).
#' @examples
#' \dontrun{
#' fond <- get_carto(pnr("Chartreuse"))
#' terra::plot(ombrage(fond$mnt), col = grey.colors(100), legend = FALSE)
#' }
#' @export
ombrage <- function(mnt, exag = "auto", alt_lim = NULL) {
  if (is.null(alt_lim)) {
    q <- terra::global(mnt, function(v) stats::quantile(v, c(0.01, 0.99), na.rm = TRUE))
    alt_lim <- as.numeric(q)
    if (!all(is.finite(alt_lim)) || diff(alt_lim) < 1) alt_lim <- c(0, 100)
  }
  # exagération verticale : les reliefs doux (bocage, plaines) restent lisibles
  if (identical(exag, "auto"))
    exag <- min(8, max(1, 800 / diff(alt_lim)))
  pente <- terra::terrain(mnt * exag, "slope", unit = "radians")
  expo  <- terra::terrain(mnt, "aspect", unit = "radians")
  ombre <- terra::app(terra::rast(lapply(c(225, 270, 315, 360), function(d)
    terra::shade(pente, expo, angle = 40, direction = d))), mean)
  # étirement sur 1 % - 99 % : quelques falaises ou talus très raides ne
  # tassent plus tout le reste dans les tons moyens (relief peu visible)
  rg <- as.numeric(terra::global(ombre, function(v)
    stats::quantile(v, c(0.01, 0.99), na.rm = TRUE)))
  ombre <- if (all(is.finite(rg)) && diff(rg) > 0)
    terra::clamp((ombre - rg[1]) / diff(rg), 0, 1) else ombre * 0 + 1
  names(ombre) <- "ombrage"
  ombre
}

# Image du relief : teinte hypsométrique x ombrage multidirectionnel
image_relief <- function(mnt, st, transparence, exag = "auto") {
  mnt[mnt < -50] <- NA
  q <- terra::global(mnt, function(v) stats::quantile(v, c(0.01, 0.99), na.rm = TRUE))
  alt_lim <- as.numeric(q)
  if (!all(is.finite(alt_lim)) || diff(alt_lim) < 1) alt_lim <- c(0, 100)
  ombre <- ombrage(mnt, exag, alt_lim)
  # calcul en nombres (palette de 200 teintes en RGB, indexée) puis une
  # seule conversion en couleurs : bien plus rapide pixel par pixel
  pal <- grDevices::col2rgb(grDevices::colorRampPalette(st$pal)(200)) / 255
  v_alt <- terra::values(mnt, mat = FALSE)
  v_omb <- terra::values(ombre, mat = FALSE)
  i_col <- round((v_alt - alt_lim[1]) / diff(alt_lim) * 199) + 1
  i_col[i_col < 1] <- 1; i_col[i_col > 200] <- 200
  i_col[is.na(i_col)] <- 1L
  i_col <- en_paliers(i_col, st$paliers %||% 0)
  if (!is.null(st$bornes)) {           # teinte selon l'altitude en mètres
    pal <- grDevices::col2rgb(st$pal) / 255
    i_col <- pmax(1L, findInterval(v_alt, st$bornes))
    i_col[is.na(i_col)] <- 1L
  }
  lum <- st$lum[1] + st$lum[2] * v_omb^0.8
  manque <- is.na(v_alt) | is.na(lum)
  lum[manque] <- 1
  na_rgb <- grDevices::col2rgb(st$na) / 255
  r <- pal[1, i_col] * lum; g <- pal[2, i_col] * lum; b <- pal[3, i_col] * lum
  if (!is.null(st$teinte_ombre)) {
    # ombres teintées (rouge sombre des cartes panoramiques) plutôt que grises
    to <- grDevices::col2rgb(st$teinte_ombre) / 255
    a <- pmax(0, 0.6 - v_omb) / 0.6 * 0.55
    a[is.na(a)] <- 0
    r <- r * (1 - a) + to[1] * a; g <- g * (1 - a) + to[2] * a; b <- b * (1 - a) + to[3] * a
  }
  r[manque] <- na_rgb[1]; g[manque] <- na_rgb[2]; b[manque] <- na_rgb[3]
  if ((st$grain %||% 0) > 0) {
    gp <- grain_papier(terra::nrow(mnt), terra::ncol(mnt), st$grain)
    r <- r * gp; g <- g * gp; b <- b * gp
    r[r < 0] <- 0; g[g < 0] <- 0; b[b < 0] <- 0
  }
  r[r > 1] <- 1; g[g > 1] <- 1; b[b > 1] <- 1
  col_px <- if (transparence > 0)
    grDevices::rgb(r, g, b, alpha = 1 - transparence) else grDevices::rgb(r, g, b)
  structure(matrix(col_px, nrow = terra::nrow(mnt), ncol = terra::ncol(mnt), byrow = TRUE),
            alt_lim = alt_lim, alt_reel = range(v_alt[v_alt > -10], na.rm = TRUE))   # sans les pixels marins négatifs
}

# Longueur « ronde » de la barre d'échelle (~1/5 de la largeur)
longueur_echelle <- function(largeur_m, taille = 1) {
  ronds <- c(0.1, 0.2, 0.5, 1, 2, 5, 10, 20, 25, 50, 100, 200, 500)
  defaut <- ronds[max(c(1, which(ronds <= largeur_m / 4000)))]
  if (taille == 1) return(defaut)
  # longueur ronde la plus proche de taille x la longueur par défaut
  ronds[which.min(abs(log(ronds / (defaut * taille))))]
}

echelle_nord <- function(bb, long_km, echelle = TRUE, nord = TRUE,
                         fond_echelle = TRUE, taille = 1, nord_gauche = FALSE,
                         echelle_droite = FALSE, police = "", papier = "white", encre = "black") {
  dx <- bb[["xmax"]] - bb[["xmin"]]; dy <- bb[["ymax"]] - bb[["ymin"]]
  d  <- min(dx, dy)
  out <- list()
  if (echelle) {
    # barre d'échelle en bas à gauche (à droite si la légende y est), sur
    # un cartouche blanc
    h <- 0.016 * d * taille; L <- long_km * 1000
    x0 <- if (echelle_droite) bb[["xmax"]] - 0.04 * dx - L - 0.075 * d * taille else
      bb[["xmin"]] + 0.04 * dx
    y0 <- bb[["ymin"]] + 0.04 * dy
    if (fond_echelle)
      out <- c(out, list(ggplot2::annotate(
        "rect", xmin = x0 - 0.025 * d * taille, xmax = x0 + L + 0.10 * d * taille,
        ymin = y0 - 0.025 * d * taille, ymax = y0 + 4.6 * h,
        fill = papier, alpha = 0.85, colour = "grey60", linewidth = 0.2)))
    out <- c(out, list(
      ggplot2::annotate("rect", xmin = x0 + c(0, L / 2), xmax = x0 + c(L / 2, L),
                        ymin = y0, ymax = y0 + h, fill = c(encre, papier),
                        colour = encre, linewidth = 0.3),
      ggplot2::annotate("text", x = x0 + c(0, L), y = y0 + 2.9 * h,
                        label = c("0", paste(format(long_km), "km")),
                        size = 3.2 * taille, fontface = "bold", hjust = c(0.5, 0.35),
                        family = police, colour = encre)))
  }
  if (nord) {
    # flèche du nord en haut à droite
    fl <- 0.05 * d
    fx <- if (nord_gauche) bb[["xmin"]] + 0.05 * dx else bb[["xmax"]] - 0.05 * dx
    fy <- bb[["ymax"]] - 0.05 * dy - 1.4 * fl
    out <- c(out, list(
      ggplot2::annotate("polygon", x = fx + c(-0.35, 0, 0.35, 0) * fl * 0.6,
                        y = fy + c(0, fl, 0, 0.3 * fl), fill = encre,
                        colour = papier, linewidth = 0.3),
      ggplot2::annotate("text", x = fx, y = fy + fl * 1.3, label = "N",
                        fontface = "bold", size = 3.4, family = police, colour = encre)))
  }
  out
}

# Retire les tronçons de cours d'eau en mer (estuaires, chenaux saisis au-delà
# du trait de côte). La mer est repérée dans le MNT : le RGE ALTI n'y a pas de
# valeur. Sans MNT ou sans mer, rien ne change.
hors_mer <- function(x, mnt) {
  if (is.null(x) || is.null(mnt) || nrow(x) == 0) return(x)
  r <- mnt
  f <- max(1, round(max(terra::ncol(r), terra::nrow(r)) / 600))
  if (f > 1) r <- terra::aggregate(r, fact = f, fun = "max", na.rm = TRUE)
  if (!anyNA(terra::values(r, mat = FALSE))) return(x)
  terre <- terra::ifel(is.na(r), NA, 1)
  if (is.na(terra::global(terre, "max", na.rm = TRUE)[1, 1])) return(x)
  terre <- sf_depuis_terra(terra::as.polygons(terre), sf::st_crs(x))
  # la terre élargie d'une maille garde les embouchures jusqu'à la côte ;
  # la mer est tout le reste (cadre élargi pour couvrir les bords)
  terre <- sf::st_union(sf::st_buffer(sf::st_make_valid(terre), terra::res(r)[1]))
  cadre <- sf::st_buffer(sf::st_as_sfc(sf::st_bbox(x)), 1000)
  terre <- suppressWarnings(sf::st_set_crs(terre, sf::st_crs(x)))
  cadre <- suppressWarnings(sf::st_set_crs(cadre, sf::st_crs(x)))
  mer <- sf::st_difference(cadre, terre)
  if (all(sf::st_is_empty(mer))) return(x)
  touche <- lengths(sf::st_intersects(x, mer)) > 0
  if (!any(touche)) return(x)
  coupe <- suppressWarnings(sf::st_difference(x[touche, ], mer))
  coupe <- coupe[!sf::st_is_empty(coupe), ]
  if (nrow(coupe) > 0)
    coupe <- suppressWarnings(sf::st_collection_extract(coupe, "LINESTRING"))
  suppressWarnings(sf::st_cast(rbind(x[!touche, ], coupe[, names(x)]), "MULTILINESTRING"))
}

# Légende dessinée avec grid (indépendante des échelles ggplot : vous pouvez
# utiliser fill / colour pour vos propres données sans conflit)
legende_grob <- function(items, alt = NULL, taille = 7, pos = "bas-droite", f = 1,
                         police = "", papier = "white", encre = "grey10",
                         ville = "grey10") {
  # f agrandit ou réduit toute la légende (texte, symboles, marges) en
  # gardant ses proportions
  taille <- taille * f
  pt <- function(x) grid::unit(x * f, "points")
  lw <- function(x) x * f * 72.27 / 25.4              # mm ggplot -> points
  pas <- grid::unit(1.25 * taille, "points")
  n <- length(items)
  # largeur des textes, mesurée sur le périphérique courant (qui peut ne pas
  # connaître la police : il en prend une autre, sans gravité)
  larg_txt <- sans_alerte_police(max(vapply(c(vapply(items, `[[`, "", "label"), "Altitude (m)"),
                         function(t) grid::convertWidth(grid::grobWidth(
                           grid::textGrob(t, gp = grid::gpar(fontsize = taille,
                                                             fontfamily = police))),
                           "points", valueOnly = TRUE), numeric(1))))
  W <- (10 + 22 + 6 + 8) * f + larg_txt               # points
  H_alt <- if (!is.null(alt)) 3.2 * taille + 6 * f else 0
  H <- 12 * f + n * 1.25 * taille + H_alt
  just <- switch(pos, "bas-droite" = c(1, 0), "bas-gauche" = c(0, 0),
                 "haut-droite" = c(1, 1), "haut-gauche" = c(0, 1))
  vp <- grid::viewport(x = grid::unit(just[1], "npc") + pt(if (just[1] == 1) -6 else 6),
                       y = grid::unit(just[2], "npc") + pt(if (just[2] == 1) -6 else 6),
                       width = grid::unit(W, "points"), height = grid::unit(H, "points"),
                       just = just)
  enf <- list(grid::rectGrob(gp = grid::gpar(fill = grDevices::adjustcolor(papier, 0.88),
                                             col = "grey60", lwd = 0.5 * f)))
  for (k in seq_len(n)) {
    it <- items[[k]]
    y <- grid::unit(H - 6 * f - (k - 0.5) * 1.25 * taille, "points")
    xs <- pt(c(10, 32))
    g <- switch(it$type,
      ligne = grid::segmentsGrob(xs[1], y, xs[2], y,
                                 gp = grid::gpar(col = it$col, lwd = lw(it$lw), lineend = "round",
                                                 lty = it$lty %||% "solid")),
      surface = grid::rectGrob(pt(21), y, pt(20),
                               grid::unit(0.8 * taille, "points"),
                               gp = grid::gpar(fill = it$fill, col = it$col %||% NA, lwd = 0.5 * f)),
      point = grid::pointsGrob(pt(21), y, pch = 21, size = pt(5),
                               gp = grid::gpar(col = ville, fill = papier, lwd = f)),
      carre = grid::pointsGrob(pt(21), y, pch = 22, size = pt(6),
                               gp = grid::gpar(col = papier, fill = ville, lwd = 0.6 * f)),
      rond_plein = grid::pointsGrob(pt(21), y, pch = 21, size = pt(5.5),
                                    gp = grid::gpar(col = papier, fill = ville, lwd = 0.6 * f)),
      carre_rouge = grid::pointsGrob(pt(21), y, pch = 22, size = pt(6),
                                     gp = grid::gpar(col = encre, fill = it$fill, lwd = 0.5 * f)),
      eglise = {
        ic <- icones_eglise(0, 0, 1)
        gx <- function(v) pt(21 + v * 9); gy <- function(v) y + pt((v - 0.45) * 9)
        grid::gTree(children = do.call(grid::gList, c(
          lapply(split(ic$poly, ic$poly$id), function(d)
            grid::polygonGrob(gx(d$x), gy(d$y), gp = grid::gpar(fill = papier, col = encre,
                                                                lwd = 0.5 * f))),
          list(grid::segmentsGrob(gx(ic$traits$x0), gy(ic$traits$y0), gx(ic$traits$x1),
                                  gy(ic$traits$y1), gp = grid::gpar(col = encre, lwd = 0.6 * f))))))
      },
      triangle = grid::pointsGrob(pt(21), y, pch = 24, size = pt(5),
                                  gp = grid::gpar(col = papier, fill = encre, lwd = 0.6 * f)))
    enf <- c(enf, list(g, grid::textGrob(it$label, pt(38), y, just = "left",
                                         gp = grid::gpar(fontsize = taille, col = encre,
                                                         fontfamily = police))))
  }
  if (!is.null(alt)) {
    y0 <- 6 * f + 0.9 * taille
    enf <- c(enf, list(
      grid::textGrob("Altitude (m)", pt(10), grid::unit(y0 + 2.1 * taille, "points"),
                     just = "left", gp = grid::gpar(fontsize = taille, fontface = "bold",
                                                    fontfamily = police, col = encre)),
      grid::rasterGrob(matrix(alt$cols, nrow = 1), x = pt(10),
                       y = grid::unit(y0 + 0.9 * taille, "points"),
                       width = grid::unit(W - 20 * f, "points"), height = grid::unit(0.7 * taille, "points"),
                       just = c(0, 0.5), interpolate = TRUE),
      grid::textGrob(round(alt$lim[1]), pt(10),
                     grid::unit(y0 - 0.1 * taille, "points"), just = "left",
                     gp = grid::gpar(fontsize = taille * 0.9, fontfamily = police, col = encre)),
      grid::textGrob(round(alt$lim[2]), grid::unit(W - 10 * f, "points"),
                     grid::unit(y0 - 0.1 * taille, "points"), just = "right",
                     gp = grid::gpar(fontsize = taille * 0.9, fontfamily = police, col = encre))))
  }
  # annotation_custom() remplace le viewport du grob qu'on lui donne : on
  # emboîte donc le nôtre dans un gTree de plus
  structure(grid::gTree(children = grid::gList(
    grid::gTree(children = do.call(grid::gList, enf), vp = vp))), taille_pt = c(W, H))
}

#' Dessiner un fond de carte
#'
#' Transforme le résultat de [get_carto()] en carte `ggplot2`, à
#' laquelle on peut ajouter ses propres couches :
#' `plot_fond(fond) + geom_sf(data = mes_points)`.
#'
#' @param fond Un objet renvoyé par [get_carto()].
#' @param style Un des [styles_fond()] : `"couleur"`, `"publi"`, `"sobre"`,
#'   `"relief"`, `"suisse"` (relief à la manière d'Imhof : lumières chaudes,
#'   ombres bleutées), `"ecole"` (carte murale d'école des années 1950 :
#'   teintes en paliers, lignes d'eau le long des côtes), `"cassini"` (relief en hachures,
#'   papier vieilli, forêts en petits arbres, villes pointillées ; plus beau
#'   avec `vegetation = TRUE` et `urbain = TRUE` dans [get_carto()]) et
#'   `"panorama"` (cartes en relief du début du XXe siècle : vallées vertes,
#'   versants ocre et rouille, ombres rouge sombre).
#' @param transparence Éclaircit tout le fond (0 = couleurs pleines, 0.6 =
#'   très pâle). Par défaut, celle du style.
#' @param masque Hors de la zone : `"voile"` (légèrement blanchi),
#'   `"blanc"` (rien n'est dessiné hors de la zone) ou `"aucun"`.
#' @param contour Dessiner le contour de la zone (`TRUE`/`FALSE`), ou sa
#'   couleur : `contour = "red"`. Pour les limites communales :
#'   `couleurs = list(commune = "#555555")`.
#' @param echelle Barre d'échelle : `TRUE` (longueur ronde choisie selon la
#'   carte), `FALSE`, ou une longueur en km (`echelle = 10`).
#' @param taille_echelle Agrandit (> 1) ou réduit (< 1) toute la barre
#'   d'échelle (longueur, épaisseur, texte, cartouche) en gardant ses
#'   proportions. La longueur reste un nombre rond de km : elle suit donc
#'   `taille_echelle` au plus près. Avec `echelle = 10`, la longueur est
#'   imposée et seul le reste change de taille.
#' @param nord Flèche du nord.
#' @param fond_echelle Cartouche blanc sous la barre d'échelle, pour la
#'   rendre lisible sur le relief.
#' @param legende Légende dans la carte (couches présentes et altitudes).
#' @param taille_legende Agrandit (> 1) ou réduit (< 1) toute la légende,
#'   texte, symboles et marges ensemble, sans changer ses proportions.
#'   Dessinée à part, elle ne gêne pas les légendes de vos propres couches.
#' @param pos_legende `"auto"` (par défaut : le coin qui cache le moins de
#'   sommets et de villes), `"bas-droite"`, `"bas-gauche"`, `"haut-droite"`
#'   ou `"haut-gauche"`.
#' @param villes Étiqueter les villes choisies par
#'   `get_carto(villes = TRUE)`. Utilise \pkg{ggrepel} s'il est installé
#'   (étiquettes qui ne se chevauchent pas).
#' @param taille_villes Taille du texte des villes (points ggplot2).
#' @param sommets Étiqueter les sommets choisis par
#'   `get_carto(sommets = ...)` (triangle, nom et altitude).
#' @param exporter Pour enregistrer la carte en même temps : un format
#'   (`"png"`, `"pdf"`, `"svg"`, `"jpg"`, `"tiff"`), le fichier s'appelant alors
#'   `carte_<zone>.<format>` dans le dossier de travail, ou un nom de fichier
#'   (`"figures/calvados.pdf"`). `"gpkg"` exporte les données elles-mêmes
#'   pour QGIS (voir [exporter_gpkg()]). Plusieurs à la fois :
#'   `c("png", "gpkg")`. Pour exporter après avoir ajouté vos couches,
#'   utilisez [exporter_carte()].
#' @param largeur_cm,dpi Largeur et résolution de l'export ; la hauteur suit
#'   les proportions de la carte.
#' @param titre Titre de la carte (`NULL` ou `FALSE` = aucun, `TRUE` = nom de la zone).
#' @param exag Exagération verticale de l'ombrage : `"auto"` (plus forte
#'   pour les reliefs doux) ou un nombre (1 = aucune).
#' @param couleurs Pour modifier le style choisi : une liste de couleurs qui
#'   remplacent celles du style, par exemple `list(urbain = "#E8A87C",
#'   route = "black")`. Éléments : `urbain`, `route`, `riv` (cours d'eau),
#'   `riv_principal`, `eau` (plans d'eau), `foret`, `courbe`, `commune`,
#'   `contour` (limite de la zone), `na` (mer et hors MNT), `pal` (palette
#'   des altitudes, plusieurs couleurs). Voir [couleurs_style()].
#' @param cours_eau Cours d'eau dessinés : `"tous"` (par défaut),
#'   `"rivieres"` (sans les ruisseaux) ou `"principaux"`. Le style
#'   `"cassini"` ne garde par défaut que les rivières, comme la carte
#'   d'origine.
#' @param source Écrire sous la carte la mention des sources (IGN : RGE
#'   ALTI, BD TOPO, ADMIN EXPRESS… selon les couches présentes, avec
#'   l'année), demandée par la licence ouverte Etalab. `TRUE` par défaut ;
#'   ou un texte de votre choix. Voir [sources_ign()].
#' @param px_max Taille maximale de l'image du relief, en pixels sur le plus
#'   grand côté (1500 par défaut : net à l'écran et à l'impression, et
#'   léger pour RStudio). `NULL` garde toute la résolution du MNT.
#' @param vieillissement Intensité du vieillissement du papier, appliqué à
#'   toute la carte (relief, couches, textes et légende) : jaunissement
#'   irrégulier, taches de rousseur, auréole, encre délavée par endroits,
#'   et coins usés. `0` = aucun, `1` = fort (réglage du style
#'   `"cassini"`), 2 = très usé, 3 = au maximum. Par défaut (`NULL`), celui du style : 1 pour
#'   `"cassini"`, 0,3 (léger) pour `"ecole"` et `"panorama"`, 0 pour les autres
#'   (dont `"suisse"`).
#'   Texture calculée (aucune image externe) ; même rendu à chaque appel.
#' @param pliures Ajouter les traces d'une carte pliée en 3 dans la largeur et
#'   en 2 dans la hauteur (`FALSE` par défaut). Seulement avec un
#'   vieillissement supérieur à 0.
#' @return Un objet `ggplot`, en Lambert-93.
#' @examples
#' \dontrun{
#' fond <- get_carto(pnr("Chartreuse"), urbain = TRUE)
#' plot_fond(fond, style = "publi")
#' plot_fond(fond, couleurs = list(urbain = "#D98C6A"), cours_eau = "principaux")
#' ggplot2::ggsave("carte.png", plot_fond(fond), width = 16, height = 16,
#'                 units = "cm", dpi = 300)
#' }
#' @export
plot_fond <- function(fond, style = "couleur", transparence = NULL,
                      masque = c("voile", "blanc", "aucun"), contour = TRUE,
                      echelle = TRUE, taille_echelle = 1, nord = TRUE, fond_echelle = TRUE,
                      legende = TRUE, taille_legende = 1, pos_legende = "auto", villes = TRUE,
                      taille_villes = 4, sommets = TRUE, titre = NULL, exag = "auto",
                      exporter = NULL, largeur_cm = 16, dpi = 300,
                      couleurs = NULL, cours_eau = c("tous", "rivieres", "principaux"),
                      px_max = 1500, source = TRUE, vieillissement = NULL,
                      pliures = FALSE) {
  if (!inherits(fond, "fondcarto"))
    stop("fond doit venir de get_carto().", call. = FALSE)
  style <- match.arg(style, names(.styles))
  masque <- match.arg(masque)
  cours_eau_defaut <- missing(cours_eau)
  cours_eau <- match.arg(cours_eau)
  pos_legende <- match.arg(pos_legende, c("auto", "bas-droite", "bas-gauche",
                                          "haut-droite", "haut-gauche"))
  st <- style_complet(.styles[[style]])
  if (cours_eau_defaut && !is.null(st$cours_eau)) cours_eau <- st$cours_eau
  st$police <- police_style(st$police, ancien = st$ancien)
  # vieillissement : 0 = neuf ; 1 = réglage du style cassini ; jusqu'à 2
  v_style <- st$vieillissement %||% 0
  if (!is.null(vieillissement)) {
    if (!is.numeric(vieillissement) || length(vieillissement) != 1 ||
        is.na(vieillissement) || vieillissement < 0 || vieillissement > 3)
      stop("vieillissement doit \u00eatre un nombre entre 0 et 3 (0 = aucun, 1 = cassini).",
           call. = FALSE)
    st$grain <- if (v_style > 0) st$grain * vieillissement / v_style else
      0.05 * vieillissement
    st$vieillissement <- vieillissement
  }
  if (length(couleurs)) {
    inconnus <- setdiff(names(couleurs), setdiff(names(st), .non_couleurs))
    if (length(inconnus) || is.null(names(couleurs)))
      stop("couleurs : \u00e9l\u00e9ments inconnus (", paste(inconnus, collapse = ", "),
           "). Possibles : ", paste(setdiff(names(st), .non_couleurs),
                                    collapse = ", "), call. = FALSE)
    st[names(couleurs)] <- couleurs
  }
  items <- list(); alt <- NULL
  a_des <- function(x) !is.null(x) && nrow(x) > 0
  pb <- barre("Pr\u00e9paration de la carte", 6)
  tr <- if (is.null(transparence)) st$transparence else transparence
  bb <- fond$emprise
  zone <- fond$zone
  # avec voisinage : le voile (ou le blanc) commence au-delà des communes
  # voisines, le contour reste celui du territoire choisi
  zone_m <- if (!is.null(fond$voisinage)) fond$voisinage else zone
  aire <- fond$infos$aire_km2 %||% 1000
  # épaisseurs : un peu plus fines sur un grand territoire
  k <- if (aire > 20000) 0.6 else if (aire > 2500) 0.8 else 1

  # tout ce qui est hors zone disparaît si masque = "blanc"
  dans <- function(x) {
    if (is.null(x) || masque != "blanc") return(x)
    x <- suppressWarnings(sf::st_intersection(x, sf::st_geometry(zone_m)))
    x[!sf::st_is_empty(x), ]
  }

  # lignes fusionnées en un seul objet par classe et allégées (tolérance
  # invisible à l'écran) : ggplot dessine alors un tracé au lieu de milliers
  # de tronçons, beaucoup plus vite (routes, cours d'eau, limites communales)
  tol <- max(bb[["xmax"]] - bb[["xmin"]], bb[["ymax"]] - bb[["ymin"]]) / 5000
  fusion <- function(x) {
    if (is.null(x) || nrow(x) == 0) return(x)
    g <- sf::st_geometry(x)
    if (isTRUE(sf::st_dimension(g[1]) == 2)) g <- sf::st_boundary(g)
    g <- suppressWarnings(sf::st_simplify(sf::st_combine(g), dTolerance = tol))
    sf::st_sf(geometry = g)
  }

  p <- ggplot2::ggplot()

  if (!is.null(fond$mnt)) {
    m <- fond$mnt
    # relief ramené à px_max pixels : bien assez à l'écran, et RStudio
    # redessine beaucoup plus vite qu'avec l'image pleine résolution
    if (!is.null(px_max)) {
      fa <- ceiling(max(terra::ncol(m), terra::nrow(m)) / px_max)
      if (fa > 1) m <- terra::aggregate(m, fact = fa, fun = "mean", na.rm = TRUE)
    }
    if (masque == "blanc") m <- terra::mask(m, terra::vect(zone_m))
    # l'image du relief (ombrage compris) est gardée en mémoire : redessiner
    # la même carte (autre titre, autres couches…) ne la recalcule pas
    cle <- paste(style, tr, format(exag), masque, terra::ncol(m), terra::nrow(m),
                 paste(st$pal, collapse = ""), st$na,
                 paste(round(as.vector(terra::ext(m))), collapse = ","),
                 signif(sum(terra::values(m, mat = FALSE), na.rm = TRUE), 12))
    img <- if (identical(.memo$relief_cle, cle)) .memo$relief_img else {
      im <- image_relief(m, st, tr, exag)
      avancer(pb)
      .memo$relief_cle <- cle; .memo$relief_img <- im
      im
    }
    if (masque == "blanc") {
      hors_zone <- matrix(is.na(terra::values(m, mat = FALSE)), nrow = nrow(img),
                          byrow = TRUE)
      img[hors_zone] <- "#FFFFFF00"
    }
    if (!style %in% c("relief", "sobre", "cassini", "panorama")) {
      # les couleurs sont étirées sur 1 % - 99 % des altitudes (contraste),
      # mais la légende va du vrai minimum au vrai maximum : les extrêmes
      # gardent la couleur de la borne, comme sur la carte
      lim <- attr(img, "alt_lim")
      reel <- attr(img, "alt_reel")
      if (!all(is.finite(reel)) || diff(reel) < 1) reel <- lim
      pal <- grDevices::colorRampPalette(st$pal)(200)
      v <- seq(reel[1], reel[2], length.out = 100)
      cols <- if (!is.null(st$bornes)) st$pal[pmax(1L, findInterval(v, st$bornes))] else
        pal[en_paliers(pmin(pmax(round((v - lim[1]) / diff(lim) * 199) + 1, 1), 200),
                       st$paliers)]
      lim <- reel
      rgbc <- grDevices::col2rgb(cols) / 255 * (st$lum[1] + st$lum[2] * 0.75)
      cols <- grDevices::rgb(pmin(rgbc[1, ], 1), pmin(rgbc[2, ], 1), pmin(rgbc[3, ], 1))
      alt <- list(lim = lim, cols = grDevices::adjustcolor(cols, alpha.f = 1 - tr))
    }
    e <- as.vector(terra::ext(m))
    p <- p + ggplot2::annotation_raster(img, xmin = e[1], xmax = e[2],
                                        ymin = e[3], ymax = e[4])
    if (isTRUE(st$hachures)) {
      ha <- hachures_relief(m)
      avancer(pb)
      if (!is.null(ha))
        for (cl in 1:4) {
          d <- ha[ha$classe == cl, ]
          if (nrow(d)) p <- p + ggplot2::geom_segment(
            data = d, ggplot2::aes(x = x0, y = y0, xend = x1, yend = y1),
            colour = st$encre, linewidth = c(0.08, 0.13, 0.2, 0.28)[cl] * k,
            alpha = c(0.35, 0.55, 0.75, 0.9)[cl], lineend = "round", inherit.aes = FALSE)
        }
    }
    if (isTRUE(st$lignes_eau) && masque != "blanc") {
      le <- lignes_eau(fond$mnt, bb)
      avancer(pb)
      if (!is.null(le))
        p <- p + ggplot2::geom_sf(data = le, colour = st$riv,
                                  linewidth = 0.34 * k, alpha = le$alpha)
    }
  }


  if (a_des(fond$vegetation) && isTRUE(st$arbres)) {
    vg <- dans(fond$vegetation)
    p <- p + ggplot2::geom_sf(data = vg, fill = st$foret, colour = NA, alpha = 0.22)
    ar <- petits_arbres(vg, bb)
    avancer(pb)
    if (!is.null(ar))
      p <- p + ggplot2::geom_point(data = ar, ggplot2::aes(x, y), shape = 21,
                                   fill = st$foret, colour = st$encre, size = 0.55 * k,
                                   stroke = 0.12, inherit.aes = FALSE)
    items$vegetation <- list(type = "surface", label = "For\u00eats et bois",
                             fill = st$foret, col = st$encre)
  } else if (a_des(fond$vegetation)) {
    p <- p + ggplot2::geom_sf(data = dans(fond$vegetation), fill = st$foret, colour = NA,
                              alpha = 0.45 * (1 - tr / 2))
    items$vegetation <- list(type = "surface", label = "For\u00eats et bois",
                             fill = grDevices::adjustcolor(st$foret, 0.45 * (1 - tr / 2)))
  }
  if (a_des(fond$courbes)) {
    cb <- dans(fond$courbes)
    eq <- attr(fond$courbes, "equidistance")
    p <- p +
      ggplot2::geom_sf(data = fusion(cb[!cb$maitresse, ]), colour = st$courbe,
                       linewidth = 0.12 * k, alpha = 0.55 * (1 - tr / 2)) +
      ggplot2::geom_sf(data = fusion(cb[cb$maitresse, ]), colour = st$courbe,
                       linewidth = 0.3 * k, alpha = 0.75 * (1 - tr / 2))
    items$courbes <- list(type = "ligne", label = if (!is.null(eq))
      paste0("Courbes de niveau (", eq, " m)") else "Courbes de niveau",
      col = grDevices::adjustcolor(st$courbe, 0.75), lw = 0.3)
  }
  rouges <- NULL           # villes rouge-brun (Cassini) : les noms les évitent
  if (a_des(fond$urbain) && isTRUE(st$pointille)) {
    # à la Cassini : îlot cerné d'encre, léger lavis rose et pointillé, le
    # relief reste visible dessous
    ub <- dans(fond$urbain)
    cote <- max(bb[["xmax"]] - bb[["xmin"]], bb[["ymax"]] - bb[["ymin"]])
    grande <- as.numeric(sf::st_area(ub)) > max(3e5, cote^2 * 2e-4)
    if (any(grande)) {
      # villes : îlot rouge-brun plein, cerné d'encre (Lyon, Rennes… chez Cassini)
      rouges <- ub[grande, ]
      p <- p + ggplot2::geom_sf(data = ub[grande, ], fill = st$ville_rouge,
                                colour = st$encre, alpha = 0.9, linewidth = 0.2 * k)
      items$villes_rouges <- list(type = "surface", label = "Villes",
                                  fill = st$ville_rouge, col = st$encre)
    }
    ub <- ub[!grande, ]
    p <- p + ggplot2::geom_sf(data = ub, fill = st$urbain, colour = st$encre,
                              alpha = 0.3, linewidth = 0.18 * k)
    pt <- if (nrow(ub)) pointille(ub, bb)
    if (!is.null(pt))
      p <- p + ggplot2::geom_point(data = pt, ggplot2::aes(x, y), shape = 16,
                                   colour = st$encre, size = 0.12, alpha = 0.7,
                                   inherit.aes = FALSE)
    if (nrow(ub))
      items$urbain <- list(type = "surface", label = "Hameaux et faubourgs",
                           fill = grDevices::adjustcolor(st$urbain, 0.5), col = st$encre)
  } else if (a_des(fond$urbain)) {
    p <- p + ggplot2::geom_sf(data = dans(fond$urbain), fill = st$urbain, colour = NA,
                              alpha = 1 - tr / 3)
    items$urbain <- list(type = "surface", label = "Zones d'habitation",
                         fill = grDevices::adjustcolor(st$urbain, 1 - tr / 3))
  }
  if (a_des(fond$iris)) {
    p <- p + ggplot2::geom_sf(data = fusion(dans(fond$iris)), fill = NA,
                              colour = st$commune, linewidth = 0.1 * k, linetype = "22")
    items$iris <- list(type = "ligne", label = "Limites des IRIS",
                       col = st$commune, lw = 0.18, lty = "22")
  }
  if (a_des(fond$communes)) {
    p <- p + ggplot2::geom_sf(data = fusion(dans(fond$communes)), fill = NA,
                              colour = st$commune, linewidth = 0.15 * k)
    items$communes <- list(type = "ligne", label = "Limites communales",
                           col = st$commune, lw = 0.25)
  }
  if (a_des(fond$glaciers)) {
    p <- p + ggplot2::geom_sf(data = dans(fond$glaciers), fill = "#F7FBFD",
                              colour = "#9FBFD6", linewidth = 0.12 * k,
                              alpha = 0.85 * (1 - tr / 2))
    items$glaciers <- list(type = "surface", label = "Glaciers et n\u00e9v\u00e9s",
                           fill = "#F7FBFD", col = "#9FBFD6")
  }
  if (a_des(fond$eau_surfaces)) {
    p <- p + ggplot2::geom_sf(data = dans(fusion_eau(fond$eau_surfaces)), fill = st$eau,
                              colour = st$riv, linewidth = 0.12 * k,
                              alpha = 1 - tr / 2)
    items$surfaces <- list(type = "surface", label = "Plans d'eau",
                           fill = grDevices::adjustcolor(st$eau, 1 - tr / 2), col = st$riv)
  }
  if (a_des(fond$eau_lignes)) {
    # cours d'eau fusionnés par classe puis coupés à la côte, gardés en
    # mémoire pour les appels suivants sur le même fond
    cle_riv <- paste(masque, nrow(fond$eau_lignes), nrow(fond$eau_surfaces) %||% 0, tol,
                     paste(round(sf::st_bbox(fond$eau_lignes)), collapse = ","),
                     if (!is.null(fond$mnt)) paste(terra::ncol(fond$mnt),
                       round(as.vector(terra::ext(fond$mnt)))) else "")
    riv <- if (identical(.memo$riv_cle, cle_riv)) .memo$riv else {
      r0 <- dans(fond$eau_lignes)
      r0 <- do.call(rbind, lapply(split(r0, r0$classe), function(r)
        cbind(fusion(r), classe = r$classe[1])))
      r0 <- hors_mer(r0, fond$mnt)
      r0 <- hors_plans_eau(r0, fond$eau_surfaces,
                           marge = max(bb[["xmax"]] - bb[["xmin"]], bb[["ymax"]] - bb[["ymin"]]) / 250)
      .memo$riv_cle <- cle_riv; .memo$riv <- r0
      r0
    }
    riv <- riv[riv$classe %in% switch(cours_eau, tous = c("principal", "riviere", "ruisseau"),
                                      rivieres = c("principal", "riviere"),
                                      principaux = "principal"), ]
    if (any(riv$classe == "principal"))
      items$riv_p <- list(type = "ligne", label = "Cours d'eau principaux",
                          col = st$riv_principal, lw = 0.75)
    if (any(riv$classe != "principal"))
      items$riv <- list(type = "ligne", label = "Autres cours d'eau",
                        col = grDevices::adjustcolor(st$riv, 1 - tr / 2), lw = 0.4)
    p <- p +
      ggplot2::geom_sf(data = riv[riv$classe == "ruisseau", ], colour = st$riv,
                       linewidth = 0.2 * k, alpha = 1 - tr) +
      ggplot2::geom_sf(data = riv[riv$classe == "riviere", ], colour = st$riv,
                       linewidth = 0.4 * k, alpha = 1 - tr / 2) +
      ggplot2::geom_sf(data = riv[riv$classe == "principal", ],
                       colour = st$riv_principal, linewidth = 0.75 * k,
                       lineend = "round")
  }
  if (a_des(fond$routes)) {
    ro <- dans(fond$routes)
    imp <- pmin(pmax(ro$importance, 1), 6)
    epais <- c(0.5, 0.38, 0.26, 0.16, 0.11, 0.1)
    for (i in sort(unique(imp), decreasing = TRUE))   # grandes routes au-dessus
      p <- p + ggplot2::geom_sf(data = fusion(ro[imp == i, ]), colour = st$route,
                                linewidth = epais[i] * k,
                                alpha = (1 - tr / 2) * if (i <= 2) 0.85 else 0.6)
    items$routes <- list(type = "ligne", label = "Routes principales",
                         col = grDevices::adjustcolor(st$route, 1 - tr / 2), lw = 0.5)
  }
  # voile hors zone, posé sur toutes les couches de fond (eau, routes…)
  if (masque == "voile") {
    hors <- sf::st_difference(sf::st_as_sfc(bb), sf::st_union(sf::st_geometry(zone_m)))
    if (length(hors) > 0)
      p <- p + ggplot2::geom_sf(data = hors, fill = st$papier, colour = NA, alpha = 0.45)
  }
  # contour = "red" : couleur du contour de la zone
  if (is.character(contour)) { st$contour <- contour[1]; contour <- TRUE }
  if (isTRUE(contour)) {
    p <- p +
      ggplot2::geom_sf(data = zone, fill = NA, colour = st$papier, linewidth = 1.4 * k) +
      ggplot2::geom_sf(data = zone, fill = NA, colour = st$contour, linewidth = 0.6 * k)
    items$zone <- list(type = "ligne", label = zone$nom[1], col = st$contour, lw = 0.6)
  }
  if (villes && a_des(fond$villes) && isTRUE(st$pointille)) {
    gr <- grande_ville(fond$villes)
    if (any(gr) && !a_des(fond$urbain))
      items$villes_rouges <- list(type = "surface", label = "Villes",
                                  fill = st$ville_rouge, col = st$encre)
    if (any(!gr)) items$villes <- list(type = "eglise", label = "Bourg, paroisse")
  } else if (villes && a_des(fond$villes)) {
    cat_v <- categorie_ville(fond$villes$statut, nrow(fond$villes))
    if (any(cat_v == "pref"))
      items$prefectures <- list(type = "carre", label = "Pr\u00e9fecture")
    if (any(cat_v == "spref"))
      items$sous_prefectures <- list(type = "rond_plein", label = "Sous-pr\u00e9fecture")
    if (any(cat_v == "autre"))
      items$villes <- list(type = "point", label = if (any(cat_v != "autre"))
        "Autre commune" else "Villes")
  }
  if (sommets && a_des(fond$sommets))
    items$sommets <- list(type = "triangle", label = "Sommets (altitude en m)")
  zone_legende <- NULL
  if (legende && (length(items) > 0 || !is.null(alt))) {
    its <- items[intersect(c("zone", "villes_rouges", "prefectures", "sous_prefectures", "villes", "sommets",
                             "riv_p", "riv", "surfaces", "glaciers", "vegetation",
                             "urbain", "routes", "courbes", "communes", "iris"), names(items))]
    lg <- legende_grob(its, alt, pos = "bas-droite", f = taille_legende * 1.03,
                       police = st$police, papier = st$papier, encre = st$encre,
                       ville = st$ville)
    # emprise approximative de la légende en coordonnées carte, pour une carte
    # de 16 cm de large (largeur d'export par défaut)
    u <- (bb[["xmax"]] - bb[["xmin"]]) / 453
    wl <- (attr(lg, "taille_pt")[1] + 10) * u; hl <- (attr(lg, "taille_pt")[2] + 10) * u
    boite <- function(pos) c(
      if (grepl("droite", pos)) c(bb[["xmax"]] - wl, bb[["xmax"]]) else c(bb[["xmin"]], bb[["xmin"]] + wl),
      if (grepl("bas", pos)) c(bb[["ymin"]], bb[["ymin"]] + hl) else c(bb[["ymax"]] - hl, bb[["ymax"]]))
    if (pos_legende == "auto") {
      # le coin qui cache le moins de sommets et de villes (le bas-gauche
      # est pris par l'échelle)
      # poids : les plus grandes villes comptent le plus, puis les sommets
      pts <- NULL; poids <- NULL
      if (villes && a_des(fond$villes)) {
        pts <- sf::st_coordinates(fond$villes)[, 1:2, drop = FALSE]
        poids <- 10 / fond$villes$rang
      }
      if (sommets && a_des(fond$sommets)) {
        pts <- rbind(pts, sf::st_coordinates(fond$sommets)[, 1:2, drop = FALSE])
        poids <- c(poids, rep(3, nrow(fond$sommets)))
      }
      coins <- c("bas-droite", "haut-droite", "haut-gauche")
      n_caches <- vapply(coins, function(cn) {
        b <- boite(cn)
        if (is.null(pts)) return(0)
        sum(poids[pts[, 1] > b[1] & pts[, 1] < b[2] & pts[, 2] > b[3] & pts[, 2] < b[4]]) +
          if (cn == "bas-droite") 0 else 0.1          # à égalité, en bas à droite
      }, numeric(1))
      pos_legende <- coins[which.min(n_caches)]
    }
    if (pos_legende != "bas-droite")
      lg <- legende_grob(its, alt, pos = pos_legende, f = taille_legende * 1.03,
                         police = st$police, papier = st$papier, encre = st$encre,
                         ville = st$ville)
    p <- p + habillage(list(ggplot2::annotation_custom(
      lg, xmin = bb[["xmin"]], xmax = bb[["xmax"]], ymin = bb[["ymin"]], ymax = bb[["ymax"]])))
    zone_legende <- boite(pos_legende)
  }

  long_km <- if (is.numeric(echelle)) echelle else
    longueur_echelle(bb[["xmax"]] - bb[["xmin"]], taille_echelle * 0.8)
  echelle <- !isFALSE(echelle) && !identical(echelle, 0)
  echelle_a_droite <- !is.null(zone_legende) && identical(pos_legende, "bas-gauche")
  if (echelle || nord)
    p <- p + habillage(echelle_nord(bb, long_km, echelle = echelle, nord = nord,
                                    fond_echelle = fond_echelle,
                                    taille = taille_echelle * 0.8,   # 1 = taille par défaut
                                    # légende en haut à droite : le nord passe à gauche
                                    nord_gauche = legende && pos_legende == "haut-droite",
                                    # légende en bas à gauche : l'échelle passe à droite
                                    echelle_droite = echelle_a_droite,
                                    police = st$police, papier = st$papier,
                                    encre = if (isTRUE(st$ancien)) st$encre else "black"))

  # points hors des cartouches (échelle, légende), pour que leurs étiquettes
  # restent lisibles
  hors_cartouches <- function(v) {
    xy <- sf::st_coordinates(v)
    garde <- rep(TRUE, nrow(v))
    if (echelle) {
      d <- min(bb[["xmax"]] - bb[["xmin"]], bb[["ymax"]] - bb[["ymin"]])
      L <- long_km * 1000
      larg_e <- 0.04 * (bb[["xmax"]] - bb[["xmin"]]) + L + 0.12 * d * taille_echelle
      cote_e <- if (echelle_a_droite) xy[, 1] > bb[["xmax"]] - larg_e else
        xy[, 1] < bb[["xmin"]] + larg_e
      garde <- garde & !(cote_e &
                         xy[, 2] < bb[["ymin"]] + 0.04 * (bb[["ymax"]] - bb[["ymin"]]) +
                           0.12 * d * taille_echelle)
    }
    if (!is.null(zone_legende))
      garde <- garde & !(xy[, 1] > zone_legende[1] & xy[, 1] < zone_legende[2] &
                         xy[, 2] > zone_legende[3] & xy[, 2] < zone_legende[4])
    v[garde, ]
  }
  # Toutes les étiquettes (sommets, villes) sont rassemblées puis posées en
  # une seule couche : ggrepel n'écarte que les textes d'une même couche,
  # sinon un nom de sommet peut tomber sur un nom de ville.
  lab <- list()
  etiquettes <- function(p, df, police, taille, couleur, decalage) {
    if (nrow(df) == 0) return(p)
    if (is.null(df$taille)) df$taille <- taille
    if (is.null(df$coul)) df$coul <- couleur
    df$vj <- decalage
    lab[[length(lab) + 1]] <<- df[, c("nom", "X", "Y", "gras", "taille", "coul", "vj")]
    p
  }
  poser_etiquettes <- function(p, df) {
    if (requireNamespace("ggrepel", quietly = TRUE)) {
      p + ggrepel::geom_text_repel(
        data = df, ggplot2::aes(X, Y, label = nom, fontface = gras),
        size = df$taille, colour = df$coul,
        # halo clair autour des lettres (très fin sur les cartes anciennes)
        bg.colour = st$papier, bg.r = if (isTRUE(st$ancien)) 0.07 else 0.15,
        family = st$police,
        seed = 1, box.padding = 0.3, point.size = 1.6,
        # pas de trait de rappel sur les cartes anciennes
        min.segment.length = if (isTRUE(st$ancien)) Inf else 0.3,
        segment.colour = "grey40", segment.size = 0.25, max.overlaps = Inf,
        lineheight = 0.85, inherit.aes = FALSE)
    } else {
      df <- df[nzchar(df$nom), ]
      if (isTRUE(st$ancien)) {
        # cartes anciennes : texte nu, sans cartouche autour des noms
        p + ggplot2::geom_text(
          data = df, ggplot2::aes(X, Y, label = nom, fontface = gras),
          size = df$taille, colour = df$coul, family = st$police,
          vjust = df$vj, lineheight = 0.85, inherit.aes = FALSE)
      } else {
        p + ggplot2::geom_label(
          data = df, ggplot2::aes(X, Y, label = nom, fontface = gras),
          size = df$taille, colour = df$coul, fill = grDevices::adjustcolor(st$papier, 0.75),
          family = st$police,
          label.size = 0, label.padding = ggplot2::unit(0.08, "lines"),
          vjust = df$vj, lineheight = 0.85, inherit.aes = FALSE)
      }
    }
  }
  if (sommets && a_des(fond$sommets)) {
    v <- dans(fond$sommets)          # les sommets ne sont jamais écartés
    if (nrow(v) > 0) {
      xy <- sf::st_coordinates(v)
      alt <- format(v$altitude, big.mark = "\u202f", trim = TRUE)
      sd <- data.frame(nom = paste0(v$nom, "\n", alt, " m"), X = xy[, 1], Y = xy[, 2],
                       gras = "italic")
      p <- p + ggplot2::geom_point(data = sd, ggplot2::aes(X, Y), shape = 24,
                                   fill = st$encre, colour = st$papier, size = 2, stroke = 0.4,
                                   inherit.aes = FALSE)
      p <- etiquettes(p, sd, "italic", taille_villes * 0.85, st$encre, -0.3)
    }
  }
  if (villes && a_des(fond$villes)) {
    # toutes les villes sont dessinées : si l'une passe sous la légende, c'est
    # la taille réelle de l'image qui le dira (choisir alors pos_legende)
    v <- dans(fond$villes)
    if (nrow(v) > 0 && isTRUE(st$pointille)) {
      # Cassini : grandes villes en capitales (leur îlot rouge les marque),
      # bourgs et villages en petite église entourée de maisons
      xy <- sf::st_coordinates(v)
      gr <- grande_ville(v)
      vd <- data.frame(nom = ifelse(gr, toupper(v$nom), v$nom), X = xy[, 1], Y = xy[, 2],
                       gras = ifelse(gr, "bold", "plain"))
      if (any(gr) && !a_des(fond$urbain)) {
        # sans couche urbain : îlot rouge-brun dessiné autour du chef-lieu,
        # d'autant plus grand que la ville est peuplée (préfecture en plus grand)
        cote <- max(bb[["xmax"]] - bb[["xmin"]], bb[["ymax"]] - bb[["ymin"]])
        il <- ilots_villes(vd$X[gr], vd$Y[gr], v$population[gr],
                           categorie_ville(v$statut, nrow(v))[gr] == "pref", cote,
                           graine = v$nom[gr])
        p <- p + ggplot2::geom_polygon(data = il, ggplot2::aes(x, y, group = id),
                                       fill = st$ville_rouge, colour = st$encre,
                                       linewidth = 0.25, alpha = 0.92, inherit.aes = FALSE)
        rouges <- sf::st_sf(geometry = sf::st_sfc(lapply(split(il, il$id), function(d)
          sf::st_polygon(list(rbind(as.matrix(d[, c("x", "y")]), as.matrix(d[1, c("x", "y")]))))),
          crs = sf::st_crs(zone)))
      }
      fant_rouges <- NULL
      # les noms ne doivent pas tomber sur les villes rouge-brun : points sans
      # texte semés dans ces îlots, que ggrepel contourne
      if (!is.null(rouges) && nrow(rouges) > 0 && requireNamespace("ggrepel", quietly = TRUE)) {
        cote <- max(bb[["xmax"]] - bb[["xmin"]], bb[["ymax"]] - bb[["ymin"]])
        n_pts <- min(800, max(20, round(sum(as.numeric(sf::st_area(rouges))) / (cote / 120)^2)))
        pts <- tryCatch(avec_graine(1757, suppressWarnings(sf::st_coordinates(sf::st_sample(
          sf::st_union(sf::st_make_valid(rouges)), n_pts, type = "regular")))),
          error = function(e) NULL)
        if (!is.null(pts) && nrow(pts) > 0)
          fant_rouges <- data.frame(nom = "", X = pts[, 1], Y = pts[, 2], gras = "plain")
      }
      if (any(!gr)) {
        cote <- max(bb[["xmax"]] - bb[["xmin"]], bb[["ymax"]] - bb[["ymin"]])
        ic <- icones_eglise(vd$X[!gr], vd$Y[!gr], cote / 50 * taille_villes / 4)
        p <- p +
          ggplot2::geom_polygon(data = ic$poly, ggplot2::aes(x, y, group = id),
                                fill = st$papier, colour = st$encre, linewidth = 0.18,
                                inherit.aes = FALSE) +
          ggplot2::geom_segment(data = ic$traits, ggplot2::aes(x = x0, y = y0, xend = x1, yend = y1),
                                colour = st$encre, linewidth = 0.2, inherit.aes = FALSE)
        # noms des bourgs : ancrés au milieu de l'icône, que ggrepel contourne
        # grâce à des points sans texte posés sur toute sa surface
        s_ic <- cote / 50 * taille_villes / 4
        b <- vd[!gr, ]
        vd$Y[!gr] <- b$Y + 0.5 * s_ic
        grille <- expand.grid(dx = c(-0.55, -0.2, 0.2, 0.5), dy = c(0.1, 0.5, 0.95))
        fantomes <- data.frame(nom = "", X = rep(b$X, each = nrow(grille)) + grille$dx * s_ic,
                               Y = rep(b$Y, each = nrow(grille)) + grille$dy * s_ic,
                               gras = "plain")
        if (requireNamespace("ggrepel", quietly = TRUE)) vd <- rbind(vd, fantomes) else
          vd$Y[!gr] <- b$Y + 1.05 * s_ic          # sans ggrepel : nom au-dessus du clocher
      }
      # ajoutés après les icônes (sinon ils recevraient chacun une église)
      if (!is.null(fant_rouges)) vd <- rbind(vd, fant_rouges)
      p <- etiquettes(p, vd, "plain", taille_villes, st$encre, -0.45)
    } else if (nrow(v) > 0) {
      xy <- sf::st_coordinates(v)
      cat_v <- categorie_ville(v$statut, nrow(v))
      vd <- data.frame(nom = v$nom, X = xy[, 1], Y = xy[, 2],
                       gras = ifelse(v$rang <= 3 | cat_v == "pref", "bold", "plain"))
      # préfecture : carré plein ; sous-préfecture : rond plein ; autres : rond blanc
      a <- cat_v == "autre"
      if (any(a))
        p <- p + ggplot2::geom_point(data = vd[a, ], ggplot2::aes(X, Y), shape = 21,
                                     fill = st$papier, colour = st$ville, size = 1.6,
                                     stroke = 0.6, inherit.aes = FALSE)
      if (any(a) && isTRUE(st$pointille))     # « bourg » des cartes de Cassini
        p <- p + ggplot2::geom_point(data = vd[a, ], ggplot2::aes(X, Y), shape = 16,
                                     colour = st$ville, size = 0.45, inherit.aes = FALSE)
      if (any(cat_v == "spref"))
        p <- p + ggplot2::geom_point(data = vd[cat_v == "spref", ], ggplot2::aes(X, Y),
                                     shape = 21, fill = st$ville, colour = st$papier,
                                     size = 1.9, stroke = 0.4, inherit.aes = FALSE)
      if (any(cat_v == "pref"))
        p <- p + ggplot2::geom_point(data = vd[cat_v == "pref", ], ggplot2::aes(X, Y),
                                     shape = 22, fill = st$ville, colour = st$papier,
                                     size = 2.4, stroke = 0.4, inherit.aes = FALSE)
      # villes secondaires : un peu plus petites que les préfectures et les
      # plus grandes villes, mais d'une encre plus soutenue pour rester lisibles
      sec <- vd$gras != "bold"
      vd$taille <- ifelse(sec, taille_villes * 0.85, taille_villes)
      vd$coul <- ifelse(sec, encre_foncee(st$encre), st$encre)
      p <- etiquettes(p, vd, "plain", taille_villes, st$encre, -0.45)
    }
  }
  if (length(lab) > 0) p <- poser_etiquettes(p, do.call(rbind, lab))

  avancer(pb)
  # vieillissement de toute la carte, par-dessus tout le reste
  if ((st$vieillissement %||% 0) > 0) {
    tx <- texture_vieillissement(as.numeric((bb[["ymax"]] - bb[["ymin"]]) /
                                              (bb[["xmax"]] - bb[["xmin"]])),
                                 st$vieillissement, if (isTRUE(st$ancien)) st$papier else "#EDE1C4",
                                 pliures = isTRUE(pliures))
    p <- p + habillage(lapply(tx, function(m) ggplot2::annotation_raster(
      m, xmin = bb[["xmin"]], xmax = bb[["xmax"]], ymin = bb[["ymin"]],
      ymax = bb[["ymax"]], interpolate = TRUE)))
  }

  if (isTRUE(titre)) titre <- zone$nom[1]
  if (isFALSE(titre) || (is.character(titre) && !nzchar(titre[1]))) titre <- NULL
  # Limites aussi posées sur les échelles : si l'utilisateur ajoute ensuite
  # un geom_sf(), ggplot2 remplace notre coord_sf() par celui par défaut, et
  # ce sont alors ces échelles qui gardent exactement la même emprise.
  garder <- function(x, ...) x
  p <- p +
    ggplot2::scale_x_continuous(limits = bb[c("xmin", "xmax")], expand = c(0, 0),
                                oob = garder) +
    ggplot2::scale_y_continuous(limits = bb[c("ymin", "ymax")], expand = c(0, 0),
                                oob = garder)
  p <- p +
    ggplot2::coord_sf(crs = sf::st_crs(zone), xlim = bb[c("xmin", "xmax")],
                      ylim = bb[c("ymin", "ymax")], expand = FALSE, datum = NA) +
    ggplot2::labs(title = titre,
                  caption = if (isTRUE(source)) sources_ign(fond) else
                    if (is.character(source)) source else NULL) +
    ggplot2::theme_void(base_size = 10, base_family = st$police) +
    ggplot2::theme(panel.border = ggplot2::element_rect(fill = NA, colour = "grey30",
                                                        linewidth = 0.5),
                   plot.title = ggplot2::element_text(face = "bold", hjust = 0.5,
                                                      margin = ggplot2::margin(b = 4)),
                   plot.caption = ggplot2::element_text(size = 6.5, colour = "grey35",
                                                        hjust = 1,
                                                        margin = ggplot2::margin(t = 3)))
  if (isTRUE(st$ancien))
    # styles anciens : papier jusqu'au bord, double filet d'encre
    p <- p + ggplot2::theme(
      plot.background = ggplot2::element_rect(fill = st$papier, colour = st$encre,
                                              linewidth = 0.4),
      plot.margin = ggplot2::margin(7, 7, 5, 7),
      panel.border = ggplot2::element_rect(fill = NA, colour = st$encre, linewidth = 1.1),
      plot.title = ggplot2::element_text(face = "bold", hjust = 0.5, size = 14,
                                         colour = st$encre, margin = ggplot2::margin(b = 5)),
      plot.caption = ggplot2::element_text(size = 6.5, colour = st$encre, face = "italic",
                                           hjust = 1, margin = ggplot2::margin(t = 3)))
  # proportions et nom de la zone, gardés pour exporter_carte()
  p$fondcarto <- list(ratio = as.numeric((bb[["ymax"]] - bb[["ymin"]]) /
                                           (bb[["xmax"]] - bb[["xmin"]])),
                      nom = zone$nom[1], police = st$police,
                      repli = if (isTRUE(st$ancien)) "serif" else "")
  p <- remonter_habillage(p)
  # exporter = "png", "gpkg", c("png", "gpkg"), "figures/carte.pdf"...
  for (ex in exporter) {
    if (grepl("gpkg$", ex, ignore.case = TRUE)) {
      exporter_gpkg(fond, if (tolower(basename(ex)) == "gpkg")
        (if (dirname(ex) == ".") NULL else paste0(dirname(ex), "/")) else ex, style = style)
    } else exporter_carte(p, ex, largeur_cm = largeur_cm, dpi = dpi)
  }
  p
}

# --- Habillage toujours au-dessus ---------------------------------------------
# L'échelle, le nord et la légende sont des couches ggplot : une couche ajoutée
# ensuite (carte choroplèthe…) les recouvrirait. On les marque, et à chaque
# « + » sur une carte de plot_fond() on les replace à la fin de la pile.
habillage <- function(couches) {
  for (l in couches) if (is.environment(l)) l$fondcarto_habillage <- TRUE
  couches
}

remonter_habillage <- function(p) {
  hab <- vapply(p$layers, function(l) isTRUE(tryCatch(l$fondcarto_habillage,
                                                      error = function(e) NULL)),
                logical(1))
  if (any(hab)) p$layers <- c(p$layers[!hab], p$layers[hab])
  # chooseOpsMethod() (R >= 4.3) est nécessaire pour que notre « + » soit choisi
  if (getRversion() >= "4.3.0" && !inherits(p, "fondcarto_gg"))
    class(p) <- c("fondcarto_gg", class(p))
  p
}

#' @export
`+.fondcarto_gg` <- function(e1, e2) {
  if (missing(e2)) return(e1)
  if (!inherits(e1, "fondcarto_gg")) {          # e2 + e1 : rien de particulier
    class(e2) <- setdiff(class(e2), "fondcarto_gg")
    return(e1 + e2)
  }
  class(e1) <- setdiff(class(e1), "fondcarto_gg")
  remonter_habillage(e1 + e2)
}

# Windows : si la police d'un style n'est pas connue du périphérique
# graphique (panneau Plots hors AGG, RGui), Windows la remplace sans rien
# dire de grave ; on retire ces avertissements en rafale.
#' @export
print.fondcarto_gg <- function(x, ...) {
  # à l'écran : une seule image calculée avec ragg (rapide, avec la bonne
  # police), que le panneau Plots se contente ensuite de redimensionner
  if (apercu_ecran(x)) return(invisible(x))
  # le dessin d'une grande carte peut prendre quelques secondes
  if (interactive()) etape("Dessin de la carte")
  # police du style invisible pour ce périphérique (panneau Plots hors AGG,
  # RGui…) : on dessine avec la police de R, sans avertissements en rafale
  info <- tryCatch(x$fondcarto, error = function(e) NULL)
  pol <- info$police
  if (length(pol) == 1 && nzchar(pol) && !pol %in% c("serif", "sans", "mono") &&
      !police_visible(pol)) {
    x <- changer_police(x, pol, info$repli %||% "")
    if (is.null(.memo$conseil_police)) {
      .memo$conseil_police <- TRUE
      message(
        "Police \u00ab ", pol, " \u00bb remplac\u00e9e par celle de R dans ce panneau : ",
        "le p\u00e9riph\u00e9rique graphique ne voit pas les polices t\u00e9l\u00e9charg\u00e9es ",
        "par fondcarto. La carte est juste, seule la police change.\n",
        "Pour la voir \u00e0 l'\u00e9cran : Tools > Global Options > General > Graphics > ",
        "Backend : AGG, puis Session > Restart R.\n",
        "Les fichiers export\u00e9s (exporter_carte(), exporter = \"png\", ggsave()) ",
        "ont, eux, la bonne police.")
    }
  }
  sans_alerte_police(NextMethod())
  invisible(x)
}

# Panneau Plots de RStudio, fenêtre graphique de R : le périphérique redessine
# toute la carte (relief, milliers de hachures, d'arbres…) à chaque
# redimensionnement, ce qui est lent, voire fait planter RStudio sur un
# serveur partagé. On calcule une fois l'image à la taille de la fenêtre avec
# ragg, et on affiche cette image. options(fondcarto.apercu = FALSE) : dessin
# direct, comme avant. Les exports (ggsave, exporter_carte) ne sont pas
# concernés : ils dessinent sur leur propre périphérique.
apercu_ecran <- function(x, forcer = FALSE) {
  if (isTRUE(.memo$dans_apercu)) return(FALSE)
  if (!forcer && (!interactive() || isFALSE(getOption("fondcarto.apercu", TRUE))))
    return(FALSE)
  if (!requireNamespace("ragg", quietly = TRUE)) return(FALSE)
  if (!forcer && !names(grDevices::dev.cur()) %in% c("null device", "RStudioGD", "windows",
                                                     "X11cairo", "X11", "quartz"))
    return(FALSE)
  grid::grid.newpage()                         # ouvre la fenêtre si besoin
  ecran <- grDevices::dev.cur()
  taille <- grDevices::dev.size("in")
  if (any(!is.finite(taille)) || any(taille <= 0)) return(FALSE)
  # même rendu qu'un export de 16 cm de large (exporter_carte) : la légende,
  # les textes et l'échelle gardent les mêmes proportions par rapport à la
  # carte, quelle que soit la taille de la fenêtre. La carte occupe
  # min(largeur, hauteur / ratio) de la fenêtre ; on dessine à une taille
  # virtuelle où cela fait 16 cm, puis l'image est ramenée à la fenêtre.
  ratio <- tryCatch(x$fondcarto$ratio, error = function(e) NULL) %||% 1
  larg_carte <- min(taille[1], taille[2] / ratio)
  s <- max(0.3, min(5, (16 / 2.54) / larg_carte))
  # image à la résolution exacte de la fenêtre, pixel pour pixel : le
  # panneau Plots de RStudio (et le périphérique windows) réduit une image
  # trop grande sans lissage, d'où des textes en escalier (0.19.9 à 144 ppp,
  # pire en 0.19.10 à 240). Sans réduction, le lissage de ragg reste intact.
  dpi <- getOption("fondcarto.apercu_dpi")
  if (is.null(dpi)) {
    px <- tryCatch(grDevices::dev.size("px"), error = function(e) c(NA, NA))
    dpi <- px[1] / taille[1]
    if (!is.finite(dpi) || dpi < 50 || dpi > 600) dpi <- 96
  }
  res <- dpi / s
  id <- etape("Dessin de la carte")
  img <- tryCatch({
    cap <- ragg::agg_capture(width = taille[1] * s, height = taille[2] * s, units = "in",
                             res = res, background = "white")
    on.exit(if (grDevices::dev.cur() != ecran && names(grDevices::dev.cur()) == "agg_capture")
      grDevices::dev.off(), add = TRUE)
    .memo$dans_apercu <- TRUE
    on.exit(.memo$dans_apercu <- NULL, add = TRUE)
    print(x)                                   # dessin normal, sur ragg
    im <- cap(native = TRUE)
    grDevices::dev.off()
    im
  }, error = function(e) NULL)
  if (ecran %in% grDevices::dev.list()) grDevices::dev.set(ecran)
  if (is.null(img)) return(FALSE)
  grid::grid.raster(img, interpolate = TRUE)
  if (!is.null(id)) cli::cli_progress_done(id)
  TRUE
}

# Plans d'eau fusionnés : la BD TOPO découpe un fleuve ou un étang en
# nombreux morceaux, dont les limites internes se voyaient comme des traits
# en travers de l'eau. Une fois fusionnés, seul le contour extérieur reste.
# Gardé en mémoire (la fusion d'un grand territoire prend quelques secondes).
fusion_eau <- function(x) {
  if (is.null(x) || nrow(x) == 0) return(x)
  cle <- paste(c("eau", nrow(x), round(as.vector(sf::st_bbox(x)))), collapse = "_")
  if (!is.null(.memo[[cle]])) return(.memo[[cle]])
  g <- tryCatch(sf::st_union(sf::st_make_valid(sf::st_geometry(x))),
                error = function(e) NULL)
  res <- if (is.null(g)) x else sf::st_sf(geometry = g)
  .memo[[cle]] <- res
  res
}

# Cours d'eau sans leur partie dans les plans d'eau (fleuves larges, lacs) :
# l'eau est dessinée en surface, on ne doit pas voir l'axe du fleuve dedans
# marge : seules les parties d'eau plus larges que 2 x marge coupent les
# cours d'eau. Une rivière dont la surface est étroite à l'échelle de la
# carte (l'Orne à Caen sur un département) garde son trait, sinon elle
# disparaîtrait sous un ruban d'eau trop fin pour être vu.
hors_plans_eau <- function(x, surfaces, marge = 0) {
  if (is.null(x) || nrow(x) == 0 || is.null(surfaces) || nrow(surfaces) == 0) return(x)
  eau <- fusion_eau(surfaces)
  res <- tryCatch({
    eau <- suppressWarnings(sf::st_set_crs(sf::st_set_crs(eau, NA), sf::st_crs(x)))
    if (marge > 0) {
      eau <- suppressWarnings(sf::st_buffer(eau, -marge))
      eau <- eau[!sf::st_is_empty(eau), ]
      if (nrow(eau) == 0) return(x)
    }
    touche <- lengths(sf::st_intersects(x, eau)) > 0
    if (!any(touche)) return(x)
    y <- suppressWarnings(sf::st_difference(x[touche, ], sf::st_geometry(eau)))
    y <- y[!sf::st_is_empty(y), names(x)]
    rbind(x[!touche, ], y)
  }, error = function(e) x)
  res
}

sans_alerte_police <- function(expr) withCallingHandlers(expr, warning = function(w)
  if (grepl("police introuvable|font family not found|font family .* not found|font database",
            conditionMessage(w))) invokeRestart("muffleWarning"))

# La police téléchargée sera-t-elle visible du périphérique graphique ?
# Oui avec ragg (fichiers PNG d'exporter_carte, ggsave, panneau Plots en
# AGG) ; sinon seulement si elle est installée dans le système.
police_visible <- function(pol) {
  dev <- names(grDevices::dev.cur())
  if (grepl("^agg", dev)) return(TRUE)
  if (identical(Sys.getenv("RSTUDIO"), "1") && dev %in% c("null device", "RStudioGD") &&
      identical(getOption("RStudioGD.backend"), "ragg")) return(TRUE)
  if (grepl("pdf|postscript", dev, ignore.case = TRUE)) return(FALSE)
  if (!requireNamespace("systemfonts", quietly = TRUE)) return(FALSE)
  sys <- tryCatch(systemfonts::system_fonts()$family, error = function(e) character(0))
  pol %in% sys
}

# Copie de la carte avec une autre police (couches, thème, légende)
changer_police <- function(p, de, vers) {
  remplacer_grob <- function(g) {
    if (inherits(g, "gpar") || is.null(g)) return(g)
    if (!is.null(g$gp) && identical(g$gp$fontfamily, de)) g$gp$fontfamily <- vers
    if (inherits(g, "gList")) {
      for (i in seq_along(g)) g[[i]] <- remplacer_grob(g[[i]])
    } else if (inherits(g, "gTree") && length(g$children)) {
      for (i in seq_along(g$children)) g$children[[i]] <- remplacer_grob(g$children[[i]])
    }
    g
  }
  p$layers <- lapply(p$layers, function(l) {
    ap <- l$aes_params; gp <- l$geom_params
    a_changer <- identical(ap$family, de) ||
      (!is.null(gp$grob) && inherits(gp$grob, c("grob", "gList")))
    if (!a_changer) return(l)
    l2 <- ggplot2::ggproto(NULL, l)          # copie : la carte d'origine reste intacte
    if (identical(ap$family, de)) { ap$family <- vers; l2$aes_params <- ap }
    if (!is.null(gp$grob)) { gp$grob <- remplacer_grob(gp$grob); l2$geom_params <- gp }
    l2
  })
  p + ggplot2::theme(text = ggplot2::element_text(family = vers))
}

#' @export
plot.fondcarto_gg <- print.fondcarto_gg

choose_ops_fondcarto <- function(x, y, mx, my, cl, reverse) inherits(x, "fondcarto_gg")

#' Enregistrer une carte
#'
#' Enregistre une carte faite avec [plot_fond()] (éventuellement complétée de
#' vos couches) en PNG, PDF, SVG, JPG ou TIFF, avec une hauteur calculée
#' d'après les proportions de la carte : pas de bandes blanches.
#'
#' @param carte Une carte renvoyée par [plot_fond()].
#' @param fichier Un nom de fichier (`"carte.pdf"`), ou seulement un format
#'   (`"png"`) : le fichier s'appelle alors `carte_<zone>.png`.
#' @param largeur_cm Largeur en cm.
#' @param hauteur_cm Hauteur en cm ; par défaut, d'après les proportions de
#'   la carte (plus un peu de place pour le titre et une légende du bas).
#' @param dpi Résolution des formats image.
#' @return Invisiblement, le chemin du fichier.
#' @examples
#' \dontrun{
#' carte <- plot_fond(fond) + ggplot2::geom_sf(data = mes_points)
#' exporter_carte(carte, "png")
#' exporter_carte(carte, "figures/carte.pdf", largeur_cm = 12)
#' exporter_carte(carte, "figures/png")   # nom automatique dans figures/
#' }
#' @export
exporter_carte <- function(carte, fichier = "png", largeur_cm = 16, hauteur_cm = NULL,
                           dpi = 300) {
  formats <- c("png", "pdf", "svg", "jpg", "jpeg", "tiff")
  info <- carte$fondcarto %||% list(ratio = 1, nom = "carte")
  if (tolower(basename(fichier)) %in% formats) {
    # format seul ("png") ou dossier + format ("figures/png") : nom automatique
    nom <- gsub("-+", "_", gsub("[^a-z0-9]+", "-", tolower(normaliser_fichier(info$nom))))
    auto <- paste0("carte_", gsub("^_|_$", "", nom), ".", tolower(basename(fichier)))
    fichier <- if (dirname(fichier) == ".") auto else file.path(dirname(fichier), auto)
  }
  ext <- tolower(tools::file_ext(fichier))
  if (!ext %in% formats)
    stop("Format non reconnu : ", fichier, " (", paste(formats, collapse = ", "), ")",
         call. = FALSE)
  if (is.null(hauteur_cm)) {
    hauteur_cm <- largeur_cm * info$ratio
    if (!is.null(carte$labels$title)) hauteur_cm <- hauteur_cm + 0.8
    if (!is.null(carte$labels$caption)) hauteur_cm <- hauteur_cm + 0.4
    pos <- carte$theme$legend.position
    esth <- c("fill", "colour", "color", "size", "shape", "linewidth", "alpha", "linetype")
    a_legende <- any(vapply(carte$layers, function(l) any(names(l$mapping) %in% esth),
                            logical(1)))
    if (a_legende && (identical(pos, "bottom") || identical(pos, "top")))
      hauteur_cm <- hauteur_cm + 1.5
    if (a_legende && !(is.character(pos) && pos %in% c("bottom", "top", "none")))
      largeur_cm <- largeur_cm + 3   # place pour la légende à droite
  }
  dir.create(dirname(fichier), recursive = TRUE, showWarnings = FALSE)
  id <- etape(paste0("Enregistrement de ", basename(fichier), " (", round(largeur_cm, 1),
                     " cm, ", dpi, " dpi)"))
  ggplot2::ggsave(fichier, carte, width = largeur_cm, height = hauteur_cm, units = "cm",
                  dpi = dpi, bg = "white", limitsize = FALSE)
  if (!is.null(id)) cli::cli_progress_done(id)
  message("Carte enregistr\u00e9e : ", normalizePath(fichier))
  invisible(fichier)
}

# Nom de fichier sans accents
normaliser_fichier <- function(x) {
  x <- enc2utf8(as.character(x))
  chartr("\u00e0\u00e2\u00e4\u00e9\u00e8\u00ea\u00eb\u00ee\u00ef\u00f4\u00f6\u00f9\u00fb\u00fc\u00e7\u00c0\u00c9\u00c8\u00ce\u00d4",
         "aaaeeeeiioouuucAEEIO", x)
}

#' Carte en une ligne
#'
#' Raccourci pour `plot_fond(get_carto(zone, ...), style = style)`.
#'
#' @param zone Le territoire (voir [get_carto()]).
#' @param ... Arguments passés à [get_carto()] (`communes`, `eau`…).
#' @param style Style passé à [plot_fond()].
#' @return Un objet `ggplot`.
#' @examples
#' \dontrun{
#' carte_rapide(dep("Loire-Atlantique"), communes = TRUE)
#' }
#' @export
carte_rapide <- function(zone, ..., style = "couleur") {
  plot_fond(get_carto(zone, ...), style = style)
}

utils::globalVariables(c("X", "Y", "nom", "gras"))

#' Exporter les données d'un fond (GeoPackage pour QGIS)
#'
#' Enregistre toutes les couches vectorielles d'un fond (zone, communes,
#' cours d'eau, plans d'eau, glaciers, zones d'habitation, routes, villes,
#' sommets) dans un GeoPackage, une couche par élément, et le relief à côté
#' en GeoTIFF : `_mnt.tif` (altitudes en m) et `_relief.tif` (relief ombré en
#' couleurs RGB, prêt à servir de fond dans QGIS).
#'
#' @param fond Résultat de [get_carto()].
#' @param fichier Nom du GeoPackage. Par défaut `fond_<zone>.gpkg` dans le
#'   dossier de travail ; un dossier seul (`"donnees/"`) garde ce nom.
#' @param style,exag Pour `_relief.tif`, comme dans [plot_fond()].
#' @return Invisiblement, les chemins des fichiers écrits.
#' @examples
#' \dontrun{
#' fond <- get_carto(pnr("Chartreuse"), communes = TRUE, villes = TRUE)
#' exporter_gpkg(fond)                         # fond_parc_naturel_..._chartreuse.gpkg
#' exporter_gpkg(fond, "sig/chartreuse.gpkg")
#' }
#' @export
exporter_gpkg <- function(fond, fichier = NULL, style = "couleur", exag = "auto") {
  if (!inherits(fond, "fondcarto"))
    stop("fond doit venir de get_carto().", call. = FALSE)
  nom <- gsub("-+", "_", gsub("[^a-z0-9]+", "-", tolower(normaliser_fichier(fond$zone$nom[1]))))
  auto <- paste0("fond_", gsub("^_|_$", "", nom), ".gpkg")
  if (is.null(fichier)) fichier <- auto
  else if (grepl("/$", fichier) || dir.exists(fichier)) fichier <- file.path(fichier, auto)
  if (!grepl("\\.gpkg$", fichier, ignore.case = TRUE)) fichier <- paste0(fichier, ".gpkg")
  dir.create(dirname(fichier), recursive = TRUE, showWarnings = FALSE)
  if (file.exists(fichier)) unlink(fichier)
  couches <- c("zone", "communes", "iris", "eau_lignes", "eau_surfaces", "glaciers", "urbain",
               "routes", "villes", "sommets")
  ecrites <- character(0)
  emprise <- sf::st_sf(nom = "emprise", geometry = sf::st_as_sfc(fond$emprise))
  sf::st_write(emprise, fichier, layer = "emprise", quiet = TRUE)
  for (cl in couches) {
    x <- fond[[cl]]
    if (is.null(x) || nrow(x) == 0) next
    x <- x[, setdiff(names(x), attr(x, "sf_column")), drop = FALSE]   # attributs + géométrie
    sf::st_write(x, fichier, layer = cl, append = TRUE, quiet = TRUE)
    ecrites <- c(ecrites, cl)
  }
  fichiers <- fichier
  if (!is.null(fond$mnt)) {
    base <- sub("\\.gpkg$", "", fichier, ignore.case = TRUE)
    terra::writeRaster(fond$mnt, paste0(base, "_mnt.tif"), overwrite = TRUE,
                       gdal = c("COMPRESS=DEFLATE", "PREDICTOR=3"))
    terra::writeRaster(relief_rgb(fond, style = style, exag = exag), paste0(base, "_relief.tif"),
                       overwrite = TRUE, datatype = "INT1U", gdal = "COMPRESS=DEFLATE")
    fichiers <- c(fichiers, paste0(base, c("_mnt.tif", "_relief.tif")))
  }
  message("GeoPackage : ", normalizePath(fichier), "\n  couches : emprise, ",
          paste(ecrites, collapse = ", "),
          if (!is.null(fond$mnt)) "\n  + _mnt.tif (altitudes) et _relief.tif (relief ombr\u00e9 RGB)")
  invisible(fichiers)
}

# Catégorie d'une ville d'après le statut ADMIN EXPRESS : « pref »
# (préfecture, de région, capitale), « spref » (sous-préfecture), « autre »
categorie_ville <- function(statut, n_obj = length(statut)) {
  if (is.null(statut)) statut <- rep(NA_character_, n_obj)
  n <- normaliser(ifelse(is.na(statut), "", statut))
  ifelse(grepl("sousprefecture", n), "spref",
         ifelse(grepl("prefecture|capitale", n), "pref", "autre"))
}

#' Couleurs d'un style
#'
#' Les couleurs utilisées par un style de [plot_fond()], à modifier avec son
#' argument `couleurs`.
#' @param style Un nom de style (voir [styles_fond()]).
#' @return Une liste nommée de couleurs.
#' @examples
#' couleurs_style("couleur")$urbain
#' @export
couleurs_style <- function(style = "couleur") {
  style <- match.arg(style, names(.styles))
  st <- style_complet(.styles[[style]])
  st[setdiff(names(st), .non_couleurs)]
}

#' Mention des sources d'un fond de carte
#'
#' Le texte des sources des données utilisées par un fond, selon ses
#' couches : « Sources : IGN (RGE ALTI, BD TOPO, ADMIN EXPRESS), 2026 ».
#' [plot_fond()] et [tm_fond()] l'écrivent sous la carte (`source = TRUE`).
#' La licence ouverte Etalab 2.0 demande de citer la source.
#' @param fond Un objet renvoyé par [get_carto()].
#' @return Un texte.
#' @examples
#' \dontrun{
#' fond <- get_carto("Calvados", villes = 5)
#' sources_ign(fond)
#' }
#' @export
sources_ign <- function(fond) {
  a <- function(n) !is.null(fond[[n]]) && (inherits(fond[[n]], "SpatRaster") || nrow(fond[[n]]) > 0)
  ign <- c(if (a("mnt") || a("courbes")) "RGE ALTI",
           if (any(vapply(c("eau_lignes", "eau_surfaces", "glaciers", "urbain", "routes",
                            "sommets", "vegetation"), a, logical(1)))) "BD TOPO",
           if (a("iris")) "Contours IRIS",
           if (a("communes") || a("villes") ||
               isTRUE(fond$zone$type[1] %in% c("departement", "region", "commune")))
             "ADMIN EXPRESS")
  annee <- format(fond$infos$date %||% Sys.Date(), "%Y")
  txt <- paste0("Sources : IGN", if (length(ign)) paste0(" (", paste(ign, collapse = ", "), ")"),
                ", ", annee)
  if (isTRUE(fond$zone$type[1] %in% c("PNR", "parc national")))
    txt <- paste0(txt, " ; contours des parcs : PatriNat (OFB, MNHN)")
  txt
}

# encre un peu plus sombre (mélange avec du noir)
encre_foncee <- function(col, f = 0.35) {
  m <- grDevices::col2rgb(col) * (1 - f)
  grDevices::rgb(m[1, ], m[2, ], m[3, ], maxColorValue = 255)
}
