
# Noms des mers et golfes (cartes murales) : quelques points d'ancrage
# possibles par mer, en lon/lat ; on garde, dans l'emprise, celui qui est le
# plus au large (le plus entouré de mer d'après le MNT). Grandes mers en
# capitales espacées, golfes et baies en italique.
.mers <- data.frame(
  nom = c(rep("MANCHE", 7), rep("MER DU NORD", 3), rep("OCÉAN ATLANTIQUE", 5),
          rep("Golfe de Gascogne", 3), rep("MER MÉDITERRANÉE", 5),
          rep("Golfe du Lion", 3), rep("Baie de Seine", 3),
          rep("Baie du Mont-Saint-Michel", 2), rep("OCÉAN INDIEN", 3),
          rep("MER DES CARAÏBES", 2)),
  lon = c(-5, -3.5, -2.5, -1.2, 0, 0.8, -2, 2.3, 2.8, 3,
          -6, -5, -4, -3.5, -5.5, -2.5, -2, -1.8,
          5, 6.5, 7.5, 4.5, 8.5, 3.8, 4, 3.4, -0.5, -0.2, 0,
          -1.75, -1.65, 55.2, 55.9, 54.9, -61.5, -61.3),
  lat = c(49.3, 49.2, 49.9, 49.85, 49.9, 50.15, 50.3, 51.3, 51.5, 52,
          48.3, 47.5, 46.5, 45.5, 46, 45.5, 44.5, 43.9,
          42.6, 42.8, 43.2, 42.8, 42.3, 43.1, 43.3, 42.9, 49.45, 49.5, 49.45,
          48.68, 48.72, -21.5, -21.1, -21.2, 15.5, 14.2),
  grand = c(rep(TRUE, 7), rep(TRUE, 3), rep(TRUE, 5), rep(FALSE, 3), rep(TRUE, 5),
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
    if (!is.na(v[1])) next                       # le point lui-même doit être en mer
    score[i] <- mean(is.na(v))
  }
  ok <- score >= 0.75
  if (!any(ok)) return(NULL)
  d <- data.frame(nom = .mers$nom, X = xy[, 1], Y = xy[, 2], grand = .mers$grand,
                  score = score)[ok, ]
  d <- d[order(-d$score), ]
  d <- d[!duplicated(d$nom), ]
  # capitales espacées pour les mers
  d$nom <- ifelse(d$grand, vapply(strsplit(d$nom, ""), paste, "", collapse = " "), d$nom)
  d
}
