# Faux serveur IGN pour les tests hors ligne : toutes les données produites
# ici sont FICTIVES (formes géométriques simples), elles ne servent qu'à
# vérifier que le code fonctionne de bout en bout.

bbox_url <- function(url) {
  v <- sub(".*[?&]BBOX=([^&]*).*", "\\1", url)
  if (identical(v, url)) return(NULL)
  n <- as.numeric(strsplit(v, ",")[[1]][1:4])         # lat/lon WGS84
  b <- sf::st_bbox(c(xmin = n[2], ymin = n[1], xmax = n[4], ymax = n[3]), crs = 4326)
  sf::st_bbox(sf::st_transform(sf::st_as_sfc(b), 2154))
}

blob <- function(cx, cy, r, n = 60, graine = 1) {
  set.seed(graine)
  th <- seq(0, 2 * pi, length.out = n + 1)[-(n + 1)]
  rr <- r * (1 + 0.25 * sin(3 * th + graine) + 0.1 * stats::runif(n))
  sf::st_polygon(list(rbind(cbind(cx + rr * cos(th), cy + rr * sin(th)),
                            c(cx + rr[1], cy))))
}

faux_geojson <- function(x, fichier) {
  sf::st_write(x, fichier, driver = "GeoJSON", quiet = TRUE, delete_dsn = TRUE,
               layer_options = "RFC7946=NO")
}

# MNT fictif : deux « massifs » gaussiens + une pente douce
faux_mnt <- function(url, fichier) {
  g <- function(k) as.numeric(sub(paste0(".*[?&]", k, "=([^&]*).*"), "\\1", url))
  w <- g("WIDTH"); h <- g("HEIGHT")
  b <- as.numeric(strsplit(sub(".*BBOX=([^&]*).*", "\\1", url), ",")[[1]])
  x <- seq(b[1], b[3], length.out = w); y <- seq(b[4], b[2], length.out = h)
  X <- matrix(x, h, w, byrow = TRUE); Y <- matrix(y, h, w)
  z <- 300 + 1500 * exp(-((X - 920000)^2 + (Y - 6475000)^2) / (2 * 9000^2)) +
    900 * exp(-((X - 900000)^2 + (Y - 6445000)^2) / (2 * 6000^2)) +
    200 * sin(X / 2500) * cos(Y / 3100) + (Y - 6400000) / 400
  # le faux RGE ALTI a un trou à l'ouest (comme l'intérieur de la Guyane) ;
  # le faux SRTM couvre tout
  if (grepl("HIGHRES", url)) z[X < 870000] <- -99999
  writeBin(as.numeric(t(z)), fichier, size = 4, endian = "little")
}

faux_telecharger <- function(url, fichier, ...) {
  if (grepl("wms-r", url)) return(invisible(faux_mnt(url, fichier)))
  if (grepl("altimetrie", url)) {                  # altitudes fictives
    lon <- strsplit(utils::URLdecode(sub(".*[?&]lon=([^&]*).*", "\\1", url)), "|", fixed = TRUE)[[1]]
    z <- 2000 - 37 * seq_along(lon) + 0.29
    writeLines(paste0('{"elevations": [', paste(z, collapse = ", "), ']}'), fichier)
    return(invisible(TRUE))
  }
  if (grepl("STARTINDEX=[1-9]", url)) {            # pas de 2e page
    writeLines('{"type":"FeatureCollection","features":[]}', fichier)
    return(invisible(TRUE))
  }
  couche <- sub(".*TYPENAMES=([^&]*).*", "\\1", url)
  bb <- bbox_url(url)
  if (is.null(bb)) bb <- sf::st_bbox(c(xmin = 880000, ymin = 6420000,
                                       xmax = 950000, ymax = 6500000), crs = 2154)
  x0 <- bb[["xmin"]]; y0 <- bb[["ymin"]]; dx <- bb[["xmax"]] - x0; dy <- bb[["ymax"]] - y0
  crs <- sf::st_crs(2154)
  x <- switch(
    sub(".*:", "", couche),
    departement = , region = sf::st_sf(insee_dep = "38", nom = "Fictif",
      geometry = sf::st_sfc(blob(915000, 6460000, 28000), crs = crs)),
    pnr = sf::st_sf(nom_site = c("Parc naturel régional de Chartreuse",
                                 "Parc naturel régional du Vercors"),
      geometry = sf::st_sfc(blob(918000, 6470000, 15000, graine = 2),
                            blob(890000, 6430000, 20000, graine = 3), crs = crs)),
    parc_national = sf::st_sf(nom_site = c("Ecrins", "Ecrins [Aire D'Adh\u00e9sion]"),
      zone = c("C\u0153ur", "Adhesion"),
      geometry = sf::st_sfc(blob(930000, 6430000, 8000, graine = 6),
                            blob(930000, 6430000, 16000, graine = 6), crs = crs)),
    chef_lieu_de_commune = {
      grille <- sf::st_make_grid(sf::st_as_sfc(bb), n = c(6, 6), what = "centers")
      sf::st_sf(nom_officiel = paste("Commune", seq_along(grille)),
                code_insee_de_la_commune = sprintf("38%03d", seq_along(grille)),
                geometry = grille)
    },
    commune = {
      grille <- sf::st_make_grid(sf::st_as_sfc(bb), n = c(6, 6))
      sf::st_sf(nom_officiel = paste("Commune", seq_along(grille)),
                code_insee = sprintf("38%03d", seq_along(grille)),
                population = round(1e5 / seq_along(grille)^1.3),
                statut = c("Pr\u00e9fecture", "Sous-pr\u00e9fecture",
                           rep("Commune simple", length(grille) - 2)),
                geometry = grille)
    },
    epci = sf::st_sf(nom_officiel = "Fictive M\u00e9tropole", nature = "M\u00e9tropole",
      codes_insee_des_communes_membres = "38001/38002/38003",
      geometry = sf::st_sfc(blob(915000, 6460000, 12000, graine = 9), crs = crs)),
    contours_iris = {
      grille <- sf::st_make_grid(sf::st_as_sfc(bb), n = c(12, 12))
      sf::st_sf(code_iris = sprintf("38%03d%04d", rep(1:36, each = 4)[seq_along(grille)],
                                    seq_along(grille)),
                nom_iris = paste("Iris", seq_along(grille)),
                type_iris = rep(c("H", "A", "D", "Z"), length.out = length(grille)),
                code_insee = sprintf("38%03d", rep(1:36, each = 4)[seq_along(grille)]),
                nom_commune = paste("Commune", rep(1:36, each = 4)[seq_along(grille)]),
                geometry = grille)
    },
    troncon_hydrographique = {
      set.seed(4)
      l <- lapply(1:25, function(i) {
        xs <- x0 + dx * stats::runif(1); ys <- seq(y0, y0 + dy, length.out = 30)
        sf::st_linestring(cbind(xs + cumsum(stats::rnorm(30, 0, dx / 60)), ys))
      })
      sf::st_sf(cleabs = paste0("T", 1:25),
                cpx_toponyme_de_cours_d_eau = c("Isère", "Guiers", rep(NA, 23)),
                classe_de_largeur = c("Plus de 50 m", "Entre 5 et 15 m",
                                      rep("Entre 0 et 5 m", 23)),
                geometry = sf::st_sfc(l, crs = crs))
    },
    cours_d_eau = sf::st_sf(toponyme = "Isère", geometry = sf::st_sfc(
      sf::st_linestring(cbind(c(x0, x0 + dx), c(y0 + dy / 3, y0 + dy / 2))), crs = crs)),
    surface_hydrographique = sf::st_sf(cleabs = c("S1", "S2"),
      cpx_toponyme_de_plan_d_eau = c("Lac fictif", "Glacier fictif"),
      nature = c("Lac", "Glacier, n\u00e9v\u00e9"),
      geometry = sf::st_sfc(blob(x0 + 0.3 * dx, y0 + 0.7 * dy, 1500, graine = 5),
                            blob(x0 + 0.6 * dx, y0 + 0.4 * dy, 1500, graine = 8), crs = crs)),
    zone_d_habitation = sf::st_sf(cleabs = paste0("Z", 1:6), geometry = sf::st_sfc(
      lapply(1:6, function(i) blob(x0 + dx * i / 7, y0 + dy * (0.2 + 0.1 * i),
                                   600 + 200 * i, graine = i)), crs = crs)),
    troncon_de_route = sf::st_sf(cleabs = paste0("R", 1:3), importance = c("1", "2", "3"),
      geometry = sf::st_sfc(lapply(1:3, function(i) sf::st_linestring(
        cbind(c(x0, x0 + dx), c(y0 + dy * i / 4, y0 + dy * (4 - i) / 4)))), crs = crs)),
    troncon_de_voie_ferree = sf::st_sf(cleabs = paste0("F", 1:3),
      nature = c("Voie ferr\u00e9e principale", "LGV", "Voie de service"),
      etat_de_l_objet = "En service", position_par_rapport_au_sol = c("0", "-1", "0"),
      geometry = sf::st_sfc(lapply(1:3, function(i) sf::st_linestring(
        cbind(c(x0 + dx * i / 4, x0 + dx * (i / 4 + 0.1), x0 + dx * i / 5),
              c(y0, y0 + dy / 2, y0 + dy)))), crs = crs)),
    zone_de_vegetation = sf::st_sf(cleabs = paste0("V", 1:4),
      nature = c("For\u00eat ferm\u00e9e de feuillus", "Bois", "Haie", "For\u00eat ouverte"),
      geometry = sf::st_sfc(lapply(1:4, function(i) blob(x0 + dx * i / 5, y0 + dy * (0.8 - 0.15 * i),
                                                        2500, graine = 10 + i)), crs = crs)),
    detail_orographique = {
      set.seed(7)
      n <- 90
      sf::st_sf(cleabs = paste0("O", 1:n),
                nature = rep(c("Sommet", "Sommet", "Col", "Vall\u00e9e", "Sommet"), 18),
                toponyme = c(paste("Pic fictif", 1:(n - 3)), NA, NA, NA),
                geometry = sf::st_sfc(lapply(1:n, function(i) sf::st_point(
                  c(x0 + dx * stats::runif(1), y0 + dy * stats::runif(1)))), crs = crs))
    },
    stop("couche inconnue du faux serveur : ", couche)
  )
  faux_geojson(x, fichier)
  invisible(TRUE)
}
options(fondcarto.polices = FALSE)   # pas de téléchargement de polices dans les tests
