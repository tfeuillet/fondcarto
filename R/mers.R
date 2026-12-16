
# Noms des mers et golfes (cartes murales) : quelques points d'ancrage
# possibles par mer, en lon/lat ; on garde, dans l'emprise, celui qui est le
# plus au large (le plus entouré de mer d'après le MNT). Grandes mers en
# capitales espacées, golfes et baies en italique.
.mers <- data.frame(
  nom = c(rep("MANCHE", 7), rep("MER DU NORD", 3), rep("OC\u00c9AN ATLANTIQUE", 8),
          rep("Golfe de Gascogne", 3), rep("MER M\u00c9DITERRAN\u00c9E", 8),
          rep("Golfe du Lion", 3), rep("Baie de Seine", 3),
          rep("Baie du Mont-Saint-Michel", 2), rep("OC\u00c9AN INDIEN", 3),
          rep("MER DES CARA\u00cfBES", 2)),
  lon = c(-5, -3.5, -2.5, -1.2, 0, 0.8, -2, 2.3, 2.8, 3,
          -6, -5, -4, -3.5, -5.5, -6.5, -5.2, -4.2, -2.5, -2, -1.8,
          5, 6.5, 7.5, 4.5, 8.5, 5.5, 6.2, 4.2, 3.8, 4, 3.4, -0.5, -0.2, 0,
          -1.75, -1.65, 55.2, 55.9, 54.9, -61.5, -61.3),
  lat = c(49.3, 49.2, 49.9, 49.85, 49.9, 50.15, 50.3, 51.3, 51.5, 52,
          48.3, 47.5, 46.5, 45.5, 46, 46.8, 45.3, 44.6, 45.5, 44.5, 43.9,
          42.6, 42.8, 43.2, 42.8, 42.3, 42.2, 42.5, 42.2, 43.1, 43.3, 42.9, 49.45, 49.5, 49.45,
          48.68, 48.72, -21.5, -21.1, -21.2, 15.5, 14.2),
  grand = c(rep(TRUE, 7), rep(TRUE, 3), rep(TRUE, 8), rep(FALSE, 3), rep(TRUE, 8),
            rep(FALSE, 3), rep(FALSE, 3), rep(FALSE, 2), rep(TRUE, 3), rep(TRUE, 2)),
  stringsAsFactors = FALSE)

noms_mers <- function(bb, mnt) {
  if (is.null(mnt)) return(NULL)
  crs <- sf::st_crs(bb)
  xy <- tryCatch(sf::sf_project("EPSG:4326", crs$wkt, cbind(.mers$lon, .mers$lat)),
                 error = function(e) NULL)
  if (is.null(xy)) return(NULL)
  dx <- bb[["xmax"]] - bb[["xmin"]]; dy <- bb[["ymax"]] - bb[["ymin"]]
  cote <- max(dx, dy)
  dans <- xy[, 1] > bb[["xmin"]] + 0.1 * dx & xy[, 1] < bb[["xmax"]] - 0.1 * dx &
    xy[, 2] > bb[["ymin"]] + 0.1 * dy & xy[, 2] < bb[["ymax"]] - 0.1 * dy
  # baies et golfes seulement sur une carte assez détaillée
  dans <- dans & (.mers$grand | cote < 250000) & !(.mers$grand & cote < 40000)
  if (!any(dans)) return(NULL)
  r <- 0.07 * cote
  ang <- seq(0, 2 * pi, length.out = 17)[-17]
  score <- rep(-1, nrow(.mers))
  for (i in which(dans)) {
    pts <- rbind(xy[i, ], cbind(xy[i, 1] + r * cos(ang), xy[i, 2] + r * sin(ang)),
                 cbind(xy[i, 1] + r / 2 * cos(ang), xy[i, 2] + r / 2 * sin(ang)))
    v <- terra::extract(mnt, pts)[, 1]
    if (!is.na(v[1])) next                       # le point lui-m\u00eame doit \u00eatre en mer
    score[i] <- mean(is.na(v))
  }
  ok <- score >= 0.75
  if (!any(ok)) return(NULL)
  # tous les ancrages en mer sont gardés : la place du nom (sa largeur
  # réelle) est vérifiée au dessin, par placer_mers()
  d <- data.frame(nom = .mers$nom, X = xy[, 1], Y = xy[, 2], grand = .mers$grand,
                  score = score)[ok, ]
  d[order(-d$score), ]
}

# Choisit, pour chaque mer, une place où tout le nom tient en mer : ancrage,
# petit décalage, taille (100 % à 40 %) et, pour les noms de deux mots,
# une ou deux lignes. `interdits` : rectangles (xmin, xmax, ymin, ymax) à
# éviter (légende, échelle). Renvoie une ligne par ligne de texte.
placer_mers <- function(d, bb, mnt, u_mm, taille, interdits = list()) {
  if (is.null(d) || !nrow(d)) return(NULL)
  dx <- bb[["xmax"]] - bb[["xmin"]]; dy <- bb[["ymax"]] - bb[["ymin"]]
  cote <- max(dx, dy)
  en_mer <- function(px, py) {
    if (any(px < bb[["xmin"]] + 0.02 * dx | px > bb[["xmax"]] - 0.02 * dx |
            py < bb[["ymin"]] + 0.02 * dy | py > bb[["ymax"]] - 0.02 * dy)) return(FALSE)
    for (r in interdits)
      if (any(px > r[1] & px < r[2] & py > r[3] & py < r[4])) return(FALSE)
    all(is.na(terra::extract(mnt, cbind(px, py))[, 1]))
  }
  out <- list()
  for (nom in unique(d$nom)) {
    c_nom <- d[d$nom == nom, ]
    grand <- c_nom$grand[1]
    mots <- strsplit(nom, " ")[[1]]
    variantes <- list(nom)
    if (length(mots) >= 2)
      variantes <- c(variantes, list(c(mots[1], paste(mots[-1], collapse = " "))))
    trouve <- NULL
    for (f in c(1, 0.8, 0.65, 0.5, 0.4)) {
      t_l <- taille * (if (grand) 1.5 else 1.05) * f
      pas <- t_l * (if (grand) 0.95 else 0.5) * u_mm       # largeur d'une lettre
      h <- t_l * 0.75 * u_mm; interl <- t_l * 1.5 * u_mm
      for (v in variantes) {
        larg <- max(nchar(v)) * pas
        haut <- h + (length(v) - 1) * interl
        for (i in seq_len(nrow(c_nom))) {
          for (dd in list(c(0, 0), c(-1, 0), c(1, 0), c(0, -1), c(0, 1), c(-1, -1), c(1, -1),
                          c(-1, 1), c(1, 1))) {
            cx <- c_nom$X[i] + dd[1] * 0.06 * cote; cy <- c_nom$Y[i] + dd[2] * 0.04 * cote
            px <- rep(cx + seq(-larg / 2 - pas / 2, larg / 2 + pas / 2, length.out = 13), 3)
            py <- rep(cy + c(-haut / 2 - h * 0.3, 0, haut / 2 + h * 0.3), each = 13)
            if (en_mer(px, py)) { trouve <- list(cx = cx, cy = cy, v = v, t = t_l, il = interl); break }
          }
          if (!is.null(trouve)) break
        }
        if (!is.null(trouve)) break
      }
      if (!is.null(trouve)) break
    }
    if (is.null(trouve)) next
    k <- length(trouve$v)
    out[[nom]] <- data.frame(nom = trouve$v, X = trouve$cx,
                             Y = trouve$cy + ((k - 1) / 2 - seq_len(k) + 1) * trouve$il,
                             grand = grand, taille = trouve$t, mer = nom)
  }
  if (!length(out)) return(NULL)
  do.call(rbind, out)
}
