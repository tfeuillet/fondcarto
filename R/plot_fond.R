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
#' Douze styles, détaillés dans l'aide de [plot_carto()] (argument `style`) :
#'
#' | Famille | Styles |
#' |---|---|
#' | Modernes | `"couleur"`, `"publi"`, `"sobre"`, `"relief"`, `"suisse"`, `"vif"`, `"nuit"` |
#' | Anciens | `"ecole"`, `"cassini"`, `"panorama"`, `"vidal"`, `"etat_major"` |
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
    foret = "#8FA487", courbe = "#9A9A9A", police = "PT Sans"),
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
  # couleurs vives d'atlas : du vert franc des plaines au brun-rouge des
  # sommets, en dégradé continu, mer bleu vif
  vif = list(
    pal = c("#1E8C45", "#5DB548", "#B5D94A", "#F2E14B", "#F5A93A", "#E26A2C",
            "#B23A22", "#7A2318"),
    lum = c(0.45, 0.55), transparence = 0, na = "#6FB8E8",
    riv = "#1F6FC0", riv_principal = "#0E57A8", eau = "#4FA3E0",
    urbain = "#5E5450", route = "#B01E1E", commune = "grey35", contour = "black",
    foret = "#14632E", courbe = "#6B3A1E", police = "Fira Sans"),
  # carte de nuit : terres bleu nuit à peine ombrées, routes lumineuses
  # ambrées, eaux cyan, villes éclairées
  nuit = list(
    pal = c("#13233A", "#1A2E4A", "#22395A", "#2C456B"),
    lum = c(0.55, 0.6), transparence = 0, na = "#070F1C",
    riv = "#2FB8CC", riv_principal = "#5FE6F0", eau = "#1F8FA6",
    urbain = "#E8B04B", route = "#FFC857", commune = "#3A4E6B", contour = "#D9E4F2",
    foret = "#1C3A34", courbe = "#3A5577", papier = "#0B1626", encre = "#E6EEF7",
    ville = "#FFD98A", rail = "#9FB3C8", police = "Fira Sans", ancien = FALSE, sombre = TRUE,
    lueur = TRUE, halo = 0.1, couleur_graticule = "#2A4366"),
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
    urbain = "#C0685A", route = "#9A3B2C", commune = "#6E5A4A", contour = "#2B2118",
    foret = "#5E8F4E", courbe = "#7A5A3A", papier = "#F2E8CF", encre = "#1A130D",
    ville = "#8E1F25", police = "Old Standard TT", grain = 0.025, paliers = 0, vieillissement = 0.3,
    hachures = FALSE, lignes_eau = TRUE, arbres = FALSE, pointille = FALSE, ep_routes = 0.6,
    cadre = TRUE, type_echelle = "blocs", type_nord = "fine", cadre_legende = "encre",
    # noms en gras, encre foncée et halo à peine visible : lisibles sur les
    # aplats foncés
    halo = 0.04, villes_gras = TRUE, noms_mers = TRUE, couleur_mers = "#1D5A99",
    noms_massifs = TRUE),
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
    cours_eau = "rivieres", ville_rouge = "#B04A3C", ep_routes = 0.7,
    type_echelle = "ligne", type_nord = "rose", cadre_legende = "double",
    # IM FELL English n'a pas de gras : le gras passerait à une autre police
    sans_gras = TRUE),
  # vue panoramique des cartes en relief américaines du début du XXe siècle :
  # vallées vertes, versants ocre et rouille, ombres rouge sombre, lacs turquoise
  panorama = list(
    pal = c("#8A9B74", "#A3A479", "#BE9C70", "#C4825E", "#B5694C", "#A3563F", "#D2BFAC"),
    lum = c(0.46, 0.62), transparence = 0, na = "#6FAAB0",
    riv = "#4E96A2", riv_principal = "#3F8794", eau = "#62A9B2",
    urbain = "#9C7B6B", route = "#7A4A35", commune = "#7D6A58", contour = "#3B2A1A",
    foret = "#5F8456", courbe = "#7A4A35", papier = "#E8DCC0", encre = "#1E140C",
    ville = "#1E140C", teinte_ombre = "#4A1E22", police = "Crimson Text", grain = 0.018, vieillissement = 0.3,
    paliers = 0, hachures = FALSE, lignes_eau = FALSE, arbres = FALSE, pointille = FALSE,
    # dernière teinte (claire) réservée aux montagnes de plus de 1500 m : pas
    # de blanc « neige » sur les collines de Normandie
    cime = 1500, ep_routes = 0.6, cadre = TRUE, type_echelle = "ligne", type_nord = "rose",
    # pas de halo : lettres pleines, au trait renforcé (gras), lisibles sur
    # les ombres
    cadre_legende = "double", halo = 0, villes_gras = TRUE, noms_forts = TRUE),
  # carte murale de Paul Vidal de la Blache (Armand Colin, 1890-1960) : trois
  # aplats francs (vert < 200 m, bistre clair, bistre foncé > 500 m), mer
  # bleu pâle unie, fleuves bleus épais et leurs noms en grandes capitales noires,
  # villes en points noirs, lettres bâton sans halo
  vidal = list(
    bornes = c(0, 200, 500),
    # deux teintes de plus pour la montagne (bornes 1000 et 2000 m)
    pal = c("#45A85E", "#F3DFCB", "#E9967A", "#C7735A", "#9C5643"),
    lum = c(0.86, 0.18), transparence = 0, na = "#D3E8F3",
    riv = "#2E6DB4", riv_principal = "#1F5DA8", eau = "#9CC8E6",
    urbain = "#8C8C8C", route = "#8E3B2C", commune = "#555555", contour = "#111111",
    foret = "#2F7D45", courbe = "#7A5A3A", papier = "#F6F3EA", encre = "#111111",
    ville = "#111111", rail = "#111111", police = "Patrick Hand", grain = 0.01,
    paliers = 0, vieillissement = 0.15,
    hachures = FALSE, lignes_eau = FALSE, arbres = FALSE, pointille = FALSE,
    cours_eau = "rivieres", ep_riv = 1.7, ep_routes = 0.5, halo = 0,
    noms_fleuves = TRUE, villes_points = TRUE, taille_villes = 4.8,
    legende_classes = TRUE, bornes_auto = TRUE, lissage = 0.006, cadre = TRUE, type_echelle = "blocs", type_nord = "fine",
    cadre_legende = "encre", titre_legende = "L\u00e9gende", graticule = TRUE,
    couleur_graticule = "#3D7CC0", noms_mers = TRUE, noms_massifs = TRUE,
    # ni forêts ni taches urbaines sur les cartes murales : villes en points
    forets = FALSE, bati = FALSE, repli = "sans"),
  # carte d'état-major (XIXe siècle, version coloriée) : relief en hachures
  # noires sur papier clair, bois verts, routes en double trait noir, bâti rose
  etat_major = list(
    pal = c("#F3EEDF", "#EFE8D6"),
    lum = c(0.8, 0.22), transparence = 0, na = "#DCE6E4",
    riv = "#3E7FB8", riv_principal = "#2C6BA6", eau = "#A9C9DE",
    urbain = "#E4A6A0", route = "#111111", commune = "#7A6A5A", contour = "#1E1E1E",
    foret = "#9DBF7A", courbe = "#6B5A48", papier = "#F3EEDF", encre = "#0D0D0D",
    ville = "#0D0D0D", rail = "#1E1E1E", police = "Old Standard TT", grain = 0.02,
    paliers = 0, vieillissement = 0.35,
    hachures = TRUE, lignes_eau = FALSE, arbres = FALSE, pointille = FALSE,
    cours_eau = "rivieres", ep_routes = 0.8, halo = 0.03,
    # comme sur la vraie carte : noms noirs et gras, routes en deux traits
    # noirs parallèles à fond blanc
    villes_gras = TRUE, routes_doubles = TRUE, taille_villes = 4.4,
    type_echelle = "ligne", type_nord = "fine", cadre_legende = "double")
)

# réglages qui ne sont pas des couleurs, et valeurs par défaut des styles
# « modernes »
.non_couleurs <- c("lum", "transparence", "police", "grain", "paliers", "hachures",
                   "lignes_eau", "arbres", "pointille", "ancien", "bornes", "cours_eau",
                   "vieillissement", "cime", "ep_riv", "ep_routes", "halo", "noms_fleuves", "couleur_fleuves",
                   "villes_points", "lty_contour", "legende_classes", "lissage", "noms_massifs", "noms_forts", "ep_communes", "cadre", "cadre_legende", "titre_legende", "graticule", "noms_mers", "bornes_auto", "sombre", "lueur", "forets", "bati", "repli", "taille_villes", "villes_gras", "sans_gras", "routes_doubles",
                   "type_echelle", "type_nord")
style_complet <- function(st) {
  defaut <- list(papier = "white", encre = "grey10", ville = st$encre %||% "grey10",
                 police = "", grain = 0, paliers = 0, hachures = FALSE,
                 lignes_eau = FALSE, arbres = FALSE, pointille = FALSE,
                 vieillissement = 0, ancien = !is.null(st$papier),
                 ep_riv = 1, ep_routes = 1, lty_contour = "solid", cadre = FALSE,
                 type_echelle = "barre", type_nord = "fleche", cadre_legende = "gris")
  for (n in names(defaut)) if (is.null(st[[n]])) st[[n]] <- defaut[[n]]
  if (is.null(st$rail)) st$rail <- if (isTRUE(st$ancien)) st$encre else "#3A3A3A"
  if (is.null(st$departement)) st$departement <- st$contour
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
#' au nord) utilisé par [plot_carto()]. Utile pour faire son propre rendu avec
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
  if ((st$lissage %||% 0) > 0) {
    # relief généralisé (cartes murales) : moyenne sur une maille plus
    # grossière puis retour à la grille d'origine, mer et trous inchangés
    fa <- max(2, round(max(terra::ncol(mnt), terra::nrow(mnt)) * st$lissage))
    gros <- terra::aggregate(mnt, fact = fa, fun = "mean", na.rm = TRUE)
    lisse <- terra::resample(gros, mnt, method = "cubicspline")
    lisse[is.na(mnt)] <- NA
    mnt <- terra::cover(lisse, mnt)
  }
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
                         echelle_droite = FALSE, police = "", papier = "white", encre = "black",
                         type_echelle = "barre", type_nord = "fleche") {
  dx <- bb[["xmax"]] - bb[["xmin"]]; dy <- bb[["ymax"]] - bb[["ymin"]]
  d  <- min(dx, dy)
  out <- list()
  ann <- function(...) ggplot2::annotate(...)
  if (echelle) {
    # barre d'échelle en bas à gauche (à droite si la légende y est), sur
    # un cartouche blanc
    h <- 0.016 * d * taille; L <- long_km * 1000
    deb <- debord_echelle(long_km, taille, dx)
    x0 <- if (echelle_droite) bb[["xmax"]] - 0.04 * dx - L - deb else
      bb[["xmin"]] + 0.04 * dx
    y0 <- bb[["ymin"]] + 0.04 * dy
    if (fond_echelle)
      out <- c(out, list(ann(
        "rect", xmin = x0 - 3 * taille * dx / 160, xmax = x0 + L + deb,
        ymin = y0 - 0.025 * d * taille, ymax = y0 + 4.6 * h,
        fill = papier, alpha = 0.85,
        colour = if (type_echelle == "barre") "grey60" else encre,
        linewidth = if (type_echelle == "barre") 0.2 else 0.25)))
    lab_km <- paste(format(long_km), "km")
    out <- c(out, switch(type_echelle,
      # cartes murales : barre divisée en blocs alternés, demi-blocs au début
      blocs = {
        bx <- c(0, 0.125, 0.25, 0.5, 0.75, 1) * L
        list(ann("rect", xmin = x0 + bx[-6], xmax = x0 + bx[-1], ymin = y0, ymax = y0 + 0.8 * h,
                 fill = rep(c(encre, papier), 3)[1:5], colour = encre, linewidth = 0.3),
             ann("text", x = x0 + c(0, L / 2, L), y = y0 + 2.6 * h,
                 label = c("0", format(long_km / 2), lab_km), size = 3 * taille,
                 hjust = c(0.5, 0.5, 0.35), family = police, colour = encre))
      },
      # gravure : ligne fine graduée, chiffres en italique
      ligne = {
        tk <- seq(0, L, length.out = 6)
        list(ann("segment", x = x0, xend = x0 + L, y = y0 + 0.4 * h, yend = y0 + 0.4 * h,
                 colour = encre, linewidth = 0.45),
             ann("segment", x = x0 + tk, xend = x0 + tk, y = y0 + 0.4 * h,
                 yend = y0 + 0.4 * h + ifelse(seq_along(tk) %in% c(1, 6), 0.9, 0.5) * h,
                 colour = encre, linewidth = 0.35),
             ann("text", x = x0 + c(0, L), y = y0 + 2.6 * h, label = c("0", lab_km),
                 size = 3 * taille, fontface = "italic", hjust = c(0.5, 0.35),
                 family = police, colour = encre))
      },
      list(ann("rect", xmin = x0 + c(0, L / 2), xmax = x0 + c(L / 2, L),
               ymin = y0, ymax = y0 + h, fill = c(encre, papier),
               colour = encre, linewidth = 0.3),
           ann("text", x = x0 + c(0, L), y = y0 + 2.9 * h,
               label = c("0", lab_km), size = 3.2 * taille, fontface = "bold",
               hjust = c(0.5, 0.35), family = police, colour = encre))))
  }
  if (nord) {
    fl <- 0.05 * d
    fx <- if (nord_gauche) bb[["xmin"]] + 0.05 * dx else bb[["xmax"]] - 0.05 * dx
    fy <- bb[["ymax"]] - 0.05 * dy - 1.4 * fl
    out <- c(out, switch(type_nord,
      # rose des vents fine : quatre grandes pointes, quatre petites, chaque
      # pointe moitié encre, moitié papier, comme sur les cartes gravées
      rose = {
        r <- 0.5 * fl; cy <- fy + 0.5 * fl
        pointe <- function(a, long, larg, id) {
          ux <- cos(a); uy <- sin(a); vx <- -uy; vy <- ux
          rbind(data.frame(x = fx + c(0, long * ux, larg * vx), y = cy + c(0, long * uy, larg * vy),
                           id = paste0(id, "a"), f = "encre"),
                data.frame(x = fx + c(0, long * ux, -larg * vx), y = cy + c(0, long * uy, -larg * vy),
                           id = paste0(id, "b"), f = "papier"))
        }
        pts <- rbind(
          do.call(rbind, lapply(0:3, function(i) pointe(pi / 4 + i * pi / 2, 0.55 * r, 0.12 * r, paste0("p", i)))),
          do.call(rbind, lapply(0:3, function(i) pointe(pi / 2 + i * pi / 2, r, 0.18 * r, paste0("g", i)))))
        list(ann("path", x = fx + 0.3 * r * cos(seq(0, 2 * pi, length.out = 60)),
                 y = cy + 0.3 * r * sin(seq(0, 2 * pi, length.out = 60)),
                 colour = encre, linewidth = 0.25),
             # deux couches à couleur fixe : aucune échelle de remplissage
             # ajoutée, qui gênerait les cartes choroplèthes de l'utilisateur
             ggplot2::geom_polygon(data = pts[pts$f == "encre", ], ggplot2::aes(x, y, group = id),
                                   fill = encre, colour = encre, linewidth = 0.2,
                                   inherit.aes = FALSE),
             ggplot2::geom_polygon(data = pts[pts$f == "papier", ], ggplot2::aes(x, y, group = id),
                                   fill = papier, colour = encre, linewidth = 0.2,
                                   inherit.aes = FALSE),
             ann("text", x = fx, y = cy + r * 1.3, label = "N", size = 3.2,
                 fontface = "italic", family = police, colour = encre))
      },
      # flèche fine : un trait, une demi-pointe pleine, un N
      fine = list(
        ann("segment", x = fx, xend = fx, y = fy, yend = fy + fl, colour = encre,
            linewidth = 0.4),
        ann("polygon", x = fx + c(0, 0, -0.22) * fl, y = fy + c(1, 0.55, 0.55) * fl,
            fill = encre, colour = encre, linewidth = 0.2),
        ann("polygon", x = fx + c(0, 0, 0.22) * fl, y = fy + c(1, 0.55, 0.55) * fl,
            fill = papier, colour = encre, linewidth = 0.2),
        ann("text", x = fx, y = fy + fl * 1.3, label = "N", fontface = "bold", size = 3.2,
            family = police, colour = encre)),
      list(
        ann("polygon", x = fx + c(-0.35, 0, 0.35, 0) * fl * 0.6,
            y = fy + c(0, fl, 0, 0.3 * fl), fill = encre, colour = papier, linewidth = 0.3),
        ann("text", x = fx, y = fy + fl * 1.3, label = "N", fontface = "bold", size = 3.4,
            family = police, colour = encre))))
  }
  out
}

# Cadre gradué : une bande de segments alternés encre / papier le long des
# bords, un segment par intervalle rond de longitude (en haut et en bas) ou
# de latitude (à gauche et à droite), comme sur les cartes imprimées
cadre_gradue <- function(bb, encre = "black", papier = "white", largeur = 0.009) {
  dx <- bb[["xmax"]] - bb[["xmin"]]; dy <- bb[["ymax"]] - bb[["ymin"]]
  w <- largeur * min(dx, dy)
  crs <- sf::st_crs(bb)
  if (is.na(crs)) return(list())
  t <- seq(0, 1, length.out = 400)
  bords <- list(
    bas = cbind(bb[["xmin"]] + t * dx, bb[["ymin"]]),
    haut = cbind(bb[["xmin"]] + t * dx, bb[["ymax"]]),
    gauche = cbind(bb[["xmin"]], bb[["ymin"]] + t * dy),
    droite = cbind(bb[["xmax"]], bb[["ymin"]] + t * dy))
  ll <- lapply(bords, function(m) tryCatch(sf::sf_project(crs$wkt, "EPSG:4326", m),
                                          error = function(e) NULL))
  if (any(vapply(ll, is.null, logical(1)))) return(list())
  pas_possibles <- c(5, 2, 1, 1 / 2, 1 / 3, 1 / 4, 1 / 6, 1 / 12, 1 / 20, 1 / 30, 1 / 60)
  etendue <- diff(range(ll$bas[, 1]))
  pas <- pas_possibles[which(etendue / pas_possibles >= 5)[1]]
  if (is.na(pas)) pas <- 1 / 60
  rects <- list()
  for (b in names(bords)) {
    v <- ll[[b]][, if (b %in% c("bas", "haut")) 1 else 2]
    if (any(!is.finite(v))) next
    k <- seq(ceiling(min(v) / pas), floor(max(v) / pas))
    tc <- if (length(k)) stats::approx(v, t, k * pas, ties = mean)$y else numeric(0)
    tb <- sort(unique(c(0, tc, 1)))
    milieu <- stats::approx(t, v, (tb[-1] + tb[-length(tb)]) / 2, ties = mean)$y
    noir <- floor(milieu / pas) %% 2 == 0
    if (b %in% c("bas", "haut")) {
      y0 <- if (b == "bas") bb[["ymin"]] else bb[["ymax"]] - w
      rects[[b]] <- data.frame(xmin = bb[["xmin"]] + tb[-length(tb)] * dx,
                               xmax = bb[["xmin"]] + tb[-1] * dx,
                               ymin = y0, ymax = y0 + w, noir = noir)
    } else {
      x0 <- if (b == "gauche") bb[["xmin"]] else bb[["xmax"]] - w
      rects[[b]] <- data.frame(xmin = x0, xmax = x0 + w,
                               ymin = bb[["ymin"]] + tb[-length(tb)] * dy,
                               ymax = bb[["ymin"]] + tb[-1] * dy, noir = noir)
    }
  }
  r <- do.call(rbind, rects)
  if (is.null(r)) return(list())
  list(ggplot2::annotate("rect", xmin = r$xmin, xmax = r$xmax, ymin = r$ymin, ymax = r$ymax,
                         fill = ifelse(r$noir, encre, papier), colour = NA),
       ggplot2::annotate("rect", xmin = bb[["xmin"]] + w, xmax = bb[["xmax"]] - w,
                         ymin = bb[["ymin"]] + w, ymax = bb[["ymax"]] - w,
                         fill = NA, colour = encre, linewidth = 0.25))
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
                         ville = "grey10", cadre = "gris", titre = NULL) {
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
  H_titre <- if (!is.null(titre)) 1.6 * taille else 0
  H <- 12 * f + n * 1.25 * taille + H_alt + H_titre
  just <- switch(pos, "bas-droite" = c(1, 0), "bas-gauche" = c(0, 0),
                 "haut-droite" = c(1, 1), "haut-gauche" = c(0, 1))
  vp <- grid::viewport(x = grid::unit(just[1], "npc") + pt(if (just[1] == 1) -6 else 6),
                       y = grid::unit(just[2], "npc") + pt(if (just[2] == 1) -6 else 6),
                       width = grid::unit(W, "points"), height = grid::unit(H, "points"),
                       just = just)
  # cartouche selon le style : filet gris (modernes), filet d'encre (cartes
  # murales), double filet d'encre (cartes gravées)
  enf <- list(grid::rectGrob(gp = grid::gpar(
    fill = grDevices::adjustcolor(papier, if (cadre == "gris") 0.88 else 0.94),
    col = if (cadre == "gris") "grey60" else encre,
    lwd = (if (cadre == "gris") 0.5 else if (cadre == "double") 1.1 else 0.8) * f)))
  if (cadre == "double")
    enf <- c(enf, list(grid::rectGrob(width = grid::unit(1, "npc") - pt(5),
                                      height = grid::unit(1, "npc") - pt(5),
                                      gp = grid::gpar(fill = NA, col = encre, lwd = 0.35 * f))))
  if (!is.null(titre))
    enf <- c(enf, list(grid::textGrob(titre, grid::unit(0.5, "npc"),
                                      grid::unit(H - 5 * f - 0.7 * taille, "points"),
                                      gp = grid::gpar(fontsize = taille * 1.15, fontface = "bold",
                                                      col = encre, fontfamily = police))))
  for (k in seq_len(n)) {
    it <- items[[k]]
    y <- grid::unit(H - 6 * f - H_titre - (k - 0.5) * 1.25 * taille, "points")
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
      rond_plein = grid::pointsGrob(pt(21), y, pch = 21, size = pt(it$taille %||% 5.5),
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
      voie_ferree = if (isTRUE(it$ancien)) grid::gTree(children = grid::gList(
        grid::segmentsGrob(xs[1], y, xs[2], y, gp = grid::gpar(col = it$col, lwd = lw(0.3))),
        grid::segmentsGrob(pt(seq(13, 29, by = 4)), y - pt(2.2), pt(seq(13, 29, by = 4)),
                           y + pt(2.2), gp = grid::gpar(col = it$col, lwd = lw(0.25))))) else
        grid::gTree(children = grid::gList(
          grid::segmentsGrob(xs[1], y, xs[2], y, gp = grid::gpar(col = it$col, lwd = lw(0.6))),
          grid::segmentsGrob(xs[1], y, xs[2], y, gp = grid::gpar(col = "white", lwd = lw(0.3),
                                                                 lty = "22")))),
      route_double = grid::gTree(children = grid::gList(
        grid::segmentsGrob(xs[1], y, xs[2], y, gp = grid::gpar(col = it$col, lwd = lw(0.9))),
        grid::segmentsGrob(xs[1], y, xs[2], y, gp = grid::gpar(col = papier, lwd = lw(0.5))))),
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
#' `plot_carto(fond) + geom_sf(data = mes_points)`.
#'
#' Chaque élément de la carte a un seul argument, qui accepte `TRUE`/`FALSE`
#' (l'afficher ou non), souvent une couleur, ou une `list()` de réglages :
#' `titre = list("L'Aveyron", taille = 1.5, pos = "dedans")`.
#'
#' @param fond Un objet renvoyé par [get_carto()].
#' @param style Nom du style (liste : [styles_fond()]).
#'
#'   **Modernes**
#'   - `"couleur"` (par défaut) : teintes d'altitude et ombrage.
#'   - `"publi"` : style atlas, crème et sépia, discret sous vos données.
#'   - `"sobre"` : gris neutre légèrement ombré.
#'   - `"relief"` : ombrage seul, contrasté.
#'   - `"suisse"` : relief à la manière d'Imhof, lumières chaudes et ombres
#'     bleutées.
#'   - `"vif"` : couleurs vives d'atlas, du vert franc des plaines au
#'     brun-rouge des sommets, mer bleu vif.
#'   - `"nuit"` : bleu nuit, routes lumineuses, eaux cyan (plus beau avec
#'     `routes = TRUE` et `urbain = TRUE`).
#'
#'   **Anciens**
#'   - `"ecole"` : carte murale d'école des années 1950, teintes en paliers,
#'     lignes d'eau le long des côtes.
#'   - `"cassini"` : XVIIIe siècle, relief en hachures, papier vieilli,
#'     forêts en petits arbres, villes rouge-brun (plus beau avec
#'     `vegetation = TRUE` et `urbain = TRUE` dans [get_carto()]).
#'   - `"panorama"` : carte en relief du début du XXe siècle, vallées vertes,
#'     versants ocre et rouille ; fait pour la montagne.
#'   - `"vidal"` : carte murale de Vidal de la Blache, aplats vert et bistre
#'     (bornes adaptées au territoire), fleuves épais et leurs noms en
#'     capitales, villes en points noirs.
#'   - `"etat_major"` : XIXe siècle, hachures noires, bois verts, bâti rose,
#'     routes en deux traits noirs parallèles, noms noirs et gras.
#' @param couleurs Pour modifier le style choisi : une liste de couleurs qui
#'   remplacent celles du style, par exemple `list(urbain = "#E8A87C",
#'   route = "black")`. Éléments : `urbain`, `route`, `riv` (cours d'eau),
#'   `riv_principal`, `eau` (plans d'eau), `foret`, `courbe`, `commune`,
#'   `contour` (limite de la zone), `departement`, `rail` (voies ferrées),
#'   `na` (mer et hors MNT), `pal` (palette des altitudes, plusieurs
#'   couleurs). Voir [couleurs_style()].
#' @param police Police de tous les textes, à la place de celle du style :
#'   une police installée sur l'ordinateur, ou l'une de celles que
#'   `fondcarto` télécharge (`"Kalam"`, écriture à la main ;
#'   `"Cabin Condensed"` ; `"Patrick Hand"` ; `"PT Sans Narrow"`,
#'   `"IM FELL English"`…).
#' @param relief Réglages de l'image du relief, en `list()` :
#'   - `exag` : exagération verticale de l'ombrage, `"auto"` (par défaut,
#'     plus forte pour les reliefs doux) ou un nombre (1 = aucune) ;
#'   - `transparence` : éclaircit tout le fond (0 = couleurs pleines,
#'     0.6 = très pâle ; par défaut, celle du style) ;
#'   - `px_max` : taille maximale de l'image en pixels sur le plus grand
#'     côté (1500 par défaut ; `NULL` garde toute la résolution du MNT).
#'
#'   Exemple : `relief = list(exag = 2, transparence = 0.3)`.
#' @param cours_eau Cours d'eau dessinés : `"tous"` (par défaut),
#'   `"rivieres"` (sans les ruisseaux) ou `"principaux"`. Le style
#'   `"cassini"` ne garde par défaut que les rivières. Avec une `list()`,
#'   `taille_noms` agrandit (> 1) ou réduit (< 1) les noms des cours d'eau :
#'   `cours_eau = list("tous", taille_noms = 1.3)`.
#' @param masque Hors de la zone : `"voile"` (légèrement blanchi),
#'   `"blanc"` (rien n'est dessiné hors de la zone) ou `"aucun"`.
#' @param contour Dessiner le contour de la zone (`TRUE`/`FALSE`), ou sa
#'   couleur : `contour = "red"`.
#' @param communes Limites communales (si `get_carto(communes = TRUE)`) :
#'   `TRUE` (par défaut), `FALSE`, une couleur (`communes = "darkred"`) ou
#'   `list(couleur = "darkred", epaisseur = 2)` (épaisseur : facteur, 1 par
#'   défaut).
#' @param noms Les noms à écrire, parmi `"villes"`, `"sommets"`, `"mers"`
#'   (mers et golfes, au large), `"massifs"` (grands ensembles du relief et
#'   « pays », comme sur les cartes de Vidal de la Blache : « Massif Central »,
#'   « Lévézou », « Pays d'Auge »…, choisis selon l'échelle) et
#'   `"rivieres"` (noms des principaux cours d'eau, en capitales espacées le
#'   long du cours). Par défaut (`NULL`), ceux du style : massifs, mers et
#'   rivières pour `"vidal"`, massifs et mers pour `"ecole"`. `noms = FALSE`
#'   n'écrit aucun nom. Exemple : `noms = c("villes", "rivieres")`.
#' @param villes Réglages des villes choisies par `get_carto(villes = ...)` :
#'   `TRUE`/`FALSE`, la couleur de leurs noms (`villes = "navy"`), ou
#'   `list(couleur = "navy", taille = 4.5)` (taille du texte, 4 par
#'   défaut, 4,8 en `"vidal"`). Utilise \pkg{ggrepel} s'il est installé.
#' @param sommets Afficher les sommets (`TRUE` par défaut) ou les cacher
#'   (`FALSE`). Chaque sommet est dessiné par un petit triangle, avec son nom
#'   et son altitude. Le nombre de sommets se choisit au téléchargement, dans
#'   [get_carto()] : `get_carto("Isère", sommets = 10)` garde les 10 plus
#'   hauts (5 par défaut). Ici, on peut seulement les montrer ou non.
#' @param titre Titre de la carte : un texte, `TRUE` (nom de la zone),
#'   `NULL`/`FALSE` (aucun), ou une `list()` :
#'   `list("L'Aveyron", taille = 1.5, couleur = "grey20", pos = "dedans")`.
#'   `taille` : 1 = 12 points (14 sur les styles anciens) ; `pos` :
#'   `"dehors"` (par défaut, au-dessus de la carte) ou `"dedans"` (dans le
#'   cadre, sur un cartouche ; les noms s'en écartent) ; `couleur` : par
#'   défaut l'encre du style.
#' @param legende Légende (couches présentes et altitudes) : `TRUE`/`FALSE`,
#'   ou `list(pos = "haut-gauche", taille = 0.9)`. `pos` : `"auto"` (le coin
#'   qui cache le moins de sommets et de villes), `"bas-droite"`,
#'   `"bas-gauche"`, `"haut-droite"` ou `"haut-gauche"` ; `taille` agrandit
#'   (> 1) ou réduit (< 1) toute la légende.
#' @param echelle Barre d'échelle : `TRUE` (longueur ronde choisie selon la
#'   carte), `FALSE`, une longueur en km (`echelle = 10`), ou
#'   `list(km = 10, taille = 1.2, fond = FALSE)` (`taille` agrandit toute
#'   la barre ; `fond` : cartouche blanc dessous, `TRUE` par défaut).
#' @param nord Flèche du nord.
#' @param cadre Cadre gradué autour de la carte (bande de segments noirs et
#'   blancs aux degrés ou minutes ronds). Par défaut (`NULL`), celui du
#'   style : oui pour `"ecole"`, `"panorama"` et `"vidal"`.
#' @param graticule Parallèles et méridiens en traits fins. Par défaut
#'   (`NULL`), celui du style (oui pour `"vidal"`). Une couleur l'active
#'   dans cette couleur : `graticule = "grey30"`.
#' @param source Mention des sources sous la carte (IGN : RGE ALTI, BD
#'   TOPO…, demandée par la licence ouverte Etalab) : `TRUE` par défaut,
#'   `FALSE`, ou un texte de votre choix. Voir [sources_ign()].
#' @param vieillissement Papier vieilli sur toute la carte : un nombre de 0
#'   (aucun) à 3 (au maximum ; 1 = réglage du style `"cassini"`), ou
#'   `list(1, pliures = TRUE)` pour ajouter les traces d'une carte pliée.
#'   Par défaut (`NULL`), celui du style.
#' @param exporter Pour enregistrer la carte en même temps : un format
#'   (`"png"`, `"pdf"`, `"svg"`, `"jpg"`, `"tiff"`), un nom de fichier
#'   (`"figures/calvados.pdf"`), `"gpkg"` (les données pour QGIS, voir
#'   [exporter_gpkg()]), plusieurs à la fois (`c("png", "gpkg")`), ou
#'   `list("carte.jpg", largeur_cm = 30, dpi = 300)` (16 cm et 300 dpi par
#'   défaut). Après avoir ajouté vos couches : [exporter_carte()].
#' @param ... Anciens noms d'arguments, toujours acceptés : `exag`,
#'   `transparence`, `px_max`, `taille_villes`, `mers`, `noms_massifs`,
#'   `noms_rivieres`, `taille_titre`, `pos_titre`, `couleur_titre`,
#'   `taille_legende`, `pos_legende`, `taille_echelle`, `fond_echelle`,
#'   `pliures`, `largeur_cm`, `dpi`, `taille_rivieres`.
#' @return Un objet `ggplot`, en Lambert-93.
#' @examples
#' \dontrun{
#' fond <- get_carto("Aveyron", villes = "prefectures")
#' plot_carto(fond, style = "vidal", titre = "L'Aveyron")
#' plot_carto(fond, style = "vidal",
#'           titre   = list("L'Aveyron", taille = 1.5, pos = "dedans"),
#'           legende = list(pos = "haut-gauche"),
#'           echelle = list(taille = 1.2),
#'           noms    = c("villes", "rivieres"),
#'           exporter = list("aveyron.jpg", largeur_cm = 30))
#' plot_carto(fond, couleurs = list(urbain = "#D98C6A"), cours_eau = "principaux")
#' }
#' @export
plot_carto <- function(fond, style = "couleur", couleurs = NULL, police = NULL,
                      relief = NULL, cours_eau = c("tous", "rivieres", "principaux"),
                      masque = c("voile", "blanc", "aucun"), contour = TRUE,
                      communes = TRUE, noms = NULL, villes = TRUE, sommets = TRUE,
                      titre = NULL, legende = TRUE, echelle = TRUE, nord = TRUE,
                      cadre = NULL, graticule = NULL, source = TRUE,
                      vieillissement = NULL, exporter = NULL, ...) {
  anciens <- list(...)
  connus <- c("exag", "transparence", "px_max", "taille_villes", "mers",
              "noms_massifs", "noms_rivieres", "taille_titre", "pos_titre",
              "couleur_titre", "taille_legende", "pos_legende", "taille_echelle",
              "fond_echelle", "pliures", "largeur_cm", "dpi", "taille_rivieres")
  if (length(anciens) && (is.null(names(anciens)) || any(!names(anciens) %in% connus)))
    stop("Argument inconnu : ", paste(setdiff(names(anciens), connus) %||% "sans nom",
                                      collapse = ", "), call. = FALSE)
  a <- list(fond = fond, style = style, couleurs = couleurs, police = police,
            masque = masque, contour = contour, nord = nord, cadre = cadre,
            graticule = graticule, source = source)
  # cours_eau = "rivieres" / list("rivieres", taille_noms = 1.3)
  if (is.list(cours_eau)) {
    r <- reglages(cours_eau, "cours_eau", c("type", "taille_noms"))
    a$cours_eau <- r$type; a$taille_rivieres <- r$taille_noms
  } else if (!missing(cours_eau)) a$cours_eau <- cours_eau
  # relief = list(exag, transparence, px_max)
  r <- reglages(relief, "relief", c("exag", "transparence", "px_max"))
  a[names(r)] <- r
  # communes = TRUE / "darkred" / list(couleur, epaisseur)
  if (is.list(communes)) {
    r <- reglages(communes, "communes", c("couleur", "epaisseur"))
    if (!is.null(r$epaisseur))
      a$couleurs <- utils::modifyList(as.list(a$couleurs), list(ep_communes = r$epaisseur))
    communes <- r$couleur %||% TRUE
  }
  a$communes <- communes
  # villes = TRUE / "navy" / list(couleur, taille)
  if (is.list(villes)) {
    r <- reglages(villes, "villes", c("couleur", "taille"))
    a$taille_villes <- r$taille
    villes <- r$couleur %||% TRUE
  }
  a$villes <- villes; a$sommets <- sommets
  # noms = c("villes", "sommets", "mers", "massifs", "rivieres")
  if (!is.null(noms)) {
    tous <- c("villes", "sommets", "mers", "massifs", "rivieres")
    if (isFALSE(noms)) noms <- character(0)
    if (isTRUE(noms)) noms <- tous
    if (!is.character(noms) || any(!noms %in% tous))
      stop("noms : choisir parmi ", paste(tous, collapse = ", "), ".", call. = FALSE)
    if (!"villes" %in% noms) a$villes <- FALSE
    if (!"sommets" %in% noms) a$sommets <- FALSE
    a$mers <- "mers" %in% noms
    a$noms_massifs <- "massifs" %in% noms
    a$noms_rivieres <- "rivieres" %in% noms
  }
  # titre = "texte" / list("texte", taille, couleur, pos)
  if (is.list(titre)) {
    r <- reglages(titre, "titre", c("texte", "taille", "couleur", "pos"))
    a$titre <- r$texte %||% TRUE
    a$taille_titre <- r$taille; a$couleur_titre <- r$couleur; a$pos_titre <- r$pos
  } else a$titre <- titre
  # legende = TRUE / list(pos, taille)
  if (is.list(legende)) {
    r <- reglages(legende, "legende", c("afficher", "pos", "taille"))
    a$legende <- r$afficher %||% TRUE
    a$pos_legende <- r$pos; a$taille_legende <- r$taille
  } else a$legende <- legende
  # echelle = TRUE / 10 / list(km, taille, fond)
  if (is.list(echelle)) {
    r <- reglages(echelle, "echelle", c("km", "taille", "fond"))
    a$echelle <- r$km %||% TRUE
    a$taille_echelle <- r$taille; a$fond_echelle <- r$fond
  } else a$echelle <- echelle
  # vieillissement = 1 / list(1, pliures = TRUE)
  if (is.list(vieillissement)) {
    r <- reglages(vieillissement, "vieillissement", c("intensite", "pliures"))
    a$vieillissement <- r$intensite; a$pliures <- r$pliures
  } else a$vieillissement <- vieillissement
  # exporter = "png" / list("carte.jpg", largeur_cm, dpi)
  if (is.list(exporter)) {
    r <- reglages(exporter, "exporter", c("fichier", "largeur_cm", "dpi"))
    a$exporter <- r$fichier; a$largeur_cm <- r$largeur_cm; a$dpi <- r$dpi
  } else a$exporter <- exporter
  # les anciens noms passent en dernier : ils gardent la main
  a[names(anciens)] <- anciens
  a <- a[!vapply(a, is.null, logical(1)) | names(a) %in% c("titre", "cadre",
         "graticule", "couleurs", "police", "vieillissement", "exporter")]
  do.call(dessiner_fond, a)
}

#' @rdname plot_carto
#' @details `plot_fond()` est l'ancien nom de `plot_carto()`, toujours accepté.
#' @export
plot_fond <- function(...) plot_carto(...)

# Lit une list() de réglages : le premier élément sans nom prend le premier
# nom possible ; les noms inconnus sont refusés.
reglages <- function(x, arg, possibles) {
  if (is.null(x)) return(list())
  if (!is.list(x)) stop(arg, " : une list() est attendue, par exemple ", arg,
                        " = list(", possibles[1], " = ...).", call. = FALSE)
  n <- names(x) %||% rep("", length(x))
  sans_nom <- which(n == "")
  if (length(sans_nom) > 1)
    stop(arg, " : un seul r\u00e9glage sans nom possible.", call. = FALSE)
  if (length(sans_nom)) n[sans_nom] <- possibles[1]
  names(x) <- n
  inconnus <- setdiff(n, possibles)
  if (length(inconnus))
    stop(arg, " : r\u00e9glage inconnu (", paste(inconnus, collapse = ", "),
         "). Possibles : ", paste(possibles, collapse = ", "), ".", call. = FALSE)
  x
}

# Moteur de plot_carto(), avec un argument par réglage (anciens noms)
dessiner_fond <- function(fond, style = "couleur",
                      # rendu du fond
                      couleurs = NULL, transparence = NULL, exag = "auto",
                      cours_eau = c("tous", "rivieres", "principaux"), px_max = 1500,
                      # zone
                      masque = c("voile", "blanc", "aucun"), contour = TRUE, communes = TRUE,
                      titre = NULL,
                      # noms
                      villes = TRUE, taille_villes = NULL, sommets = TRUE, mers = NULL,
                      noms_massifs = NULL, noms_rivieres = NULL, taille_rivieres = 1,
                      # habillage
                      legende = TRUE, taille_legende = 1, pos_legende = "auto", taille_titre = 1,
                      pos_titre = c("dehors", "dedans"), couleur_titre = NULL, police = NULL,
                      echelle = TRUE, taille_echelle = 1, fond_echelle = TRUE, nord = TRUE,
                      cadre = NULL, graticule = NULL, source = TRUE,
                      # papier ancien
                      vieillissement = NULL, pliures = FALSE,
                      # enregistrement
                      exporter = NULL, largeur_cm = 16, dpi = 300) {
  # tous les arguments, gardés pour redessiner la carte en grand (poster)
  appel <- as.list(environment())
  appel$exporter <- NULL
  if (!inherits(fond, "fondcarto"))
    stop("fond doit venir de get_carto().", call. = FALSE)
  style <- match.arg(style, names(.styles))
  masque <- match.arg(masque)
  cours_eau_defaut <- missing(cours_eau)
  cours_eau <- match.arg(cours_eau)
  pos_titre <- match.arg(pos_titre)
  pos_legende <- match.arg(pos_legende, c("auto", "bas-droite", "bas-gauche",
                                          "haut-droite", "haut-gauche"))
  st <- style_complet(.styles[[style]])
  if (cours_eau_defaut && !is.null(st$cours_eau)) cours_eau <- st$cours_eau
  # noms des rivières : d'office en vidal, en bleu rivière dans les autres
  # styles
  if (!is.null(noms_rivieres)) {
    if (isTRUE(noms_rivieres) && !isTRUE(st$noms_fleuves))
      st$couleur_fleuves <- st$couleur_fleuves %||% st$riv_principal %||% st$riv
    st$noms_fleuves <- isTRUE(noms_rivieres)
  }
  taille_villes <- taille_villes %||% st$taille_villes %||% 4
  # police = "Kalam" : remplace celle du style (police d'un style, ou toute
  # police installée sur l'ordinateur)
  if (!is.null(police)) st$police <- police[1]
  st$police <- police_style(st$police, ancien = st$ancien, repli = st$repli)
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
    inconnus <- setdiff(names(couleurs), c(setdiff(names(st), .non_couleurs), "ep_communes"))
    if (length(inconnus) || is.null(names(couleurs)))
      stop("couleurs : \u00e9l\u00e9ments inconnus (", paste(inconnus, collapse = ", "),
           "). Possibles : ", paste(setdiff(names(st), .non_couleurs),
                                    collapse = ", "), call. = FALSE)
    st[names(couleurs)] <- couleurs
  }
  # communes = "darkred" : limites communales dans cette couleur
  if (is.character(communes)) { st$commune <- communes[1]; communes <- TRUE }
  if (!isTRUE(communes)) fond$communes <- NULL
  # villes = "navy" : noms des villes dans cette couleur
  couleur_noms_villes <- NULL
  if (is.character(villes)) { couleur_noms_villes <- villes[1]; villes <- TRUE }
  items <- list(); alt <- NULL
  a_des <- function(x) !is.null(x) && nrow(x) > 0
  pb <- barre("Pr\u00e9paration de la carte", 6)
  tr <- if (is.null(transparence)) st$transparence else transparence
  bb <- fond$emprise
  dx_bb <- bb[["xmax"]] - bb[["xmin"]]; dy_bb <- bb[["ymax"]] - bb[["ymin"]]
  cote_bb <- max(dx_bb, dy_bb)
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
  tol <- cote_bb / 5000
  fusion <- function(x) {
    if (is.null(x) || nrow(x) == 0) return(x)
    g <- sf::st_geometry(x)
    # masque = "blanc" : la découpe peut laisser des collections mêlées
    if (any(sf::st_geometry_type(g) == "GEOMETRYCOLLECTION")) {
      ty <- if (any(grepl("POLYGON", sf::st_geometry_type(g)))) "POLYGON" else "LINESTRING"
      g <- suppressWarnings(sf::st_collection_extract(g, ty))
      if (!length(g)) return(NULL)
    }
    if (isTRUE(sf::st_dimension(g[1]) == 2)) g <- sf::st_boundary(g)
    g <- suppressWarnings(sf::st_simplify(sf::st_combine(g), dTolerance = tol))
    sf::st_sf(geometry = g)
  }

  p <- ggplot2::ggplot()

  # chaque étape lit et complète l'environnement de la carte (p, st, items…)
  carte <- environment()
  etape_relief(carte)
  etape_couches(carte)
  etape_legende(carte)
  etape_villes(carte)
  etape_noms(carte)
  etape_finition(carte)

  # exporter = "png", "gpkg", c("png", "gpkg"), "figures/carte.pdf"...
  for (ex in exporter) {
    if (grepl("gpkg$", ex, ignore.case = TRUE)) {
      exporter_gpkg(fond, if (tolower(basename(ex)) == "gpkg")
        (if (dirname(ex) == ".") NULL else paste0(dirname(ex), "/")) else ex, style = style)
    } else exporter_carte(p, ex, largeur_cm = largeur_cm, dpi = dpi)
  }
  p
}

# Relief : teintes d'altitude, ombrage, hachures, légende des altitudes
etape_relief <- function(carte) evalq({
  if (!is.null(fond$mnt)) {
    m <- fond$mnt
    # relief ramené à px_max pixels : bien assez à l'écran, et RStudio
    # redessine beaucoup plus vite qu'avec l'image pleine résolution
    if (!is.null(px_max)) {
      fa <- ceiling(max(terra::ncol(m), terra::nrow(m)) / px_max)
      if (fa > 1) m <- terra::aggregate(m, fact = fa, fun = "mean", na.rm = TRUE)
    }
    if (masque == "blanc") m <- terra::mask(m, terra::vect(zone_m))
    if (isTRUE(st$bornes_auto) && !is.null(st$bornes))
      st$bornes <- bornes_territoire(m, st$bornes, n_max = length(st$pal))
    if (!is.null(st$cime) && is.null(st$bornes) && length(st$pal) > 2) {
      # relief modeste : la teinte la plus claire (sommets) est remplacée par
      # un mélange avec la précédente, sans blanc sur les collines
      hi <- as.numeric(terra::global(m, function(v)
        stats::quantile(v, 0.99, na.rm = TRUE)))
      if (is.finite(hi) && hi < st$cime) {
        n_p <- length(st$pal)
        st$pal[n_p] <- grDevices::colorRampPalette(st$pal[(n_p - 1):n_p])(3)[2]
      }
    }
    # l'image du relief (ombrage compris) est gardée en mémoire : redessiner
    # la même carte (autre titre, autres couches…) ne la recalcule pas
    cle <- paste(style, tr, format(exag), masque, terra::ncol(m), terra::nrow(m),
                 paste(st$pal, collapse = ""), paste(st$bornes, collapse = "-"), st$na,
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
    if (!style %in% c("relief", "sobre", "cassini", "panorama", "etat_major")) {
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
      if (isTRUE(st$legende_classes) && !is.null(st$bornes)) {
        # légende en cases, comme sur les cartes murales : seulement les
        # classes présentes sur la carte
        b <- st$bornes; nb <- length(b)
        presentes <- unique(pmax(1L, findInterval(seq(reel[1], reel[2], length.out = 200), b)))
        fac <- st$lum[1] + st$lum[2] * 0.75
        for (j in sort(presentes)) {
          cj <- grDevices::col2rgb(st$pal[j]) / 255 * fac
          items[[paste0("alt_c", j)]] <- list(
            type = "surface", col = "grey30",
            label = if (j < nb) paste0("De ", b[j], " \u00e0 ", b[j + 1], " m") else
              paste0("Plus de ", b[j], " m"),
            fill = grDevices::rgb(min(cj[1], 1), min(cj[2], 1), min(cj[3], 1)))
        }
        alt <- NULL
      }
    }
    e <- as.vector(terra::ext(m))
    ha <- NULL
    cle_h <- paste(cle, "hachures", st$encre, k, px_max)
    if (isTRUE(st$hachures) && identical(.memo$hachures_cle, cle_h)) {
      img <- .memo$hachures_img                  # même carte redessinée
    } else if (isTRUE(st$hachures)) {
      ha <- hachures_relief(m)
      avancer(pb)
      # hachures gravées dans l'image du relief (une seule image opaque) :
      # des milliers de segments, ou une grande image transparente par-dessus,
      # faisaient ramer le panneau Plots sous Windows
      img_h <- if (!is.null(ha)) raster_hachures(ha, e, st$encre, k, fond_img = img,
                                                 px = min(4000, max(1500, px_max %||% 1500))) else NULL
      if (!is.null(img_h)) {
        img <- img_h; ha <- NULL
        .memo$hachures_cle <- cle_h; .memo$hachures_img <- img_h
      }
    }
    p <- p + ggplot2::annotation_raster(img, xmin = e[1], xmax = e[2],
                                        ymin = e[3], ymax = e[4])
    if (isTRUE(st$hachures)) {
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
}, carte)

# Couches du fond : forêts, bâti, limites, eau, routes, voies ferrées, graticule, voile, contour
etape_couches <- function(carte) evalq({
  if (isFALSE(st$forets)) fond$vegetation <- NULL
  if (isFALSE(st$bati)) fond$urbain <- NULL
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
    cote <- cote_bb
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
                              colour = st$commune, linewidth = 0.15 * k * (st$ep_communes %||% 1))
    items$communes <- list(type = "ligne", label = "Limites communales",
                           col = st$commune, lw = 0.25 * (st$ep_communes %||% 1))
  }
  lim_d <- NULL
  if (a_des(fond$departements)) {
    lim_d <- limites_internes(dans(fond$departements), tol)
    lty_d <- "solid"             # trait plein, plus fin que le contour de la zone
    if (!is.null(lim_d)) {
      p <- p + ggplot2::geom_sf(data = lim_d, colour = st$departement,
                                linewidth = 0.3 * k, linetype = lty_d, alpha = 0.75)
      items$departements <- list(type = "ligne", label = "Limites d\u00e9partementales",
                                 col = st$departement, lw = 0.35, lty = lty_d)
    }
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
    cle_riv <- paste(masque, isTRUE(st$noms_fleuves), nrow(fond$eau_lignes), nrow(fond$eau_surfaces) %||% 0, tol,
                     paste(round(sf::st_bbox(fond$eau_lignes)), collapse = ","),
                     if (!is.null(fond$mnt)) paste(terra::ncol(fond$mnt),
                       round(as.vector(terra::ext(fond$mnt)))) else "")
    riv <- if (identical(.memo$riv_cle, cle_riv)) .memo$riv else {
      r0 <- dans(fond$eau_lignes)
      r0 <- do.call(rbind, lapply(split(r0, r0$classe), function(r)
        cbind(fusion(r), classe = r$classe[1])))
      r0 <- hors_mer(r0, fond$mnt)
      # cartes murales (vidal) : le fleuve garde son trait épais même là où
      # il s'élargit en surface d'eau (la Seine à Paris, la Loire à Nantes) ;
      # seuls les lacs le coupent
      surf_coupe <- fond$eau_surfaces
      if (isTRUE(st$noms_fleuves) && !is.null(surf_coupe) && !is.null(surf_coupe$nature))
        surf_coupe <- surf_coupe[!grepl("coulement|canal|estuaire",
                                        surf_coupe$nature, ignore.case = TRUE), ]
      r0 <- hors_plans_eau(r0, surf_coupe,
                           marge = cote_bb / 250)
      .memo$riv_cle <- cle_riv; .memo$riv <- r0
      r0
    }
    riv <- riv[riv$classe %in% switch(cours_eau, tous = c("principal", "riviere", "ruisseau"),
                                      rivieres = c("principal", "riviere"),
                                      principaux = "principal"), ]
    if (any(riv$classe == "principal"))
      items$riv_p <- list(type = "ligne", label = "Cours d'eau principaux",
                          col = st$riv_principal, lw = 0.75 * st$ep_riv)
    if (any(riv$classe != "principal"))
      items$riv <- list(type = "ligne", label = "Autres cours d'eau",
                        col = grDevices::adjustcolor(st$riv, 1 - tr / 2),
                        lw = 0.4 * st$ep_riv)
    p <- p +
      ggplot2::geom_sf(data = riv[riv$classe == "ruisseau", ], colour = st$riv,
                       linewidth = 0.2 * k * st$ep_riv, alpha = 1 - tr) +
      ggplot2::geom_sf(data = riv[riv$classe == "riviere", ], colour = st$riv,
                       linewidth = 0.4 * k * st$ep_riv, alpha = 1 - tr / 2,
                       lineend = "round") +
      ggplot2::geom_sf(data = riv[riv$classe == "principal", ],
                       colour = st$riv_principal, linewidth = 0.75 * k * st$ep_riv,
                       lineend = "round")
    # noms des fleuves : calculés plus bas, une fois la légende placée
    noms_fl_a_faire <- isTRUE(st$noms_fleuves)
  }
  if (a_des(fond$routes)) {
    ro <- dans(fond$routes)
    imp <- pmin(pmax(ro$importance, 1), 6)
    epais <- c(0.5, 0.38, 0.26, 0.16, 0.11, 0.1)
    if (isTRUE(st$lueur))                       # halo lumineux sous les routes (nuit)
      p <- p + ggplot2::geom_sf(data = fusion(ro), colour = st$route,
                                linewidth = 1.4 * k * st$ep_routes, alpha = 0.18)
    if (isTRUE(st$routes_doubles)) {
      # deux traits d'encre parallèles, fond papier : trait épais puis trait
      # plus fin couleur papier par-dessus (petites routes en simple trait)
      for (i in sort(unique(imp), decreasing = TRUE)) {
        lw_i <- epais[i] * k * st$ep_routes * 2.2
        p <- p + ggplot2::geom_sf(data = fusion(ro[imp == i, ]), colour = st$route,
                                  linewidth = if (i <= 3) lw_i else lw_i * 0.4,
                                  alpha = 1 - tr / 2, lineend = "butt")
        if (i <= 3)
          p <- p + ggplot2::geom_sf(data = fusion(ro[imp == i, ]), colour = st$papier,
                                    linewidth = lw_i * 0.55, lineend = "butt")
      }
      items$routes <- list(type = "route_double", label = "Routes principales",
                           col = st$route)
    } else {
      for (i in sort(unique(imp), decreasing = TRUE))   # grandes routes au-dessus
        p <- p + ggplot2::geom_sf(data = fusion(ro[imp == i, ]), colour = st$route,
                                  linewidth = epais[i] * k * st$ep_routes,
                                  alpha = (1 - tr / 2) * if (i <= 2) 0.85 else 0.6)
      items$routes <- list(type = "ligne", label = "Routes principales",
                           col = grDevices::adjustcolor(st$route, 1 - tr / 2),
                           lw = 0.5 * st$ep_routes)
    }
  }
  if (a_des(fond$voies_ferrees)) {
    vf <- dans(fond$voies_ferrees)
    tun <- if (is.null(vf$tunnel)) rep(FALSE, nrow(vf)) else vf$tunnel %in% TRUE
    cote_v <- cote_bb
    if (any(tun))
      p <- p + ggplot2::geom_sf(data = fusion(vf[tun, ]), colour = st$rail,
                                linewidth = 0.25 * k, linetype = "22", alpha = 0.8)
    if (any(!tun)) {
      surf <- fusion(vf[!tun, ])
      if (isTRUE(st$ancien)) {
        # cartes anciennes : trait noir fin barré de petites traverses
        p <- p + ggplot2::geom_sf(data = surf, colour = st$rail, linewidth = 0.3 * k)
        tv <- traverses(surf, cote_v / 220, cote_v / 330)
        if (!is.null(tv))
          p <- p + ggplot2::geom_segment(data = tv, ggplot2::aes(x = x0, y = y0, xend = x1, yend = y1),
                                         colour = st$rail, linewidth = 0.25 * k,
                                         inherit.aes = FALSE)
      } else {
        # cartes modernes : trait sombre et tirets clairs
        p <- p +
          ggplot2::geom_sf(data = surf, colour = st$rail, linewidth = 0.6 * k) +
          ggplot2::geom_sf(data = surf, colour = "white", linewidth = 0.3 * k,
                           linetype = "22")
      }
    }
    items$voies_ferrees <- list(type = "voie_ferree", label = "Voies ferr\u00e9es",
                                col = st$rail, ancien = isTRUE(st$ancien))
  }
  # graticule = "grey30" : quadrillage dessiné, dans cette couleur
  if (is.character(graticule)) {
    st$couleur_graticule <- graticule
    graticule <- TRUE
  }
  if (isTRUE(graticule %||% st$graticule)) {
    gr_l <- graticule_lignes(bb)
    if (!is.null(gr_l))
      p <- p + ggplot2::geom_sf(data = gr_l, colour = st$couleur_graticule %||% "#3D7CC0",
                                linewidth = 0.22, alpha = 0.8)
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
      # liseré clair sous le contour : seulement sur les styles modernes
      ggplot2::geom_sf(data = zone, fill = NA, colour = st$papier,
                       linewidth = if (isTRUE(st$ancien)) 0 else 1.4 * k) +
      ggplot2::geom_sf(data = zone, fill = NA, linewidth = 0.6 * k,
                       colour = if (st$lty_contour == "solid") st$contour else NA)
    if (st$lty_contour != "solid") {
      # limite en tiret-point sur terre seulement ; le long de la mer, la
      # côte reste un trait plein et fin, comme sur les cartes murales
      tc <- trait_cote(zone, fond$mnt, tol)
      if (!is.null(tc$terre))
        p <- p + ggplot2::geom_sf(data = tc$terre, colour = st$contour, linewidth = 0.6 * k,
                                  linetype = st$lty_contour)
      if (!is.null(tc$cote))
        p <- p + ggplot2::geom_sf(data = tc$cote, colour = st$contour, linewidth = 0.3 * k)
    }
    items$zone <- list(type = "ligne", label = zone$nom[1], col = st$contour, lw = 0.6,
                       lty = st$lty_contour)
  }
}, carte)

# Légende, échelle, flèche du nord et cadre gradué
etape_legende <- function(carte) evalq({
  if (villes && a_des(fond$villes) && isTRUE(st$pointille)) {
    gr <- grande_ville(fond$villes)
    if (any(gr) && !a_des(fond$urbain))
      items$villes_rouges <- list(type = "surface", label = "Villes",
                                  fill = st$ville_rouge, col = st$encre)
    if (any(!gr)) items$villes <- list(type = "eglise", label = "Bourg, paroisse")
  } else if (villes && a_des(fond$villes)) {
    cat_v <- categorie_ville(fond$villes$statut, nrow(fond$villes))
    vp_ <- isTRUE(st$villes_points)
    if (any(cat_v == "pref"))
      items$prefectures <- list(type = if (vp_) "rond_plein" else "carre",
                                label = "Pr\u00e9fecture", taille = 7)
    if (any(cat_v == "spref"))
      items$sous_prefectures <- list(type = "rond_plein", label = "Sous-pr\u00e9fecture")
    if (any(cat_v == "autre"))
      items$villes <- list(type = if (vp_) "rond_plein" else "point",
                           taille = 4, label = if (any(cat_v != "autre"))
        "Autre commune" else "Villes")
  }
  if (sommets && a_des(fond$sommets))
    items$sommets <- list(type = "triangle", label = "Sommets (altitude en m)")
  zone_legende <- NULL
  if (legende && (length(items) > 0 || !is.null(alt))) {
    its <- items[intersect(c("zone", "departements", "villes_rouges", "prefectures",
                             "sous_prefectures", "villes", "sommets",
                             "riv_p", "riv", "surfaces", "glaciers", "vegetation",
                             "urbain", "routes", "voies_ferrees", "courbes", "communes", "iris",
                             sort(grep("^alt_c", names(items), value = TRUE))),
                           names(items))]
    faire_legende <- function(pos) legende_grob(its, alt, pos = pos, f = taille_legende * 1.03,
                       police = st$police, papier = st$papier, encre = st$encre,
                       ville = st$ville, cadre = st$cadre_legende, titre = st$titre_legende)
    lg <- faire_legende("bas-droite")
    # emprise approximative de la légende en coordonnées carte, pour une carte
    # de 16 cm de large (largeur d'export par défaut)
    u <- dx_bb / 453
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
      # titre dans le cadre (en haut) : la légende reste en bas
      if (pos_titre == "dedans" && !is.null(titre) && !isFALSE(titre)) coins <- "bas-droite"
      n_caches <- vapply(coins, function(cn) {
        b <- boite(cn)
        if (is.null(pts)) return(0)
        sum(poids[pts[, 1] > b[1] & pts[, 1] < b[2] & pts[, 2] > b[3] & pts[, 2] < b[4]]) +
          if (cn == "bas-droite") 0 else 0.1          # à égalité, en bas à droite
      }, numeric(1))
      pos_legende <- coins[which.min(n_caches)]
    }
    if (pos_legende != "bas-droite") lg <- faire_legende(pos_legende)
    p <- p + habillage(list(ggplot2::annotation_custom(
      lg, xmin = bb[["xmin"]], xmax = bb[["xmax"]], ymin = bb[["ymin"]], ymax = bb[["ymax"]])))
    zone_legende <- boite(pos_legende)
  }

  long_km <- if (is.numeric(echelle)) echelle else
    longueur_echelle(dx_bb, taille_echelle * 0.8)
  echelle <- !isFALSE(echelle) && !identical(echelle, 0)
  echelle_a_droite <- !is.null(zone_legende) && identical(pos_legende, "bas-gauche")
  if (isTRUE(cadre %||% st$cadre))
    p <- p + habillage(cadre_gradue(bb, st$encre, st$papier))
  if (echelle || nord)
    p <- p + habillage(echelle_nord(bb, long_km, echelle = echelle, nord = nord,
                                    type_echelle = st$type_echelle, type_nord = st$type_nord,
                                    fond_echelle = fond_echelle,
                                    taille = taille_echelle * 0.8,   # 1 = taille par défaut
                                    # légende en haut à droite : le nord passe à gauche
                                    nord_gauche = legende && pos_legende == "haut-droite",
                                    # légende en bas à gauche : l'échelle passe à droite
                                    echelle_droite = echelle_a_droite,
                                    police = st$police, papier = st$papier,
                                    encre = if (isTRUE(st$ancien) || isTRUE(st$sombre))
                                      st$encre else "black"))
}, carte)

# Villes et sommets : symboles et noms (posés plus loin avec les autres)
etape_villes <- function(carte) evalq({
  # points hors des cartouches (échelle, légende), pour que leurs étiquettes
  # restent lisibles
  hors_cartouches <- function(v) {
    xy <- sf::st_coordinates(v)
    garde <- rep(TRUE, nrow(v))
    if (echelle) {
      d <- min(dx_bb, dy_bb)
      L <- long_km * 1000
      larg_e <- 0.04 * dx_bb + L + 0.12 * d * taille_echelle
      cote_e <- if (echelle_a_droite) xy[, 1] > bb[["xmax"]] - larg_e else
        xy[, 1] < bb[["xmin"]] + larg_e
      garde <- garde & !(cote_e &
                         xy[, 2] < bb[["ymin"]] + 0.04 * dy_bb +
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
    # police sans gras (IM FELL English) : le gras passerait à une autre police
    if (isTRUE(st$sans_gras)) df$gras <- ifelse(grepl("italic", df$gras), "italic", "plain")
    # trait renforcé : tous les noms en gras (italique gras pour les sommets)
    if (isTRUE(st$noms_forts))
      df$gras <- ifelse(grepl("italic", df$gras), "bold.italic", "bold")
    if (requireNamespace("ggrepel", quietly = TRUE)) {
      p + ggrepel::geom_text_repel(
        # points sans texte (cartouches, limites, lettres des fleuves) : de
        # rayon nul pour les limites, ils écartent les noms sans les repousser au loin (sinon
        # les noms, coincés entre deux traits, finissaient par se chevaucher)
        data = transform(df, ps = ifelse(nzchar(nom), 1.6, ifelse(df$ligne %in% TRUE, 0, 1.2))),
        ggplot2::aes(X, Y, label = nom, fontface = gras, point.size = ps),
        size = df$taille, colour = df$coul,
        # halo clair autour des lettres (très fin sur les cartes anciennes)
        bg.colour = if (identical(st$halo, 0)) NA else st$papier,
        bg.r = st$halo %||% if (isTRUE(st$ancien)) 0.03 else 0.15,
        family = st$police,
        seed = 1, box.padding = 0.3, point.padding = 0.15,
        max.iter = 1e5, max.time = getOption("fondcarto.repel_temps", 3), force = 1, force_pull = 3,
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
      # italique fine : encre plus soutenue pour rester lisible sur les
      # hachures et le papier vieilli des styles anciens
      p <- etiquettes(p, sd, "italic", taille_villes * if (isTRUE(st$ancien)) 0.95 else 0.85,
                      if (isTRUE(st$ancien)) encre_foncee(st$encre) else st$encre, -0.3)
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
        il <- ilots_villes(vd$X[gr], vd$Y[gr], v$population[gr],
                           categorie_ville(v$statut, nrow(v))[gr] == "pref", cote_bb,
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
        n_pts <- min(300, max(20, round(sum(as.numeric(sf::st_area(rouges))) / (cote_bb / 120)^2)))
        pts <- tryCatch(avec_graine(1757, suppressWarnings(sf::st_coordinates(sf::st_sample(
          sf::st_union(sf::st_make_valid(rouges)), n_pts, type = "regular")))),
          error = function(e) NULL)
        # sauf autour des grandes villes : leur nom reste près de leur îlot
        # (sinon ggrepel l'emmenait loin, hors de la tache)
        if (!is.null(pts) && nrow(pts) > 0 && any(gr)) {
          dmin <- apply(pts[, 1:2, drop = FALSE], 1, function(q)
            min(sqrt((vd$X[gr] - q[1])^2 + (vd$Y[gr] - q[2])^2)))
          pts <- pts[dmin > cote_bb / 25, , drop = FALSE]
        }
        if (!is.null(pts) && nrow(pts) > 0)
          fant_rouges <- data.frame(nom = "", X = pts[, 1], Y = pts[, 2], gras = "plain")
      }
      if (any(!gr)) {
        ic <- icones_eglise(vd$X[!gr], vd$Y[!gr], cote_bb / 50 * taille_villes / 4)
        p <- p +
          ggplot2::geom_polygon(data = ic$poly, ggplot2::aes(x, y, group = id),
                                fill = st$papier, colour = st$encre, linewidth = 0.18,
                                inherit.aes = FALSE) +
          ggplot2::geom_segment(data = ic$traits, ggplot2::aes(x = x0, y = y0, xend = x1, yend = y1),
                                colour = st$encre, linewidth = 0.2, inherit.aes = FALSE)
        # noms des bourgs : ancrés au milieu de l'icône, que ggrepel contourne
        # grâce à des points sans texte posés sur toute sa surface
        s_ic <- cote_bb / 50 * taille_villes / 4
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
      # beaucoup de villes (région, France) : gras pour les plus grandes
      # seulement, et noms un peu plus petits
      beaucoup <- nrow(v) > 30
      grande_v <- v$rang <= 3 | (cat_v == "pref" & !beaucoup) |
        (beaucoup & v$rang <= 12)
      vd <- data.frame(nom = v$nom, X = xy[, 1], Y = xy[, 2],
                       gras = ifelse(grande_v | isTRUE(st$villes_gras), "bold", "plain"))
      # préfecture : carré plein ; sous-préfecture : rond plein ; autres : rond blanc
      a <- cat_v == "autre"
      if (isTRUE(st$villes_points)) {
        # cartes murales : toutes les villes en points noirs, de taille selon
        # leur rang administratif
        tp <- ifelse(cat_v == "pref", 3.2, ifelse(cat_v == "spref", 2.5, 1.8))
        p <- p + ggplot2::geom_point(data = vd, ggplot2::aes(X, Y), shape = 21,
                                     fill = st$ville, colour = st$papier, size = tp,
                                     stroke = 0.3, inherit.aes = FALSE)
        a <- rep(FALSE, length(a)); cat_v[] <- "autre_vp"
      }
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
      sec <- !grande_v
      vd$taille <- ifelse(sec, taille_villes * 0.85, taille_villes) *
        max(0.62, min(1, sqrt(30 / nrow(v))))
      vd$coul <- ifelse(sec, if (isTRUE(st$sombre)) st$encre else encre_foncee(st$encre),
                        st$encre)
      if (!is.null(couleur_noms_villes)) vd$coul <- couleur_noms_villes
      p <- etiquettes(p, vd, "plain", taille_villes, st$encre, -0.45)
    }
  }
}, carte)

# Titre, noms des mers, des cours d'eau et des massifs, puis pose de tous les noms
etape_noms <- function(carte) evalq({
  # titre : au-dessus de la carte (par défaut) ou dans le cadre, en haut,
  # dans un cartouche
  if (isTRUE(titre)) titre <- zone$nom[1]
  if (isFALSE(titre) || (is.character(titre) && !nzchar(titre[1]))) titre <- NULL
  zone_titre <- NULL
  if (!is.null(titre) && pos_titre == "dedans") {
    u_t <- dx_bb / 160
    t_mm <- (if (isTRUE(st$ancien)) 14 else 12) * taille_titre / ggplot2::.pt
    lignes_t <- strsplit(titre, "\n", fixed = TRUE)[[1]]
    larg_t <- max(nchar(lignes_t)) * 0.5 * t_mm * u_t
    haut_t <- (0.75 + 1.25 * (length(lignes_t) - 1)) * t_mm * u_t
    pad <- 2.2 * u_t
    xc <- (bb[["xmin"]] + bb[["xmax"]]) / 2
    yh <- bb[["ymax"]] - 0.022 * dy_bb
    zone_titre <- c(xc - larg_t / 2 - pad, xc + larg_t / 2 + pad, yh - haut_t - 2 * pad, yh)
    fond_t <- if (isTRUE(st$ancien) || isTRUE(st$sombre)) st$papier else "white"
    p <- p + habillage(list(
      ggplot2::annotate("rect", xmin = zone_titre[1], xmax = zone_titre[2],
                        ymin = zone_titre[3], ymax = zone_titre[4], fill = fond_t,
                        alpha = if (isTRUE(st$ancien) || isTRUE(st$sombre)) 0.95 else 0.85,
                        colour = if (isTRUE(st$ancien)) st$encre else NA,
                        linewidth = 0.35),
      ggplot2::annotate("text", x = xc, y = (zone_titre[3] + zone_titre[4]) / 2,
                        label = titre, size = t_mm, family = st$police,
                        fontface = if (isTRUE(st$sans_gras)) "plain" else "bold",
                        colour = couleur_titre %||%
                          if (isTRUE(st$ancien) || isTRUE(st$sombre)) st$encre else "grey10",
                        lineheight = 0.9)))
    # les noms s'écartent du cartouche
    if (requireNamespace("ggrepel", quietly = TRUE)) {
      g_t <- expand.grid(X = seq(zone_titre[1], zone_titre[2], length.out = 8),
                         Y = seq(zone_titre[3], zone_titre[4], length.out = 3))
      lab[[length(lab) + 1]] <- data.frame(nom = "", X = g_t$X, Y = g_t$Y, gras = "plain",
                                           taille = taille_villes, coul = st$encre, vj = 0)
    }
    titre_dedans <- titre
    titre <- NULL
  }
  if (isTRUE(mers %||% st$noms_mers) && masque != "blanc") {
    u_mm <- dx_bb / 160
    interdits <- list()
    if (!is.null(zone_titre)) interdits$t <- zone_titre
    if (!is.null(zone_legende)) interdits$l <- zone_legende
    if (echelle) {
      dx_ <- dx_bb; dy_ <- dy_bb
      d_ <- min(dx_, dy_); te_ <- taille_echelle * 0.8
      interdits$e <- c(bb[["xmin"]], bb[["xmin"]] + 0.06 * dx_ + long_km * 1000 +
                         debord_echelle(long_km, te_, dx_),
                       bb[["ymin"]], bb[["ymin"]] + 0.06 * dy_ + 0.08 * d_ * te_)
      if (echelle_a_droite) interdits$e[1:2] <- c(bb[["xmax"]] - (interdits$e[2] - bb[["xmin"]]),
                                                  bb[["xmax"]])
    }
    # nom entier en mer, jamais sous la légende ni l'échelle
    nm <- tryCatch(placer_mers(noms_mers(bb, fond$mnt), bb, fond$mnt, u_mm, taille_villes,
                               interdits), error = function(e) NULL)
    if (!is.null(nm) && nrow(nm) > 0) {
      # grandes mers en capitales espacées : une lettre par texte, posées à
      # intervalle régulier (pas de caractère d'espacement spécial, que
      # certains périphériques graphiques ne savent pas afficher)
      grandes <- nm[nm$grand, ]
      if (nrow(grandes)) {
        lt <- do.call(rbind, lapply(seq_len(nrow(grandes)), function(i) {
          l <- strsplit(grandes$nom[i], "")[[1]]
          pas <- grandes$taille[i] * 0.95 * u_mm
          x <- grandes$X[i] + (seq_along(l) - (length(l) + 1) / 2) * pas
          data.frame(nom = l, X = x, Y = grandes$Y[i], taille = grandes$taille[i])
        }))
        lt <- lt[lt$nom != " ", ]
        p <- p + ggplot2::geom_text(
          data = lt, ggplot2::aes(X, Y, label = nom), size = lt$taille,
          fontface = if (isTRUE(st$sans_gras)) "plain" else "bold",
          family = st$police, colour = st$couleur_mers %||% st$encre, alpha = 0.9,
          inherit.aes = FALSE)
      }
      petites <- nm[!nm$grand, ]
      if (nrow(petites))
        p <- p + ggplot2::geom_text(
          data = petites, ggplot2::aes(X, Y, label = nom), size = petites$taille,
          fontface = "italic", family = st$police,
          colour = st$couleur_mers %||% st$encre, alpha = 0.9, inherit.aes = FALSE)
      if (requireNamespace("ggrepel", quietly = TRUE)) {
        lab[[length(lab) + 1]] <- do.call(rbind, lapply(seq_len(nrow(nm)), function(i) {
          demi <- nchar(nm$nom[i]) * nm$taille[i] * (if (nm$grand[i]) 0.48 else 0.3) * u_mm
          data.frame(nom = "", X = nm$X[i] + seq(-demi, demi, length.out = 7), Y = nm$Y[i],
                     gras = "plain", taille = taille_villes, coul = st$encre, vj = 0)
        }))
      }
    }
  }
  ev_regions <- NULL
  noms_fl <- NULL
  if (exists("noms_fl_a_faire", inherits = FALSE) && noms_fl_a_faire) {
    # les noms évitent les villes, les sommets, la légende et l'échelle
    pas_e <- min(dx_bb, dy_bb) / 30
    grille_e <- function(x1, x2, y1, y2)
      as.matrix(expand.grid(seq(x1, x2, length.out = max(2, ceiling((x2 - x1) / pas_e))),
                            seq(y1, y2, length.out = max(2, ceiling((y2 - y1) / pas_e)))))
    ev_lim <- tryCatch(points_le_long(sf::st_boundary(sf::st_union(suppressWarnings(
      sf::st_simplify(sf::st_geometry(zone), dTolerance = pas_e / 4)))), pas_e / 2, bb),
      error = function(e) NULL)
    # villes et sommets : nuage de points couvrant toutes les places
    # possibles de leur nom autour du point (ggrepel le posera dans l'une)
    u_e <- dx_bb / 160
    nuage_noms <- function(g, noms, lignes = 1) {
      xy <- sf::st_coordinates(g)[, 1:2, drop = FALSE]
      if (!nrow(xy)) return(NULL)
      do.call(rbind, lapply(seq_len(nrow(xy)), function(i) {
        dx <- max(3, nchar(noms[i] %||% "")) * taille_villes * 0.3 * u_e
        dy <- (1.1 * lignes) * taille_villes * u_e
        as.matrix(expand.grid(xy[i, 1] + seq(-dx, dx, length.out = 5),
                              xy[i, 2] + seq(-dy, dy, length.out = 3)))
      }))
    }
    ev_noms <- rbind(
      ev_regions,
      if (villes && a_des(fond$villes)) { v_ <- dans(fond$villes); nuage_noms(v_, v_$nom) },
      if (sommets && a_des(fond$sommets)) { s_ <- dans(fond$sommets); nuage_noms(s_, s_$nom, 2) })
    ev <- rbind(
      ev_noms,
      if (!is.null(zone_legende)) grille_e(zone_legende[1], zone_legende[2],
                                           zone_legende[3], zone_legende[4]),
      if (echelle) grille_e(bb[["xmin"]], bb[["xmin"]] + 0.08 * dx_bb +
                              long_km * 1000, bb[["ymin"]],
                            bb[["ymin"]] + 0.1 * dy_bb))
    # légende, échelle et noms de massifs : poids 100, un nom de fleuve n'y
    # passe jamais dessous
    poids_ev <- c(rep(100, NROW(ev_regions)), rep(6, NROW(ev_noms) - NROW(ev_regions)),
                  rep(100, NROW(ev) - NROW(ev_noms)), rep(0.3, NROW(ev_lim)))
    # traits des cours d'eau dessinés : un nom évite de chevaucher un autre
    # cours d'eau (ou un méandre du sien)
    ev_riv <- tryCatch({
      rr <- dans(fond$eau_lignes)
      rr <- rr[rr$classe %in% c("principal", "riviere"), ]
      if (nrow(rr)) points_le_long(sf::st_union(sf::st_geometry(rr)), pas_e / 3, bb) else NULL
    }, error = function(e) NULL)
    ev <- rbind(ev, ev_lim, ev_riv)
    poids_ev <- c(poids_ev, rep(1, NROW(ev_riv)))
    if (!is.null(ev)) attr(ev, "poids") <- poids_ev
    cote_f <- cote_bb
    noms_fl <- noms_fleuves(dans(fond$eau_lignes), 9, cote_f, taille_villes * taille_rivieres,
                            dx_bb / 160, bb = bb, eviter = ev)
  }
  if (!is.null(noms_fl) && nrow(noms_fl) > 0) {
    # noms des fleuves en grandes capitales, lettre par lettre le long de
    # leur cours ; des points sans texte sous chaque lettre écartent les
    # noms des villes
    p <- p + ggplot2::annotation_custom(
      fleuves_grob(attr(noms_fl, "courbes"), bb, police = st$police,
                   encre = st$couleur_fleuves %||% st$encre),
      xmin = bb[["xmin"]], xmax = bb[["xmax"]], ymin = bb[["ymin"]], ymax = bb[["ymax"]])
    if (requireNamespace("ggrepel", quietly = TRUE))
      lab[[length(lab) + 1]] <- local({
        # trois points par lettre (milieu, haut, bas de la lettre)
        u_l <- dx_bb / 160 * noms_fl$taille * 0.4
        a <- noms_fl$angle * pi / 180
        data.frame(nom = "", X = c(noms_fl$X, noms_fl$X - sin(a) * u_l, noms_fl$X + sin(a) * u_l),
                   Y = c(noms_fl$Y, noms_fl$Y + cos(a) * u_l, noms_fl$Y - cos(a) * u_l),
                   gras = "plain", taille = taille_villes, coul = st$encre, vj = 0)
      })
  }
  # noms des massifs et des pays, après ceux des rivières (qui passent
  # avant)
  # grands ensembles du relief et pays (Vidal de la Blache), selon l'échelle
  if (isTRUE(noms_massifs %||% st$noms_massifs) && masque != "blanc") {
    u_mm <- dx_bb / 160
    interdits_r <- list()
    if (!is.null(zone_legende)) interdits_r$l <- zone_legende
    if (!is.null(zone_titre)) interdits_r$t <- zone_titre
    # flèche du nord, en haut à droite
    interdits_r$n <- c(bb[["xmax"]] - 0.1 * dx_bb, bb[["xmax"]],
                       bb[["ymax"]] - 0.14 * dy_bb, bb[["ymax"]])
    if (exists("interdits", inherits = FALSE) && !is.null(interdits$e)) interdits_r$e <- interdits$e
    # lettres des noms de rivières, posés avant
    if (!is.null(noms_fl) && nrow(noms_fl) > 0) {
      u_l <- noms_fl$taille * 0.5 * u_mm
      for (i in seq_len(nrow(noms_fl)))
        interdits_r[[paste0("f", i)]] <- c(noms_fl$X[i] - u_l[i], noms_fl$X[i] + u_l[i],
                                            noms_fl$Y[i] - u_l[i], noms_fl$Y[i] + u_l[i])
    }
    if (exists("nm", inherits = FALSE) && !is.null(nm) && nrow(nm))
      for (i in seq_len(nrow(nm))) {
        demi <- nchar(nm$nom[i]) * nm$taille[i] * (if (nm$grand[i]) 0.48 else 0.3) * u_mm
        interdits_r[[paste0("m", i)]] <- c(nm$X[i] - demi, nm$X[i] + demi,
                                            nm$Y[i] - nm$taille[i] * u_mm, nm$Y[i] + nm$taille[i] * u_mm)
      }
    # villes affichées : point et place probable de leur nom
    obs <- NULL
    if (villes && a_des(fond$villes)) {
      v_ <- dans(fond$villes)
      xy_ <- sf::st_coordinates(v_)[, 1:2, drop = FALSE]
      if (nrow(xy_)) {
        dl <- pmax(3, nchar(v_$nom)) * taille_villes * 0.35 * u_mm
        obs <- cbind(xy_[, 1] - dl, xy_[, 1] + dl, xy_[, 2] - 1.9 * taille_villes * u_mm,
                     xy_[, 2] + 1.6 * taille_villes * u_mm)
      }
    }
    if (sommets && a_des(fond$sommets)) {
      s_ <- dans(fond$sommets)
      xy_ <- sf::st_coordinates(s_)[, 1:2, drop = FALSE]
      if (nrow(xy_)) {
        dl <- pmax(3, nchar(s_$nom)) * taille_villes * 0.3 * u_mm
        obs <- rbind(obs, cbind(xy_[, 1] - dl, xy_[, 1] + dl,
                                xy_[, 2] - 1.5 * taille_villes * u_mm,
                                xy_[, 2] + 2.6 * taille_villes * u_mm))
      }
    }
    rn <- tryCatch(placer_regions(bb, fond$mnt, u_mm, taille_villes, interdits_r, obs),
                   error = function(e) NULL)
    if (!is.null(rn) && nrow(rn)) {
      p <- p + ggplot2::geom_text(
        data = rn, ggplot2::aes(X, Y, label = nom), size = rn$taille, lineheight = 0.85,
        angle = rn$angle, family = st$police, colour = st$encre,
        alpha = ifelse(rn$rang == 1, 0.75, 0.85), fontface = rn$police, inherit.aes = FALSE)
      # les autres noms (villes, fleuves) s'en écartent
      ev_regions <- do.call(rbind, lapply(seq_len(nrow(rn)), function(i)
        as.matrix(expand.grid(seq(rn$xmin[i], rn$xmax[i], length.out = 6),
                              seq(rn$ymin[i], rn$ymax[i], length.out = 3)))))
      if (requireNamespace("ggrepel", quietly = TRUE))
        lab[[length(lab) + 1]] <- data.frame(nom = "", X = ev_regions[, 1], Y = ev_regions[, 2],
                                             gras = "plain", taille = taille_villes,
                                             coul = st$encre, vj = 0)
    }
  }
  if (length(lab) > 0 && requireNamespace("ggrepel", quietly = TRUE)) {
    # cartouches (échelle, nord, légende) : des points sans texte posés sur
    # toute leur surface, que ggrepel contourne ; un nom de ville proche du
    # bord n'est plus caché sous l'échelle ou la légende
    dx <- dx_bb; dy <- dy_bb
    d <- min(dx, dy); pas <- d / 45
    grille_boite <- function(x1, x2, y1, y2) {
      # pourtour seulement (plus le centre) : un nom ne traverse pas ce
      # pourtour, et ggrepel reste rapide (moins de points à contourner)
      xs <- seq(x1, x2, length.out = max(2, ceiling((x2 - x1) / pas) + 1))
      ys <- seq(y1, y2, length.out = max(2, ceiling((y2 - y1) / pas) + 1))
      g <- unique(rbind(data.frame(X = xs, Y = y1), data.frame(X = xs, Y = y2),
                        data.frame(X = x1, Y = ys), data.frame(X = x2, Y = ys),
                        data.frame(X = (x1 + x2) / 2, Y = (y1 + y2) / 2)))
      data.frame(nom = "", X = g$X, Y = g$Y, gras = "plain", taille = taille_villes,
                 coul = st$encre, vj = 0)
    }
    boites <- list()
    if (echelle) {
      te <- taille_echelle * 0.8; L <- long_km * 1000
      x0 <- if (echelle_a_droite) bb[["xmax"]] - 0.04 * dx - L - debord_echelle(long_km, te, dx) else
        bb[["xmin"]] + 0.04 * dx
      boites$e <- grille_boite(max(bb[["xmin"]], x0 - 0.025 * d * te),
                               min(bb[["xmax"]], x0 + L + debord_echelle(long_km, te, dx)),
                               bb[["ymin"]], bb[["ymin"]] + 0.04 * dy + 4.6 * 0.016 * d * te)
    }
    if (nord) {
      fl <- 0.05 * d
      fx <- if (legende && pos_legende == "haut-droite") bb[["xmin"]] + 0.05 * dx else
        bb[["xmax"]] - 0.05 * dx
      boites$n <- grille_boite(fx - 0.35 * fl, fx + 0.35 * fl,
                               bb[["ymax"]] - 0.05 * dy - 1.4 * fl, bb[["ymax"]] - 0.05 * dy)
    }
    if (!is.null(zone_legende))
      boites$l <- grille_boite(zone_legende[1], zone_legende[2], zone_legende[3], zone_legende[4])
    # limites (zone, départements) et côtes : des points sans texte tout du
    # long, pour que les noms ne chevauchent pas ces traits
    pas_l <- d / 45
    lignes_ev <- list(tryCatch(sf::st_boundary(sf::st_union(suppressWarnings(
      sf::st_simplify(sf::st_geometry(zone), dTolerance = pas_l / 4)))), error = function(e) NULL))
    if (!is.null(lim_d)) lignes_ev <- c(lignes_ev, list(sf::st_geometry(lim_d)))
    lignes_ev <- c(lignes_ev, list(tryCatch(cote_mnt(fond$mnt, pas_l, sf::st_crs(zone)), error = function(e) NULL)))
    pts_ev <- do.call(rbind, lapply(Filter(Negate(is.null), lignes_ev), points_le_long, pas_l, bb))
    if (!is.null(pts_ev) && nrow(pts_ev))
      boites$lignes <- data.frame(nom = "", X = pts_ev[, 1], Y = pts_ev[, 2], gras = "plain",
                                  taille = taille_villes, coul = st$encre, vj = 0, ligne = TRUE)
    lab <- c(lab, boites)
    # colonnes communes à toutes les tables (rbind)
    lab <- lapply(lab, function(d) { if (is.null(d$ligne)) d$ligne <- FALSE; d })
  }
  if (length(lab) > 0 && any(nzchar(do.call(rbind, lab)$nom)))
    p <- poser_etiquettes(p, do.call(rbind, lab))

  avancer(pb)
}, carte)

# Vieillissement, emprise, thème, marquage des couches
etape_finition <- function(carte) evalq({
  # vieillissement de toute la carte, par-dessus tout le reste
  if ((st$vieillissement %||% 0) > 0) {
    tx <- texture_vieillissement(as.numeric(dy_bb /
                                              dx_bb),
                                 st$vieillissement, if (isTRUE(st$ancien)) st$papier else "#EDE1C4",
                                 pliures = isTRUE(pliures),
                                 # 1000 px suffisent (texture floue) ; plus fin en poster
                                 px = if ((px_max %||% 1500) > 1500) 1600 else 1000)
    p <- p + habillage(lapply(tx, function(m) ggplot2::annotation_raster(
      m, xmin = bb[["xmin"]], xmax = bb[["xmax"]], ymin = bb[["ymin"]],
      ymax = bb[["ymax"]], interpolate = TRUE)))
  }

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
                  caption = couper_source(if (isTRUE(source)) sources_ign(fond) else
                    if (is.character(source)) source else NULL)) +
    ggplot2::theme_void(base_size = 10, base_family = st$police) +
    ggplot2::theme(panel.border = ggplot2::element_rect(fill = NA, colour = "grey30",
                                                        linewidth = 0.5),
                   plot.title = ggplot2::element_text(face = "bold", hjust = 0.5,
                                                      margin = ggplot2::margin(t = 4, b = 4)),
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
      plot.title = ggplot2::element_text(face = if (isTRUE(st$sans_gras)) "plain" else "bold",
                                         hjust = 0.5, size = 14,
                                         colour = st$encre, margin = ggplot2::margin(b = 5)),
      plot.caption = ggplot2::element_text(size = 6.5, colour = st$encre, face = "italic",
                                           hjust = 1, margin = ggplot2::margin(t = 3)))
  if (isTRUE(st$sombre))
    # style sombre : fond de page et textes assortis
    p <- p + ggplot2::theme(
      plot.background = ggplot2::element_rect(fill = st$papier, colour = NA),
      plot.margin = ggplot2::margin(7, 7, 5, 7),
      panel.border = ggplot2::element_rect(fill = NA, colour = st$commune, linewidth = 0.6),
      plot.title = ggplot2::element_text(face = "bold", hjust = 0.5, colour = st$encre,
                                         margin = ggplot2::margin(b = 4)),
      plot.caption = ggplot2::element_text(size = 6.5, colour = st$rail, hjust = 1,
                                           margin = ggplot2::margin(t = 3)))
  if (!is.null(couleur_titre))
    p <- p + ggplot2::theme(plot.title = ggplot2::element_text(colour = couleur_titre[1]))
  # taille du titre (1 : 12 pt, 14 pt sur les styles anciens)
  if (!isTRUE(all.equal(taille_titre, 1)))
    p <- p + ggplot2::theme(plot.title = ggplot2::element_text(
      size = (if (isTRUE(st$ancien)) 14 else 12) * taille_titre))
  # proportions et nom de la zone, gardés pour exporter_carte()
  p$fondcarto <- list(ratio = as.numeric(dy_bb /
                                           dx_bb),
                      nom = zone$nom[1], police = st$police,
                      repli = st$repli %||% if (isTRUE(st$ancien)) "serif" else "",
                      papier = if (isTRUE(st$ancien) || isTRUE(st$sombre)) st$papier else "white",
                      appel = appel)
  # couches du fond marquées : celles ajoutées ensuite par l'utilisateur se
  # reconnaissent (reprises dans un poster redessiné)
  for (l in p$layers) l$fondcarto_fond <- TRUE
  p <- remonter_habillage(p)
}, carte)

# --- Habillage toujours au-dessus ---------------------------------------------
# L'échelle, le nord et la légende sont des couches ggplot : une couche ajoutée
# ensuite (carte choroplèthe…) les recouvrirait. On les marque, et à chaque
# « + » sur une carte de plot_carto() on les replace à la fin de la pile.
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
  # « pas de méthode pour 'depth' » : état grid du périphérique perdu (vu
  # dans le panneau Plots sous Windows) ; page neuve et nouvel essai
  ok <- tryCatch({ sans_alerte_police(NextMethod()); TRUE }, error = function(e) {
    if (!grepl("depth", conditionMessage(e))) stop(e)
    FALSE
  })
  if (!ok) {
    grid::grid.newpage()
    sans_alerte_police(ggplot2::ggplot_gtable(ggplot2::ggplot_build(x)) |> grid::grid.draw())
  }
  invisible(x)
}

# Panneau Plots de RStudio, fenêtre graphique de R : le périphérique redessine
# toute la carte (relief, milliers de hachures, d'arbres…) à chaque
# redimensionnement, ce qui est lent, voire fait planter RStudio sur un
# serveur partagé. On calcule une fois l'image à la taille de la fenêtre avec
# ragg, et on affiche cette image, si options(fondcarto.apercu = TRUE) ; sinon
# dessin direct (défaut depuis 0.19.13). Les exports (ggsave, exporter_carte) ne sont pas
# concernés : ils dessinent sur leur propre périphérique.
apercu_ecran <- function(x, forcer = FALSE) {
  if (isTRUE(.memo$dans_apercu)) return(FALSE)
  if (!forcer && (!interactive() || !isTRUE(getOption("fondcarto.apercu", FALSE))))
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
  # aperçu en image, seulement sur demande (options(fondcarto.apercu = TRUE)) :
  # le panneau Plots réagrandit ou réduit l'image sans lissage, ce qui la
  # pixellise quelle que soit la résolution choisie (essais 0.19.9 à 0.19.12).
  # Par défaut, la carte est donc dessinée directement, toujours nette.
  dpi <- getOption("fondcarto.apercu_dpi", 144)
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
  # pdf() ne connaît que ses polices ; cairo_pdf / svg passent par fontconfig
  if (grepl("^pdf$|postscript", dev, ignore.case = TRUE)) return(FALSE)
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
#' Enregistre une carte faite avec [plot_carto()] (éventuellement complétée de
#' vos couches) en PNG, PDF, SVG, JPG ou TIFF, avec une hauteur calculée
#' d'après les proportions de la carte : pas de bandes blanches.
#'
#' @param carte Une carte renvoyée par [plot_carto()].
#' @param fichier Un nom de fichier (`"carte.pdf"`), ou seulement un format
#'   (`"png"`) : le fichier s'appelle alors `carte_<zone>.png`.
#' @param largeur_cm Largeur en cm. Toute la carte (textes, légende,
#'   échelle) est agrandie ou réduite dans les mêmes proportions que
#'   l'aperçu : 50 cm donne la même carte que le zoom, en plus grand.
#' @param hauteur_cm Hauteur en cm ; par défaut, d'après les proportions de
#'   la carte (plus un peu de place pour le titre et une légende du bas).
#' @param dpi Résolution des formats image.
#' @param format Format de poster : `"A0"`, `"A1"`, `"A2"`, `"A3"` ou `"A4"`.
#'   La carte occupe alors toute la feuille, textes, traits et cartouches
#'   agrandis dans les mêmes proportions qu'à l'écran, et le relief est
#'   recalculé plus finement. `largeur_cm` et `hauteur_cm` sont ignorés.
#'   En PNG ou TIFF (300 dpi), l'image a la taille réelle de la feuille ;
#'   en PDF, la carte reste vectorielle et s'agrandit sans perte (imprimer
#'   en « ajuster à la page »).
#' @param orientation `"auto"` (paysage si la carte est plus large que
#'   haute), `"paysage"` ou `"portrait"`.
#' @return Invisiblement, le chemin du fichier.
#' @examples
#' \dontrun{
#' carte <- plot_carto(fond) + ggplot2::geom_sf(data = mes_points)
#' exporter_carte(carte, "png")
#' exporter_carte(carte, "figures/carte.pdf", largeur_cm = 12)
#' exporter_carte(carte, "figures/png")   # nom automatique dans figures/
#' # poster A1 (59,4 x 84,1 cm) à 300 dpi
#' exporter_carte(carte, "poster.png", format = "A1")
#' }
#' @export
exporter_carte <- function(carte, fichier = "png", largeur_cm = 16, hauteur_cm = NULL,
                           dpi = 300, format = NULL,
                           orientation = c("auto", "paysage", "portrait")) {
  orientation <- match.arg(orientation)
  if (!is.null(format))
    return(exporter_poster(carte, fichier, format, orientation, dpi))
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
  # la carte est dessinée à sa largeur de référence (16 cm, celle de
  # l'aperçu) puis agrandie ou réduite d'un seul facteur : à 50 cm, textes,
  # légende et échelle grandissent avec elle, comme dans le zoom de RStudio
  L0 <- 16
  f <- largeur_cm / L0
  if (!is.null(hauteur_cm)) hauteur_cm <- hauteur_cm / f
  largeur_cm <- L0
  if (f > 1.05 && !is.null(info$appel)) {
    # relief recalculé pour environ 150 points par pouce sur le papier
    px_vise <- min(6000, round(largeur_cm * f / 2.54 * 150))
    if (px_vise > (info$appel$px_max %||% 1500)) {
      appel <- info$appel
      appel$px_max <- px_vise
      carte2 <- tryCatch(suppressMessages(do.call(dessiner_fond, appel)), error = function(e) NULL)
      if (!is.null(carte2)) carte <- ajouter_couches_utilisateur(carte, carte2)
    }
  }
  if (is.null(hauteur_cm)) {
    hauteur_cm <- largeur_cm * info$ratio
    if (!is.null(carte$labels$title)) hauteur_cm <- hauteur_cm + 0.8
    if (!is.null(carte$labels$caption))
      hauteur_cm <- hauteur_cm + 0.4 * (1 + lengths(regmatches(carte$labels$caption, gregexpr("\n", carte$labels$caption))))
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
  vectoriel <- ext %in% c("pdf", "svg")
  id <- etape(paste0("Enregistrement de ", basename(fichier), " (", round(largeur_cm * f, 1),
                     " cm", if (!vectoriel) paste0(", ", dpi, " dpi"), ")"))
  ggplot2::ggsave(fichier, carte, width = largeur_cm, height = hauteur_cm, units = "cm",
                  dpi = dpi * f, bg = info$papier %||% "white", limitsize = FALSE,
                  device = if (vectoriel) device_vectoriel(ext))
  if (!is.null(id)) cli::cli_progress_done(id)
  message("Carte enregistr\u00e9e : ", normalizePath(fichier),
          if (vectoriel && abs(f - 1) > 0.05)
            paste0(" (vectorielle, dessin\u00e9e sur ", round(largeur_cm, 1), " cm : imprimer en ",
                   "\u00ab ajuster \u00e0 la page \u00bb pour ", round(largeur_cm * f, 1), " cm)")
          else if (!vectoriel)
            paste0(" (", round(largeur_cm * f / 2.54 * dpi), " x ",
                   round(hauteur_cm * f / 2.54 * dpi), " pixels)"))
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
#' Raccourci pour `plot_carto(get_carto(zone, ...), style = style)`.
#'
#' @param zone Le territoire (voir [get_carto()]).
#' @param ... Arguments passés à [get_carto()] (`communes`, `eau`…).
#' @param style Style passé à [plot_carto()].
#' @return Un objet `ggplot`.
#' @examples
#' \dontrun{
#' carte_rapide(dep("Loire-Atlantique"), communes = TRUE)
#' }
#' @export
carte_rapide <- function(zone, ..., style = "couleur") {
  plot_carto(get_carto(zone, ...), style = style)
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
#' @param style,exag Pour `_relief.tif`, comme dans [plot_carto()].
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
  couches <- c("zone", "communes", "departements", "iris", "eau_lignes", "eau_surfaces",
               "glaciers", "urbain", "routes", "voies_ferrees", "villes", "sommets")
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
#' Les couleurs utilisées par un style de [plot_carto()], à modifier avec son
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
#' [plot_carto()] et [tm_carto()] l'écrivent sous la carte (`source = TRUE`).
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
                            "voies_ferrees", "sommets", "vegetation"), a, logical(1)))) "BD TOPO",
           if (a("iris")) "Contours IRIS",
           if (a("communes") || a("villes") || a("departements") ||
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

# Limites entre polygones voisins (départements) : les contours sans les
# côtes ni le bord extérieur de l'ensemble
limites_internes <- function(x, tol) {
  if (is.null(x) || nrow(x) < 2) return(NULL)
  # limites communes à deux entités, d'après leurs sommets partagés (ADMIN
  # EXPRESS est topologique) : rapide même sur la France entière ; calcul
  # géométrique (lent) seulement en secours
  r <- tryCatch(limites_partagees(x, tol), error = function(e) NULL)
  if (!is.null(r)) return(r)
  tryCatch({
    # contours d'abord allégés (invisible à l'échelle de la carte) : sans
    # cela, une côte très découpée (Bretagne) rend le calcul interminable
    g <- sf::st_make_valid(sf::st_geometry(x))
    g <- sf::st_make_valid(suppressWarnings(sf::st_simplify(g, dTolerance = tol,
                                                            preserveTopology = TRUE)))
    tout <- sf::st_union(g)
    lignes <- sf::st_combine(sf::st_boundary(g))
    ext <- sf::st_buffer(sf::st_boundary(tout), tol * 3, nQuadSegs = 2)
    res <- suppressWarnings(sf::st_difference(lignes, ext))
    if (all(sf::st_is_empty(res))) NULL else sf::st_sf(geometry = res)
  }, error = function(e) NULL)
}

# Petites traverses perpendiculaires le long des voies ferrées (cartes
# anciennes) : un segment tous les `pas` mètres, de longueur `long`
traverses <- function(lignes, pas, long) {
  g <- tryCatch(sf::st_cast(sf::st_line_merge(sf::st_union(sf::st_geometry(lignes))),
                            "LINESTRING"),
                error = function(e) suppressWarnings(sf::st_cast(sf::st_geometry(lignes),
                                                                 "LINESTRING")))
  out <- lapply(g, function(l) {
    xy <- unclass(l)[, 1:2, drop = FALSE]
    if (nrow(xy) < 2) return(NULL)
    d <- c(0, cumsum(sqrt(rowSums(diff(xy)^2))))
    L <- d[length(d)]
    if (L < pas) return(NULL)
    s <- seq(pas / 2, L - pas / 2, by = pas)
    x <- stats::approx(d, xy[, 1], s, ties = mean)$y
    y <- stats::approx(d, xy[, 2], s, ties = mean)$y
    i <- findInterval(s, d, all.inside = TRUE)
    dx <- xy[i + 1, 1] - xy[i, 1]; dy <- xy[i + 1, 2] - xy[i, 2]
    n <- sqrt(dx^2 + dy^2); n[n == 0] <- 1
    px <- -dy / n * long / 2; py <- dx / n * long / 2
    data.frame(x0 = x - px, y0 = y - py, x1 = x + px, y1 = y + py)
  })
  out <- do.call(rbind, out)
  if (is.null(out) || nrow(out) == 0) NULL else out
}

# Noms des plus longs cours d'eau en grandes capitales, lettre par lettre le
# long de leur cours (légèrement courbés, comme sur les cartes murales), posés
# sur la partie la plus droite du cours d'eau, lisibles de gauche à droite
# (style « vidal »). u_mm : mètres de carte par millimètre (carte de 16 cm).
noms_fleuves <- function(rl, n, cote, taille = 4, u_mm = cote / 160, bb = NULL,
                         eviter = NULL) {
  if (is.null(rl) || nrow(rl) == 0 || is.null(rl$nom)) return(NULL)
  rl <- rl[!is.na(rl$nom) & nzchar(rl$nom) & rl$classe %in% c("principal", "riviere"), ]
  # bras principal seulement : les bras autour des îles couperaient le cours
  # en morceaux trop courts pour y écrire le nom (Seine à Paris, Loire à Nantes)
  if (!is.null(rl$bras_principal)) rl <- rl[rl$bras_principal %in% TRUE, ]
  # canaux et aqueducs : pas de nom de fleuve
  rl <- rl[!grepl("^(Canal|Aqueduc|Rigole|Bief|Foss\u00e9|D\u00e9rivation)", rl$nom), ]
  if (nrow(rl) == 0) return(NULL)
  lg <- tapply(as.numeric(sf::st_length(rl)), rl$nom, sum)
  lg <- sort(lg[lg > cote / 8], decreasing = TRUE)
  if (!length(lg)) return(NULL)
  noms <- utils::head(names(lg), n)
  if (!is.null(eviter) && is.null(attr(eviter, "poids")))
    attr(eviter, "poids") <- rep(2, nrow(eviter))
  # chaque nom posé devient un obstacle pour les suivants (poids 100 : deux
  # noms de fleuves ne se croisent jamais, l'un des deux est abandonné)
  out <- vector("list", length(noms))
  for (j in seq_along(noms)) {
  out[j] <- list((function(j) {
    g <- sf::st_geometry(rl[rl$nom == noms[j], ])
    # st_line_merge() n'accepte que des multilignes : un cours d'eau d'un
    # seul tenant (une seule ligne après union) y est d'abord converti
    l <- tryCatch(suppressWarnings(sf::st_cast(sf::st_line_merge(
      sf::st_cast(sf::st_union(g), "MULTILINESTRING")), "LINESTRING")),
                  error = function(e) NULL)
    if (is.null(l) || !length(l)) return(NULL)
    l <- l[which.max(as.numeric(sf::st_length(l)))]
    xy <- sf::st_coordinates(l)[, 1:2, drop = FALSE]
    if (nrow(xy) < 2) return(NULL)
    d <- c(0, cumsum(sqrt(rowSums(diff(xy)^2))))
    L <- max(d)
    if (L <= 0) return(NULL)
    # tracé rééchantillonné puis lissé : le nom suit les grandes courbes du
    # cours d'eau, pas ses méandres
    t <- seq(0, L, length.out = 600)
    px <- stats::approx(d, xy[, 1], t, ties = mean)$y
    py <- stats::approx(d, xy[, 2], t, ties = mean)$y
    nom <- toupper(sub("^(la |le |les |l')", "", noms[j], ignore.case = TRUE))
    lettres <- strsplit(nom, "")[[1]]
    tl <- min(taille, 4.4) * pmax(1.05, 1.5 - 0.1 * (j - 1))
    # chasse des capitales étroites, lettres un peu espacées
    larg <- ifelse(lettres == " ", 0.45, ifelse(lettres %in% c("I", "J", "'"), 0.4, 0.68)) *
      tl * 0.95 * u_mm
    Ltxt <- sum(larg)
    if (Ltxt > 0.95 * L) return(NULL)
    fen <- max(3, round(600 * min(0.6, Ltxt * 0.6 / L)))
    lis <- function(v) {
      k <- stats::filter(v, rep(1 / fen, fen), sides = 2)
      k[is.na(k)] <- v[is.na(k)]
      as.numeric(k)
    }
    sx <- lis(px); sy <- lis(py)
    # partie la plus droite, à l'écart des extrémités
    cand <- seq(max(0.12, Ltxt / 2 / L + 0.02), min(0.88, 1 - Ltxt / 2 / L - 0.02),
                length.out = 15)
    if (any(!is.finite(cand)) || length(cand) < 1) return(NULL)
    pos <- function(s) cbind(stats::approx(t, sx, s, rule = 2)$y,
                             stats::approx(t, sy, s, rule = 2)$y)
    # meilleure place : partie droite du cours, plutôt horizontale (un nom
    # presque vertical se lit mal), et loin des bords de la carte
    marge <- 1.2 * Ltxt / 2 + 3 * tl * u_mm
    # score de chaque place, au-dessus (1) ou au-dessous (2) du cours d'eau
    droit <- t(vapply(cand, function(f) {
      e <- pos(c(f * L - Ltxt / 2, f * L + Ltxt / 2))
      if (e[2, 1] < e[1, 1]) e <- e[2:1, ]
      corde <- sqrt(sum((e[2, ] - e[1, ])^2))
      s <- corde / Ltxt - 1.5 * abs((e[2, 2] - e[1, 2]) / max(corde, 1e-9))^2
      m <- colMeans(e)
      if (!is.null(bb) &&
          (m[1] < bb[["xmin"]] + marge || m[1] > bb[["xmax"]] - marge ||
           m[2] < bb[["ymin"]] + 0.6 * marge || m[2] > bb[["ymax"]] - 0.6 * marge)) s <- s - 100
      s <- c(s, s)
      if (!is.null(eviter) && nrow(eviter)) {
        # loin des villes et des sommets, dont le nom serait caché : points
        # tombant dans le rectangle du nom (élargi de la place d'un nom de ville)
        dr <- (e[2, ] - e[1, ]) / max(corde, 1e-9); nr <- c(-dr[2], dr[1])
        uu_ <- (eviter[, 1] - m[1]) * dr[1] + (eviter[, 2] - m[2]) * dr[2]
        vv_ <- (eviter[, 1] - m[1]) * nr[1] + (eviter[, 2] - m[2]) * nr[2]
        pad <- 2.5 * tl * u_mm
        dans_u <- abs(uu_) < Ltxt / 2 + pad
        haut <- (1.4 * tl + 1.2) * u_mm + pad / 2
        # villes, sommets, cartouches : 2 par point (au plus 40) ; limites :
        # 0,3 par point (au plus 3)
        poids <- if (is.null(attr(eviter, "poids"))) rep(2, nrow(eviter)) else attr(eviter, "poids")
        haut_1 <- dans_u & vv_ > -pad / 3 & vv_ < haut
        haut_2 <- dans_u & vv_ < pad / 3 & vv_ > -haut
        lim <- poids < 1
        fort <- poids >= 100
        s[1] <- s[1] - min(40, sum(poids[haut_1 & !lim & !fort])) -
          min(3, sum(poids[haut_1 & lim])) - 100 * any(haut_1 & fort)
        s[2] <- s[2] - min(40, sum(poids[haut_2 & !lim & !fort])) -
          min(3, sum(poids[haut_2 & lim])) - 100 * any(haut_2 & fort)
      }
      s[2] <- s[2] - 0.05                      # à égalité : au-dessus
      s
    }, numeric(2)))
    if (max(droit) < -50) return(NULL)         # nom qui sortirait de la carte
    k_best <- which(droit == max(droit), arr.ind = TRUE)[1, ]
    f <- cand[k_best[1]]
    cote_nom <- if (k_best[2] == 1) 1 else -1
    # courbe douce : parabole ajustée au cours d'eau dans le repère de la
    # corde du nom, avec une flèche limitée (nom « légèrement » courbé)
    e <- pos(c(f * L - Ltxt / 2, f * L + Ltxt / 2))
    if (e[2, 1] < e[1, 1]) e <- e[2:1, ]               # lu de gauche à droite
    ctr <- colMeans(e)
    th <- atan2(e[2, 2] - e[1, 2], e[2, 1] - e[1, 1])
    dir <- c(cos(th), sin(th)); nrm <- c(-sin(th), cos(th))
    sel <- t >= f * L - 0.6 * Ltxt & t <= f * L + 0.6 * Ltxt
    u <- (px[sel] - ctr[1]) * dir[1] + (py[sel] - ctr[2]) * dir[2]
    v <- (px[sel] - ctr[1]) * nrm[1] + (py[sel] - ctr[2]) * nrm[2]
    h <- Ltxt / 2
    cf <- if (sum(sel) >= 5) stats::coef(stats::lm(v ~ I(u^2) + u)) else c(0, 0, 0)
    cf[is.na(cf)] <- 0
    # méandres qui s'écartent de la courbe douce vers le nom : le nom est
    # éloigné d'autant (en mm sur une carte de 16 cm), pour ne pas mordre
    # sur le trait
    ecart <- 0
    if (sum(sel) >= 5) {
      dans_nom <- abs(u) <= h * 1.3
      if (any(dans_nom)) {
        fit <- cf[1] + cf[2] * u^2 + cf[3] * u
        ecart <- max(0, cote_nom * (v - fit)[dans_nom]) / u_mm
      }
    }
    a2 <- max(-0.1 * Ltxt / h^2, min(0.1 * Ltxt / h^2, cf[2]))
    b1 <- max(-0.15, min(0.15, cf[3]))
    c0 <- max(-0.3 * Ltxt, min(0.3 * Ltxt, cf[1]))
    uu <- seq(-1.6 * h, 1.6 * h, length.out = 800)
    vv <- c0 + b1 * uu + a2 * uu^2
    arc <- c(0, cumsum(sqrt(diff(uu)^2 + diff(vv)^2)))
    arc <- arc - stats::approx(uu, arc, 0)$y
    centres <- cumsum(larg) - larg / 2 - Ltxt / 2
    ul <- stats::approx(arc, uu, centres, rule = 2)$y
    # au-dessus du cours d'eau, pas sur lui : décalé d'un peu plus d'une
    # demi-hauteur de lettre (et de la demi-épaisseur du trait)
    vl <- c0 + b1 * ul + a2 * ul^2 + cote_nom * (0.5 * tl + 1.2) * u_mm
    pt <- cbind(ctr[1] + ul * dir[1] + vl * nrm[1], ctr[2] + ul * dir[2] + vl * nrm[2])
    ang <- pmax(-90, pmin(90, (th + atan(b1 + 2 * a2 * ul)) * 180 / pi))   # jamais à l'envers
    # courbe de base (sur le cours d'eau) gardée pour le dessin : les lettres
    # y sont placées au moment du dessin, d'après leur vraie largeur
    uc <- seq(-1.6 * h, 1.6 * h, length.out = 120)
    vc <- c0 + b1 * uc + a2 * uc^2
    res <- data.frame(nom = lettres, X = pt[, 1], Y = pt[, 2], angle = ang, rang = j,
                      taille = tl, mot = j)
    attr(res, "courbe") <- list(x = ctr[1] + uc * dir[1] + vc * nrm[1],
                                y = ctr[2] + uc * dir[2] + vc * nrm[2],
                                texte = nom, taille = tl, cote = cote_nom,
                                ecart = ecart)
    res
  })(j))
  if (!is.null(out[[j]])) {
    o <- out[[j]]
    nouv <- cbind(o$X, o$Y)
    pa <- c(if (is.null(eviter)) numeric(0) else attr(eviter, "poids"), rep(100, nrow(nouv)))
    eviter <- rbind(if (is.null(eviter)) NULL else as.matrix(eviter[, 1:2, drop = FALSE]), nouv)
    attr(eviter, "poids") <- pa
  }
  }
  out <- Filter(Negate(is.null), out)
  courbes <- lapply(out, attr, "courbe")
  out <- do.call(rbind, out)
  if (is.null(out) || nrow(out) == 0) return(NULL)
  out <- out[out$nom != " ", ]
  attr(out, "courbes") <- courbes
  out
}

# Noms des fleuves dessinés le long de leur courbe : grob dont les lettres
# sont placées au moment du dessin, en millimètres, d'après leur vraie
# largeur dans la police utilisée. L'espacement reste juste quelle que soit
# la taille de la figure (vignette, panneau Plots, export).
fleuves_grob <- function(courbes, bb, police = "", encre = "black", alpha = 0.92) {
  grid::gTree(courbes = courbes, bb = bb,
              sans_gras = police %in% c("Patrick Hand", "IM FELL English"),
              gp = grid::gpar(fontfamily = police, fontface = "bold", col = encre,
                              alpha = alpha),
              cl = "fondcarto_fleuves")
}

#' @importFrom grid makeContent
#' @export
makeContent.fondcarto_fleuves <- function(x) {
  bb <- x$bb
  wmm <- grid::convertWidth(grid::unit(1, "npc"), "mm", valueOnly = TRUE)
  hmm <- grid::convertHeight(grid::unit(1, "npc"), "mm", valueOnly = TRUE)
  if (!is.finite(wmm) || wmm <= 0) return(x)
  enfants <- lapply(x$courbes, function(cb) {
    cx <- (cb$x - bb[["xmin"]]) / (bb[["xmax"]] - bb[["xmin"]]) * wmm
    cy <- (cb$y - bb[["ymin"]]) / (bb[["ymax"]] - bb[["ymin"]]) * hmm
    arc <- c(0, cumsum(sqrt(diff(cx)^2 + diff(cy)^2)))
    if (max(arc) <= 0) return(NULL)
    lettres <- strsplit(cb$texte, "")[[1]]
    fs <- cb$taille * ggplot2::.pt
    if (isTRUE(x$sans_gras)) fs <- fs * 1.1
    larg_de <- function(fs) vapply(lettres, function(l) grid::convertWidth(
      grid::grobWidth(grid::textGrob(if (l == " ") "n" else l, gp = grid::gpar(fontsize = fs))),
      "mm", valueOnly = TRUE), numeric(1))
    larg <- larg_de(fs)
    em <- fs / 72.27 * 25.4
    larg <- larg + 0.12 * em                      # capitales un peu espacées
    tot <- sum(larg)
    if (tot > 0.9 * max(arc)) {                   # trop long : plus petit
      k <- 0.9 * max(arc) / tot
      if (k < 0.6) return(NULL)
      fs <- fs * k; em <- em * k; larg <- larg * k; tot <- tot * k
    }
    s <- max(arc) / 2 + cumsum(larg) - larg / 2 - tot / 2
    px <- stats::approx(arc, cx, s)$y; py <- stats::approx(arc, cy, s)$y
    d <- 0.01 * max(arc)
    tx <- stats::approx(arc, cx, pmin(s + d, max(arc)))$y - stats::approx(arc, cx, pmax(s - d, 0))$y
    ty <- stats::approx(arc, cy, pmin(s + d, max(arc)))$y - stats::approx(arc, cy, pmax(s - d, 0))$y
    nt <- sqrt(tx^2 + ty^2); nt[nt == 0] <- 1
    # au-dessus du cours d'eau : décalé d'une demi-hauteur de lettre et un peu plus
    dec <- 0.5 * 0.72 * em + 1.1 + min(2 * em, (cb$ecart %||% 0) * wmm / 160)
    dec <- dec * (cb$cote %||% 1)
    px <- px - ty / nt * dec; py <- py + tx / nt * dec
    garde <- lettres != " "
    rot <- pmax(-90, pmin(90, atan2(ty, tx) * 180 / pi))[garde]
    lettre <- function(ex) grid::textGrob(
      lettres[garde], x = grid::unit(px[garde] + ex * cos(rot * pi / 180), "mm"),
      y = grid::unit(py[garde] + ex * sin(rot * pi / 180), "mm"), rot = rot,
      gp = grid::gpar(fontsize = fs))
    # police sans gras (Patrick Hand) : lettres simples, un peu plus grandes
    # (le gras imité par lettres redoublées faisait des pâtés)
    lettre(0)
  })
  enfants <- Filter(Negate(is.null), enfants)
  grid::setChildren(x, do.call(grid::gList, enfants))
}

# Parallèles et méridiens ronds dans l'emprise (3 à 8 lignes environ dans
# chaque sens), en coordonnées de la carte
graticule_lignes <- function(bb) {
  crs <- sf::st_crs(bb)
  if (is.na(crs)) return(NULL)
  tryCatch({
    ll <- sf::st_bbox(sf::st_transform(sf::st_as_sfc(bb), 4326))
    pas_possibles <- c(5, 2, 1, 1 / 2, 1 / 3, 1 / 4, 1 / 6, 1 / 12, 1 / 20, 1 / 30, 1 / 60)
    choisir <- function(etendue) {
      p <- pas_possibles[which(etendue / pas_possibles >= 3)[1]]
      if (is.na(p)) 1 / 60 else p
    }
    plon <- choisir(ll[["xmax"]] - ll[["xmin"]]); plat <- choisir(ll[["ymax"]] - ll[["ymin"]])
    lons <- seq(ceiling(ll[["xmin"]] / plon), floor(ll[["xmax"]] / plon)) * plon
    lats <- seq(ceiling(ll[["ymin"]] / plat), floor(ll[["ymax"]] / plat)) * plat
    ys <- seq(ll[["ymin"]] - 1, ll[["ymax"]] + 1, length.out = 100)
    xs <- seq(ll[["xmin"]] - 1, ll[["xmax"]] + 1, length.out = 100)
    lignes <- c(lapply(lons, function(x) sf::st_linestring(cbind(x, ys))),
                lapply(lats, function(y) sf::st_linestring(cbind(xs, y))))
    if (!length(lignes)) return(NULL)
    g <- sf::st_transform(sf::st_sfc(lignes, crs = 4326), crs)
    g <- suppressWarnings(sf::st_crop(g, bb))
    g <- g[!sf::st_is_empty(g)]
    if (!length(g)) NULL else sf::st_sf(geometry = g)
  }, error = function(e) NULL)
}

# Contour d'une zone séparé en partie côtière (le long de la mer, d'après les
# trous du MNT) et partie terrestre
trait_cote <- function(zone, mnt, tol) {
  bord <- sf::st_boundary(sf::st_union(suppressWarnings(
    sf::st_simplify(sf::st_geometry(zone), dTolerance = tol, preserveTopology = TRUE))))
  if (is.null(mnt)) return(list(terre = sf::st_sf(geometry = bord), cote = NULL))
  res <- tryCatch({
    r <- mnt
    f <- max(1, round(max(terra::ncol(r), terra::nrow(r)) / 500))
    if (f > 1) r <- terra::aggregate(r, fact = f, fun = "max", na.rm = TRUE)
    m <- terra::ifel(is.na(r), 1, NA)
    if (all(is.na(terra::values(m, mat = FALSE)))) stop("pas de mer")
    mer <- sf::st_as_sf(terra::as.polygons(m, dissolve = TRUE))
    mer <- sf::st_union(sf::st_set_crs(sf::st_geometry(mer), sf::st_crs(zone)))
    mer <- suppressWarnings(sf::st_simplify(mer, dTolerance = max(terra::res(r))))
    mer <- sf::st_buffer(mer, max(terra::res(r)) * 1.5 + tol * 3, nQuadSegs = 2)
    cote <- suppressWarnings(sf::st_intersection(bord, mer))
    terre <- suppressWarnings(sf::st_difference(bord, mer))
    list(terre = if (length(terre) && !all(sf::st_is_empty(terre))) sf::st_sf(geometry = terre),
         cote = if (length(cote) && !all(sf::st_is_empty(cote))) sf::st_sf(geometry = cote))
  }, error = function(e) list(terre = sf::st_sf(geometry = bord), cote = NULL))
  res
}

# Bornes des teintes adaptées au territoire (style « vidal ») : les bornes
# murales 200 et 500 m, plus 1000 et 2000 m en montagne ; sur un territoire plus bas, des
# valeurs rondes proches des 40e et 80e centiles des altitudes,
# pour que la plaine ne soit pas verte partout
bornes_territoire <- function(mnt, defaut = c(0, 200, 500), n_max = 3) {
  q <- tryCatch(as.numeric(terra::global(mnt, function(v)
    stats::quantile(v[v > 0], c(0.4, 0.8, 0.95), na.rm = TRUE))), error = function(e) NULL)
  if (is.null(q) || any(!is.finite(q))) return(defaut)
  if (q[2] >= defaut[3]) {
    # montagne : deux classes de plus au-dessus de 1000 et 2000 m (si la
    # palette du style les prévoit), sinon tout serait d'une seule teinte
    b <- defaut
    if (q[3] >= 1000) b <- c(b, 1000)
    if (q[3] >= 2000) b <- c(b, 2000)
    return(b[seq_len(min(length(b), max(n_max, length(defaut))))])
  }
  rond <- function(x) {
    p <- 10^floor(log10(max(x, 1)))
    cands <- p * c(1, 1.5, 2, 2.5, 3, 4, 5, 6, 8, 10)
    cands[which.min(abs(cands - x))]
  }
  b2 <- rond(q[1]); b3 <- rond(q[2])
  if (b3 <= b2) b3 <- rond(b2 * 1.6)
  c(0, b2, b3)
}

# Mention des sources sur deux lignes si elle est longue (sinon elle déborde
# de la carte sur une figure étroite)
couper_source <- function(txt) {
  if (is.null(txt) || nchar(txt[1]) <= 75) return(txt)
  sub(" ; ", "\n", txt[1], fixed = TRUE)
}

# Points régulièrement espacés (tous les `pas` mètres) le long de lignes,
# gardés dans l'emprise
points_le_long <- function(g, pas, bb) {
  g <- suppressWarnings(sf::st_cast(sf::st_cast(g, "MULTILINESTRING"), "LINESTRING"))
  g <- g[as.numeric(sf::st_length(g)) > pas]
  if (!length(g)) return(NULL)
  xy <- sf::st_coordinates(sf::st_line_sample(g, density = 1 / pas))[, 1:2, drop = FALSE]
  xy[xy[, 1] > bb[["xmin"]] & xy[, 1] < bb[["xmax"]] &
       xy[, 2] > bb[["ymin"]] & xy[, 2] < bb[["ymax"]], , drop = FALSE]
}

# Trait de côte d'après le MNT (limite des cases sans altitude = la mer),
# calculé sur un MNT réduit
cote_mnt <- function(mnt, tol, crs) {
  if (is.null(mnt)) return(NULL)
  r <- mnt
  f <- max(1, round(max(terra::ncol(r), terra::nrow(r)) / 300))
  if (f > 1) r <- terra::aggregate(r, fact = f, fun = "max", na.rm = TRUE)
  m <- terra::ifel(is.na(r), 1, NA)
  if (all(is.na(terra::values(m, mat = FALSE)))) return(NULL)
  mer <- sf::st_as_sf(terra::as.polygons(m, dissolve = TRUE))
  mer <- sf::st_union(sf::st_set_crs(sf::st_geometry(mer), crs))
  mer <- suppressWarnings(sf::st_simplify(mer, dTolerance = tol / 2))
  # sans le bord de l'emprise (la mer touche le cadre)
  e <- as.vector(terra::ext(r))
  cadre <- sf::st_boundary(sf::st_as_sfc(sf::st_bbox(c(xmin = e[1], ymin = e[3], xmax = e[2], ymax = e[4]),
                                                    crs = sf::st_crs(mer))))
  suppressWarnings(sf::st_difference(sf::st_boundary(mer),
                                     sf::st_buffer(cadre, max(terra::res(r)) * 1.5)))
}


# Hachures du relief dessinées une fois en image transparente (ragg), à la
# taille d'une carte de 16 cm (mêmes épaisseurs qu'en vectoriel), environ
# 2 400 px de large : la carte s'affiche ensuite aussi vite qu'un relief
# ombré. NULL sans ragg (repli : segments).
raster_hachures <- function(ha, e, encre, k = 1, px = 1500, fond_img = NULL) {
  if (!requireNamespace("ragg", quietly = TRUE) || is.null(ha) || !nrow(ha)) return(NULL)
  ratio <- (e[4] - e[3]) / (e[2] - e[1])
  if (!is.finite(ratio) || ratio <= 0) return(NULL)
  larg_in <- 16 / 2.54
  res <- px / larg_in
  # le hasard de l'utilisateur n'est pas touché (le périphérique en tire)
  graine <- if (exists(".Random.seed", globalenv())) get(".Random.seed", globalenv()) else NULL
  on.exit(if (!is.null(graine)) assign(".Random.seed", graine, globalenv()), add = TRUE)
  tryCatch({
    ecran <- grDevices::dev.cur()
    cap <- ragg::agg_capture(width = larg_in, height = larg_in * ratio, units = "in",
                             res = res, background = if (is.null(fond_img)) "transparent" else "white")
    dev_img <- grDevices::dev.cur()
    on.exit({
      if (dev_img %in% grDevices::dev.list()) grDevices::dev.off(dev_img)
      if (ecran > 1 && ecran %in% grDevices::dev.list() && grDevices::dev.cur() != ecran)
        grDevices::dev.set(ecran)
    }, add = TRUE)
    # graphiques de base (pas grid) : l'état grid du panneau Plots n'est
    # jamais touché
    graphics::par(mar = c(0, 0, 0, 0), xaxs = "i", yaxs = "i")
    graphics::plot.new()
    graphics::plot.window(xlim = e[1:2], ylim = e[3:4])
    if (!is.null(fond_img))
      graphics::rasterImage(grDevices::as.raster(fond_img), e[1], e[3], e[2], e[4], interpolate = TRUE)
    for (cl in 1:4) {
      d <- ha[ha$classe == cl, ]
      if (!nrow(d)) next
      graphics::segments(d$x0, d$y0, d$x1, d$y1,
                         col = grDevices::adjustcolor(encre, c(0.35, 0.55, 0.75, 0.9)[cl]),
                         lwd = c(0.08, 0.13, 0.2, 0.28)[cl] * k * ggplot2::.pt, lend = "round")
    }
    cap(native = FALSE)
  }, error = function(err) NULL)
}


# --- Posters ---------------------------------------------------------------------

.formats_papier <- list(A0 = c(84.1, 118.9), A1 = c(59.4, 84.1), A2 = c(42, 59.4),
                        A3 = c(29.7, 42), A4 = c(21, 29.7))

# Carte sur une feuille A0…A4 : dessinée à sa taille habituelle (16 cm de
# large environ), puis agrandie d'un seul facteur (images : résolution
# multipliée d'autant ; PDF : vectoriel). Le relief est recalculé plus fin.
exporter_poster <- function(carte, fichier, format, orientation = "auto", dpi = 300) {
  format <- toupper(format)
  if (!format %in% names(.formats_papier))
    stop("format doit \u00eatre ", paste(names(.formats_papier), collapse = ", "), ".",
         call. = FALSE)
  info <- carte$fondcarto %||% list(ratio = 1, nom = "carte")
  dims <- .formats_papier[[format]]
  paysage <- if (orientation == "auto") (info$ratio %||% 1) < 1.2 else orientation == "paysage"
  W <- if (paysage) dims[2] else dims[1]
  H <- if (paysage) dims[1] else dims[2]
  formats <- c("png", "pdf", "svg", "jpg", "jpeg", "tiff")
  if (tolower(basename(fichier)) %in% formats) {
    nom <- gsub("-+", "_", gsub("[^a-z0-9]+", "-", tolower(normaliser_fichier(info$nom))))
    auto <- paste0("poster_", format, "_", gsub("^_|_$", "", nom), ".", tolower(basename(fichier)))
    fichier <- if (dirname(fichier) == ".") auto else file.path(dirname(fichier), auto)
  }
  ext <- tolower(tools::file_ext(fichier))
  if (!ext %in% formats)
    stop("Format non reconnu : ", fichier, " (", paste(formats, collapse = ", "), ")",
         call. = FALSE)
  vectoriel <- ext %in% c("pdf", "svg")
  # relief recalculé pour environ 150 points par pouce sur la feuille
  appel <- info$appel
  px_vise <- min(6000, round(W / 2.54 * 150))
  if (!is.null(appel) && px_vise > (appel$px_max %||% 1500)) {
    mnt <- appel$fond$mnt
    if (!is.null(mnt)) {
      cases <- max(terra::ncol(mnt), terra::nrow(mnt))
      if (cases < 0.6 * px_vise) {
        res <- appel$fond$infos$res_mnt
        cote_km <- cases * (res %||% 75) / 1000
        conseil <- if (cote_km < 20) 5 else 25
        if (is.null(res) || res > conseil)
          message("Relief : ", cases, " cases de ", res %||% "?", " m pour un poster ", format,
                  " (environ ", px_vise, " pixels utiles). Pour un relief plus net, refaites le fond ",
                  "avec get_carto(..., res_mnt = ", conseil, ") (plus long \u00e0 t\u00e9l\u00e9charger).")
      }
    }
    appel$px_max <- px_vise
    carte2 <- tryCatch(suppressMessages(do.call(dessiner_fond, appel)), error = function(e) NULL)
    if (!is.null(carte2)) carte <- ajouter_couches_utilisateur(carte, carte2)
  }
  # dessin à la taille habituelle (16 cm de large), agrandi d'un seul facteur
  f <- W / 16
  dir.create(dirname(fichier), recursive = TRUE, showWarnings = FALSE)
  id <- etape(paste0("Poster ", format, " (", W, " x ", H, " cm",
                     if (!vectoriel) paste0(", ", dpi, " dpi"), ") : ", basename(fichier)))
  fond_page <- info$papier %||% "white"
  if (vectoriel) {
    ggplot2::ggsave(fichier, carte, width = W / f, height = H / f, units = "cm",
                    bg = fond_page, limitsize = FALSE, device = device_vectoriel(ext))
  } else {
    ggplot2::ggsave(fichier, carte, width = W / f, height = H / f, units = "cm",
                    dpi = dpi * f, bg = fond_page, limitsize = FALSE)
  }
  if (!is.null(id)) cli::cli_progress_done(id)
  message("Poster ", format, " enregistr\u00e9 : ", normalizePath(fichier),
          if (vectoriel) " (vectoriel : imprimer en \u00ab ajuster \u00e0 la page \u00bb)" else
            paste0(" (", round(W / 2.54 * dpi), " x ", round(H / 2.54 * dpi), " pixels)"))
  invisible(fichier)
}

# Carte redessinée (poster) + couches et réglages que l'utilisateur avait
# ajoutés à la carte d'origine (couches sans la marque fondcarto_fond)
ajouter_couches_utilisateur <- function(origine, nouvelle) {
  a_soi <- vapply(origine$layers, function(l) isTRUE(tryCatch(l$fondcarto_fond,
                                                             error = function(e) NULL)), TRUE)
  for (l in origine$layers[!a_soi]) nouvelle <- nouvelle + l
  for (sc in origine$scales$scales)
    if (!nouvelle$scales$has_scale(sc$aesthetics)) nouvelle$scales$add(sc)
  nouvelle$labels <- utils::modifyList(nouvelle$labels, origine$labels)
  nouvelle$theme <- origine$theme
  nouvelle$fondcarto <- origine$fondcarto
  nouvelle
}

# PDF/SVG avec cairo (polices des styles incluses) quand R le permet
device_vectoriel <- function(ext) {
  if (!isTRUE(capabilities("cairo"))) return(NULL)
  if (ext == "pdf") grDevices::cairo_pdf else if (ext == "svg") grDevices::svg else NULL
}

# Place à droite de la barre d'échelle pour son libellé (« 20 km », ancré
# aux 35 % de sa largeur) plus une petite marge, en unités de carte (carte
# de 16 cm : 1 mm = largeur / 160)
debord_echelle <- function(long_km, taille, dx) {
  n <- nchar(paste(format(long_km), "km"))
  (0.65 * n * 0.55 * 3.2 + 2.5) * taille * dx / 160
}

# Traits partagés par au moins deux polygones : sommets communs (à 10 cm
# près), gardés une seule fois (par l'entité de plus petit rang)
limites_partagees <- function(x, tol) {
  xy <- sf::st_coordinates(suppressWarnings(sf::st_cast(sf::st_geometry(x), "MULTIPOLYGON")))
  ent <- xy[, "L3"]
  anneau <- xy[, "L3"] * 1e6 + xy[, "L2"] * 1e3 + xy[, "L1"]
  key <- round(xy[, 1] * 10) * 1e8 + round(xy[, 2] * 10)
  kid <- match(key, unique(key))
  u <- !duplicated(kid * 1e4 + ent)
  n_prop <- tabulate(kid[u], nbins = max(kid))
  o <- order(kid[u], ent[u])
  k_u <- kid[u][o]; e_u <- ent[u][o]
  min_prop <- numeric(max(kid)); min_prop[k_u[!duplicated(k_u)]] <- e_u[!duplicated(k_u)]
  garde <- n_prop[kid] >= 2 & min_prop[kid] == ent
  n <- nrow(xy)
  seg <- garde[-n] & garde[-1] & anneau[-n] == anneau[-1]
  r <- rle(c(seg, FALSE))
  fin <- cumsum(r$lengths); debut <- fin - r$lengths + 1
  lignes <- lapply(which(r$values), function(k)
    sf::st_linestring(xy[debut[k]:(fin[k] + 1), 1:2, drop = FALSE]))
  if (!length(lignes)) return(NULL)
  g <- sf::st_sfc(lignes, crs = sf::st_crs(x))
  sf::st_sf(geometry = suppressWarnings(sf::st_simplify(g, dTolerance = tol)))
}
