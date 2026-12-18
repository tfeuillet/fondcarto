n_telech <- 0
avec_faux_ign <- function(code) {
  withr_cache <- file.path(tempdir(), paste0("cache_test_", sample.int(1e6, 1)))
  old <- options(fondcarto.cache = withr_cache)
  on.exit({ options(old); unlink(withr_cache, recursive = TRUE) })
  n_telech <<- 0
  testthat::local_mocked_bindings(
    telecharger = function(...) { n_telech <<- n_telech + 1; faux_telecharger(...) },
    .package = "fondcarto")
  force(code)
}

test_that("les noms de départements sont reconnus avec ou sans accents", {
  t <- fondcarto:::departements
  expect_equal(fondcarto:::trouver_codes(c("Loire-Atlantique", "loire atlantique", 44, "isere", "2a"),
                                         t, "Dep"), c("44", "44", "44", "38", "2A"))
  expect_equal(fondcarto:::trouver_codes("Côte-d'Or", t, "Dep"), "21")
  expect_equal(fondcarto:::trouver_codes("Loire", t, "Dep"), "42")
  expect_error(fondcarto:::trouver_codes("Haute", t, "Dep"), "plusieurs")
  expect_error(fondcarto:::trouver_codes("Atlantide", t, "Dep"), "introuvable")
})

test_that("les URL WFS sont bien formées", {
  bb <- sf::st_bbox(c(xmin = 900000, ymin = 6450000, xmax = 910000, ymax = 6460000),
                    crs = 2154)
  u <- fondcarto:::url_getfeature("BDTOPO_V3:troncon_hydrographique", bb)
  expect_match(u, "^https://data.geopf.fr/wfs/ows\\?SERVICE=WFS")
  expect_match(u, "BBOX=45\\.[0-9]+,5\\.[0-9]+,45\\.[0-9]+,5\\.[0-9]+,urn:ogc:def:crs:EPSG::4326")
  u2 <- fondcarto:::url_getfeature("x", cql = "insee_dep='44'")
  expect_match(u2, "CQL_FILTER=insee_dep%3D%2744%27")
})

test_that("résolution automatique du MNT", {
  b <- function(km) c(xmin = 0, ymin = 0, xmax = km * 1000, ymax = km * 1000)
  expect_equal(fondcarto:::res_auto(b(10)), 5)
  expect_equal(fondcarto:::res_auto(b(150)), 75)
  expect_equal(fondcarto:::res_auto(b(1000)), 500)
})

test_that("bbox() en lon/lat et autour d'un point", {
  z <- bbox(c(5.6, 45.2, 6.0, 45.5))
  expect_s3_class(z, "sf"); expect_equal(sf::st_crs(z)$epsg, 2154L)
  z2 <- bbox(centre = c(5.72, 45.19), rayon_km = 10)
  b <- sf::st_bbox(z2)
  expect_equal(as.numeric(b$xmax - b$xmin), 20000, tolerance = 1)
})

test_that("chaîne complète hors ligne (données fictives)", {
  avec_faux_ign({
    z <- dep("Isère")
    expect_equal(z$nom, "Isère")
    cm <- commune("commune 15", dep = "Is\u00e8re")   # casse/accents ignorés
    expect_equal(cm$nom, "Commune 15")
    expect_equal(commune("38015")$nom, "Commune 15")
    expect_error(commune("Comune 15", dep = 38), "vouliez-vous dire")
    expect_equal(length(liste_pnr()), 2)
    expect_match(liste_pnr()[1], "Chartreuse")
    pn <- parc_national("ecrins")
    expect_equal(pn$nom, "Ecrins")
    expect_equal(liste_parcs_nationaux(), "Ecrins")
    expect_lt(as.numeric(sf::st_area(pn)), as.numeric(sf::st_area(parc_national("Ecrins", "tout"))))
    p <- pnr("Chartreuse")
    expect_match(p$nom, "Chartreuse")
    fond <- get_carto(p, communes = TRUE, urbain = TRUE, routes = TRUE,
                           villes = 5, sommets = 4, marge_km = 3)
    expect_s3_class(fond, "fondcarto")
    expect_equal(nrow(fond$sommets), 4)
    expect_true(all(c("nom", "altitude", "rang") %in% names(fond$sommets)))
    expect_false(is.unsorted(rev(fond$sommets$altitude)))
    expect_true(all(fond$sommets$altitude == round(fond$sommets$altitude)))
    expect_false(anyDuplicated(fond$sommets$nom) > 0)
    expect_equal(nrow(fond$villes), 5)
    expect_true("surface_km2" %in% names(fond$communes))
    expect_length(palette_altitude(10), 10)
    expect_false(is.unsorted(rev(fond$villes$population[1:3])))
    expect_true(inherits(fond$mnt, "SpatRaster"))
    expect_true(all(c("nom", "classe") %in% names(fond$eau_lignes)))
    expect_gt(nrow(fond$communes), 0)
    expect_gt(nrow(fond$routes), 0)
    m <- fondcarto:::mnt_ign(c(xmin = 860000, ymin = 6440000, xmax = 900000, ymax = 6480000), res = 500)
    expect_false(anyNA(terra::values(m)))
    m0 <- fondcarto:::mnt_ign(c(xmin = 860000, ymin = 6440000, xmax = 900000, ymax = 6480000), res = 500,
                              completer = FALSE)
    expect_true(anyNA(terra::values(m0)))
    # territoire reconnu tout seul
    expect_equal(territoire("Is\u00e8re")$type, "departement")
    expect_equal(territoire("Normandie")$type, "region")
    expect_match(territoire("Chartreuse")$nom, "Chartreuse")
    expect_equal(territoire("Commune 5 (38)")$type, "commune")
    expect_equal(territoire("Commune 6")$type, "commune")
    expect_error(territoire("Atlantide"), "introuvable")
    # courbes, végétation, villes ajoutées, préfectures
    f3 <- get_carto("Chartreuse", courbes = TRUE, vegetation = TRUE, villes = 2,
                    ajouter_villes = "Commune 30", marge_km = 3)
    expect_true(all(c("altitude", "maitresse") %in% names(f3$courbes)))
    expect_true(attr(f3$courbes, "equidistance") > 0)
    cb <- fondcarto:::courbes_niveau(f3$mnt, 10)
    e <- terra::ext(f3$mnt)
    expect_true(all(as.numeric(sf::st_length(cb)) >= max(e$xmax - e$xmin, e$ymax - e$ymin) / 80 - 1))
    expect_gt(nrow(f3$vegetation), 0)
    expect_true("Commune 30" %in% f3$villes$nom)
    expect_equal(nrow(f3$villes), 3)
    expect_equal(sort(unique(fondcarto:::categorie_ville(f3$villes$statut))), c("autre", "pref", "spref"))
    expect_equal(get_carto("Chartreuse", mnt = FALSE, eau = FALSE,
                           villes = c("Commune 7", "Commune 9"))$villes$nom, c("Commune 7", "Commune 9"))
    fp <- get_carto("Is\u00e8re", mnt = FALSE, eau = FALSE, villes = "prefectures")
    expect_true(all(fondcarto:::categorie_ville(fp$villes$statut) != "autre"))
    fi <- tempfile(); f4 <- f3; save(f4, file = fi); rm(f4); load(fi)
    expect_s4_class(f4$mnt, "SpatRaster")
    expect_equal(terra::ncol(f4$mnt), terra::ncol(f3$mnt))
    g3 <- plot_fond(f3, titre = TRUE, couleurs = list(urbain = "red", route = "black"),
                    cours_eau = "principaux", px_max = 300)
    expect_error(plot_fond(f3, couleurs = list(bati = "red")), "inconnus")
    src <- sources_ign(f3)
    expect_match(src, "RGE ALTI, BD TOPO, ADMIN EXPRESS")
    expect_match(src, "PatriNat")
    expect_equal(g3$labels$caption, fondcarto:::couper_source(src))
    expect_match(g3$labels$caption, "\n", fixed = TRUE)
    expect_null(plot_fond(f3, source = FALSE)$labels$caption)
    # arguments regroupés (0.29.0) et anciens noms
    g4 <- plot_carto(f3, titre = list("Essai", taille = 1.5, pos = "dedans"),
                     legende = list(pos = "haut-gauche"), echelle = list(km = 5, fond = FALSE),
                     relief = list(px_max = 300), communes = list(couleur = "red", epaisseur = 2),
                     noms = c("villes", "rivieres"), vieillissement = list(0.5, pliures = TRUE))
    expect_s3_class(g4, "ggplot")
    expect_equal(g4$fondcarto$appel$taille_titre, 1.5)
    expect_false(g4$fondcarto$appel$sommets)
    expect_true(g4$fondcarto$appel$pliures)
    g5 <- plot_carto(f3, cours_eau = list("rivieres", taille_noms = 1.3), relief = list(px_max = 300))
    expect_equal(g5$fondcarto$appel$taille_rivieres, 1.3)
    expect_equal(g5$fondcarto$appel$cours_eau, "rivieres")
    expect_error(plot_carto(f3, titre = list("x", grosseur = 2)), "inconnu")
    expect_error(plot_carto(f3, tailles_titre = 2), "inconnu")
    expect_error(plot_carto(f3, noms = "routes"), "choisir")
    expect_equal(plot_fond(f3, source = "Source : moi")$labels$caption, "Source : moi")
    expect_equal(couleurs_style("couleur")$urbain, "#8C817D")
    ggplot2::ggsave(tempfile(fileext = ".png"), g3, width = 10, height = 10, units = "cm", dpi = 72)
    expect_equal(attr(fondcarto:::courbes_niveau(f3$mnt, 50), "equidistance"), 50)
    img <- fondcarto:::image_relief(fond$mnt, fondcarto:::.styles$couleur, 0)
    expect_equal(attr(img, "alt_reel"), as.numeric(terra::minmax(fond$mnt)), tolerance = 1e-6)
    expect_lte(attr(img, "alt_lim")[2], attr(img, "alt_reel")[2])
    expect_setequal(get_carto(p, mnt = FALSE, eau = FALSE, routes = 2)$routes$importance, 1:2)
    expect_setequal(get_carto(p, mnt = FALSE, eau = FALSE, routes = c(1, 3))$routes$importance, c(1, 3))
    expect_error(get_carto(p, mnt = FALSE, eau = FALSE, routes = 7), "importance")
    expect_equal(fond$glaciers$nom, "Glacier fictif")
    expect_false("Glacier fictif" %in% fond$eau_surfaces$nom)
    # 2e appel : tout vient du cache (aucun téléchargement)
    n_avant <- n_telech
    fond2 <- get_carto(p, communes = TRUE, urbain = TRUE, routes = TRUE,
                            villes = 5, sommets = 4, marge_km = 3)
    expect_equal(nrow(fond2$communes), nrow(fond$communes))
    expect_equal(n_telech, n_avant)
    for (s in styles_fond()) for (m in c("voile", "blanc", "aucun")) {
      g <- plot_fond(fond, style = s, masque = m, titre = TRUE,
                     pos_legende = if (m == "blanc") "haut-gauche" else "bas-droite")
      expect_s3_class(g, "ggplot")
      f <- tempfile(fileext = ".png")
      ggplot2::ggsave(f, g, width = 10, height = 10, units = "cm", dpi = 72)
      expect_true(file.exists(f))
    }
    d <- tempfile(); dir.create(d); old_wd <- setwd(d)
    g <- plot_fond(fond, exporter = "png", dpi = 50)
    expect_true(file.exists(file.path(d, "carte_parc_naturel_regional_de_chartreuse.png")))
    exporter_carte(g + ggplot2::labs(title = "x"), "sous/carte.pdf")
    expect_true(file.exists(file.path(d, "sous/carte.pdf")))
    plot_fond(fond, sommets = FALSE, exporter = c("figures/png", "sig/gpkg"), dpi = 50)
    expect_true(file.exists(file.path(d, "sig/fond_parc_naturel_regional_de_chartreuse.gpkg")))
    expect_true(file.exists(file.path(d, "figures/carte_parc_naturel_regional_de_chartreuse.png")))
    setwd(old_wd)
    # un sf quelconque (des points) comme zone
    pts <- sf::st_as_sf(data.frame(x = c(5.7, 5.8), y = c(45.3, 45.4)),
                        coords = c("x", "y"), crs = 4326)
    f3 <- get_carto(pts, eau = FALSE)
    # zone vaste : mode « grossier » (cours d'eau nommés, filtre des plans d'eau)
    f4 <- get_carto(dep("Isère"), mnt = FALSE, villes = TRUE)
    expect_true(f4$infos$grand)
    expect_s3_class(plot_fond(f4, legende = TRUE), "ggplot")
    expect_s3_class(plot_fond(fond, echelle = 5, taille_echelle = 1.5), "ggplot")
    expect_s3_class(plot_fond(fond, echelle = FALSE), "ggplot")
    expect_s3_class(plot_fond(fond, taille_echelle = 0.5, taille_legende = 0.7), "ggplot")
    expect_equal(fondcarto:::longueur_echelle(40000), 10)
    expect_equal(fondcarto:::longueur_echelle(40000, 0.5), 5)
    # outre-mer : La Réunion en UTM 40 S (EPSG:2975)
    reu <- get_carto(bbox(centre = c(55.53, -21.11), rayon_km = 8), eau = FALSE)
    expect_equal(sf::st_crs(reu$zone)$epsg, 2975L)
    expect_equal(terra::crs(reu$mnt, describe = TRUE)$code, "2975")
    expect_s3_class(plot_fond(reu), "ggplot")
    expect_equal(fondcarto:::crs_travail(), 2154)
    # export GeoPackage
    gp <- file.path(tempdir(), "export_test/chartreuse.gpkg")
    f <- exporter_gpkg(fond, gp)
    expect_true(all(file.exists(f)))
    expect_true(all(c("emprise", "zone", "communes", "villes", "sommets") %in% sf::st_layers(gp)$name))
    expect_equal(nrow(sf::st_read(gp, "villes", quiet = TRUE)), nrow(fond$villes))
    expect_equal(terra::nlyr(terra::rast(f[3])), 3)
    # l'habillage (échelle, nord, légende) reste au-dessus des couches ajoutées
    g <- plot_fond(fond) + ggplot2::geom_sf(data = fond$communes, fill = "red")
    geoms <- vapply(g$layers, function(l) class(l$geom)[1], "")
    hab <- vapply(g$layers, function(l) isTRUE(l$fondcarto_habillage), logical(1))
    expect_true(any(hab))
    expect_true(all(hab[seq(which(hab)[1], length(hab))]))   # habillage tout en haut
    expect_true("GeomCustomAnn" %in% geoms[hab])
    rgb <- relief_rgb(fond, style = "publi")
    expect_equal(terra::nlyr(rgb), 3)
    expect_true(all(terra::global(rgb, "max", na.rm = TRUE)[, 1] <= 255))
    if (requireNamespace("tmap", quietly = TRUE) && utils::packageVersion("tmap") >= "4.0")
      expect_s3_class(tm_fond(fond), "tmap")
    else expect_error(tm_fond(fond), "tmap")
    expect_s3_class(plot_fond(f3) + ggplot2::geom_sf(data = pts), "ggplot")
  })
})

test_that("titre = FALSE n'affiche pas « FALSE »", {
  avec_faux_ign({
    fond <- get_carto(dep("38"), mnt = FALSE, eau = FALSE)
    expect_null(plot_fond(fond, titre = FALSE)$labels$title)
    expect_null(plot_fond(fond, titre = "")$labels$title)
    expect_equal(plot_fond(fond, titre = TRUE)$labels$title, "Is\u00e8re")
  })
})

test_that("styles anciens cassini et panorama", {
  avec_faux_ign({
    fond <- get_carto(pnr("Chartreuse"), villes = 3, sommets = 2, vegetation = TRUE)
    for (s in c("suisse", "ecole", "cassini", "panorama")) {
      g <- plot_fond(fond, style = s, titre = TRUE)
      expect_s3_class(g, "ggplot")
      expect_silent(ggplot2::ggplot_build(g))
    }
    expect_true(any(vapply(plot_fond(fond, style = "cassini")$layers,
                           function(l) inherits(l$geom, "GeomSegment"), logical(1))))
    expect_true(all(c("papier", "encre", "ville") %in% names(couleurs_style("panorama"))))
    expect_false("grain" %in% names(couleurs_style("cassini")))
    x <- stats::runif(1); set.seed(1); a <- stats::runif(1)
    set.seed(1); invisible(plot_fond(fond, style = "cassini")); b <- stats::runif(1)
    expect_equal(a, b)          # le hasard de l'utilisateur n'est pas touché
  })
})

test_that("une panne passagère n'est pas gardée comme « commune introuvable »", {
  cache <- file.path(tempdir(), paste0("cache_panne_", sample.int(1e6, 1)))
  old <- options(fondcarto.cache = cache)
  on.exit({ options(old); unlink(cache, recursive = TRUE) })
  panne <- TRUE
  testthat::local_mocked_bindings(
    telecharger = function(url, ...) {
      if (panne && grepl("nom_officiel%3D", url)) stop("HTTP 503")
      faux_telecharger(url, ...)
    }, .package = "fondcarto")
  # pendant la panne : message clair, ou commune trouvée par commune()
  r <- tryCatch(territoire("Commune 6"), error = function(e) e)
  expect_true(if (inherits(r, "error")) grepl("pas r\u00e9pondu", conditionMessage(r)) else
    identical(r$nom[1], "Commune 6"))
  panne <- FALSE
  expect_equal(territoire("Commune 6")$nom, "Commune 6")
})

test_that("« Réunion » sans article donne le département, pas le parc national", {
  avec_faux_ign({
    z <- territoire("Réunion")
    expect_match(z$nom[1], "union")
    expect_false(grepl("parc", z$nom[1], ignore.case = TRUE))
  })
})

test_that("polices des styles", {
  expect_true(all(vapply(styles_fond(), function(s)
    fondcarto:::.styles[[s]]$police %in% names(fondcarto:::.polices), logical(1))))
  old <- options(fondcarto.polices = FALSE); on.exit(options(old))
  expect_equal(fondcarto:::police_style("Fira Sans"), "")
  expect_equal(fondcarto:::police_style("IM FELL English", ancien = TRUE), "serif")
})

test_that("cassini : rivières seulement par défaut", {
  avec_faux_ign({
    fond <- get_carto(pnr("Chartreuse"))
    n_lignes <- function(g) sum(vapply(g$layers, function(l)
      inherits(l$geom, "GeomSf") && is.data.frame(l$data) && "classe" %in% names(l$data) &&
        nrow(l$data) > 0 && all(l$data$classe == "ruisseau"), logical(1)))
    expect_equal(n_lignes(plot_fond(fond, style = "cassini")), 0)
    expect_gte(n_lignes(plot_fond(fond, style = "cassini", cours_eau = "tous")), 0)
  })
})

test_that("IRIS en option", {
  avec_faux_ign({
    fond <- get_carto(pnr("Chartreuse"), iris = TRUE, communes = TRUE)
    expect_s3_class(fond$iris, "sf")
    expect_true(all(c("code_iris", "nom_iris", "type_iris", "code_insee") %in% names(fond$iris)))
    g <- plot_fond(fond)
    expect_silent(ggplot2::ggplot_build(g))
    expect_match(sources_ign(fond), "IRIS")
    expect_null(get_carto(pnr("Chartreuse"))$iris)
  })
})

test_that("cassini : villes rouges et églises", {
  avec_faux_ign({
    fond <- get_carto(pnr("Chartreuse"), villes = 8, urbain = TRUE)
    g <- plot_fond(fond, style = "cassini")
    expect_true(any(vapply(g$layers, function(l) inherits(l$geom, "GeomPolygon"), logical(1))))
    expect_silent(ggplot2::ggplot_build(g))
    ic <- fondcarto:::icones_eglise(c(0, 10), c(0, 0), 1)
    expect_equal(length(unique(ic$poly$id)), 12)
  })
})

test_that("MNT : valeurs aberrantes retirées", {
  avec_faux_ign({
    fond <- get_carto(pnr("Chartreuse"))
    expect_gt(terra::minmax(fond$mnt)[1], -100)
  })
})

test_that("cassini sans urbain : îlots rouges des grandes villes", {
  avec_faux_ign({
    fond <- get_carto(pnr("Chartreuse"), villes = 6)
    g <- plot_fond(fond, style = "cassini")
    expect_silent(ggplot2::ggplot_build(g))
    il <- fondcarto:::ilots_villes(c(0, 0), c(0, 0), c(1e5, 1e5), c(TRUE, FALSE), 1e5, c("A", "A"))
    expect_gt(diff(range(il$x[il$id == 1])), diff(range(il$x[il$id == 2])))
  })
})

test_that("vieillissement : texture sur toute la carte, pliures en option", {
  avec_faux_ign({
    fond <- get_carto(pnr("Chartreuse"), villes = 6)
    n_raster <- function(g) sum(vapply(g$layers, function(l)
      inherits(l$geom, "GeomRasterAnn"), logical(1)))
    g0 <- plot_fond(fond, style = "cassini", vieillissement = 0)
    g1 <- plot_fond(fond, style = "cassini")
    expect_equal(n_raster(g1), n_raster(g0) + 2)
    # la texture reste au-dessus de tout, même après un ajout de couche
    g2 <- g1 + ggplot2::geom_point(ggplot2::aes(x, y), data = data.frame(x = 0, y = 0))
    expect_true(inherits(g2$layers[[length(g2$layers)]]$geom, "GeomRasterAnn"))
    expect_equal(n_raster(plot_fond(fond, style = "couleur", vieillissement = 0.5)),
                 n_raster(plot_fond(fond, style = "couleur")) + 2)
    expect_error(plot_fond(fond, vieillissement = -1), "vieillissement")
    expect_error(plot_fond(fond, vieillissement = 4), "vieillissement")
    expect_s3_class(plot_fond(fond, style = "cassini", vieillissement = 3, pliures = TRUE), "fondcarto_gg")
    set.seed(3); a <- stats::runif(1); set.seed(3)
    t1 <- fondcarto:::texture_vieillissement(0.7, 1, "#EDE1C4", pliures = TRUE, px = 200)
    expect_equal(stats::runif(1), a)
    t2 <- fondcarto:::texture_vieillissement(0.7, 1, "#EDE1C4", px = 200)
    expect_equal(dim(t1$jaune), c(140, 200))
    expect_false(identical(t1$jaune, t2$jaune))
    expect_silent(ggplot2::ggplot_build(g1))
  })
})

test_that("messages explicites en cas de panne IGN", {
  f <- tempfile()
  testthat::local_mocked_bindings(download.file = function(...) stop("Timeout of 45 seconds was reached"),
                                  .package = "utils")
  expect_error(
    expect_message(fondcarto:::telecharger(
      "https://data.geopf.fr/wfs/ows?TYPENAMES=BDTOPO_V3:zone_d_habitation&COUNT=5", f,
      essais = 2, attente = 0, delais = c(45, 90)), "zones bâties.*rien à faire"),
    "relancez la même commande")
})

test_that("agglo et voisinage", {
  avec_faux_ign({
    z0 <- commune("38015", voisinage = 0)
    z1 <- fondcarto:::zone_voisinage(z0, 1)
    z2 <- fondcarto:::zone_voisinage(z0, 2)
    expect_gt(as.numeric(sf::st_area(z1)), as.numeric(sf::st_area(z0)))
    expect_gt(as.numeric(sf::st_area(z2)), as.numeric(sf::st_area(z1)))
    expect_match(z2$nom, "ordre 2")
    expect_message(fondcarto:::zone_epci(z0), "Fictive")
    za <- suppressMessages(fondcarto:::zone_epci(z0))
    expect_equal(za$nom, "Fictive Métropole")
    expect_error(get_carto(z0, voisinage = -1), "voisinage")
    fond <- get_carto(sf::st_sf(geometry = sf::st_geometry(z0)), agglo = TRUE, mnt = FALSE, eau = FALSE)
    expect_equal(fond$zone$nom, "Fictive Métropole")
    expect_false(is.null(fond$communes))
  })
})

test_that("nom de commune insensible à la casse", {
  q <- fondcarto:::cql_nom_commune("caen")
  expect_match(q, "'Caen'", fixed = TRUE)
  expect_match(q, "nom_officiel_en_majuscules='CAEN'", fixed = TRUE)
})

test_that("contour en couleur, police de repli, îlots lointains", {
  avec_faux_ign({
    fond <- get_carto(pnr("Chartreuse"), villes = 6)
    g <- plot_fond(fond, contour = "red")
    cols <- vapply(g$layers, function(l) as.character(l$aes_params$colour %||% NA)[1], "")
    expect_true("red" %in% cols)
    g2 <- fondcarto:::changer_police(plot_fond(fond, style = "cassini"), "serif", "sans")
    expect_s3_class(g2, "ggplot")
    expect_silent(ggplot2::ggplot_build(g2))
  })
  g <- sf::st_sfc(sf::st_multipolygon(list(
    list(rbind(c(0, 0), c(5000, 0), c(5000, 5000), c(0, 5000), c(0, 0))),
    list(rbind(c(4e4, 4e4), c(40100, 4e4), c(40100, 40100), c(4e4, 40100), c(4e4, 4e4))))),
    crs = 2154)
  z <- fondcarto:::fusionner(sf::st_sf(geometry = g), "Cayenne", "commune")
  expect_message(b <- fondcarto:::emprise_principale(z), "hors du cadre")
  expect_equal(unname(b[["xmax"]]), 5000)
})

test_that("aperçu écran : une image calculée avec ragg", {
  skip_if_not_installed("ragg")
  avec_faux_ign({
    fond <- get_carto(pnr("Chartreuse"))
    g <- plot_fond(fond, style = "cassini")
    f <- tempfile(fileext = ".png")
    grDevices::png(f, width = 400, height = 400)
    ok <- fondcarto:::apercu_ecran(g, forcer = TRUE)
    grDevices::dev.off()
    expect_true(ok)
    expect_gt(file.size(f), 10000)
    expect_false(fondcarto:::apercu_ecran(g))       # hors session interactive
  })
})

test_that("voisinage : emprise élargie, zone inchangée", {
  avec_faux_ign({
    z0 <- commune("38015")
    f0 <- get_carto(z0, mnt = FALSE, eau = FALSE)
    f1 <- get_carto(z0, voisinage = 1, mnt = FALSE, eau = FALSE)
    expect_equal(f1$zone$nom, f0$zone$nom)
    expect_gt(f1$emprise[["xmax"]] - f1$emprise[["xmin"]],
              f0$emprise[["xmax"]] - f0$emprise[["xmin"]])
    expect_false(is.null(f1$voisinage))
  })
})

test_that("plans d'eau fusionnés, cours d'eau coupés dans l'eau", {
  crs <- sf::st_crs(2154)
  carre <- function(x0) sf::st_polygon(list(rbind(c(x0, 0), c(x0 + 10, 0), c(x0 + 10, 10),
                                                 c(x0, 10), c(x0, 0))))
  surf <- sf::st_sf(id = 1:2, geometry = sf::st_sfc(carre(0), carre(10), crs = crs))
  f <- fondcarto:::fusion_eau(surf)
  expect_equal(nrow(f), 1)
  riv <- sf::st_sf(classe = "principal", geometry = sf::st_sfc(
    sf::st_linestring(rbind(c(-10, 5), c(30, 5))), crs = crs))
  r2 <- fondcarto:::hors_plans_eau(riv, surf)
  expect_equal(as.numeric(sum(sf::st_length(r2))), 20, tolerance = 1e-6)
  # surface étroite à l'échelle de la carte : le trait de la rivière reste
  r3 <- fondcarto:::hors_plans_eau(riv, surf, marge = 6)
  expect_equal(as.numeric(sum(sf::st_length(r3))), 40, tolerance = 1e-6)
})

test_that("commune(voisinage) : contour sur la commune, voile au-delà des voisines", {
  avec_faux_ign({
    z <- commune("38015", voisinage = 1)
    expect_false(is.null(attr(z, "fondcarto_voisinage")))
    f <- get_carto(z, mnt = FALSE, eau = FALSE)
    expect_false(is.null(f$voisinage))
    expect_lt(as.numeric(sf::st_area(f$zone)), as.numeric(sf::st_area(f$voisinage)))
    expect_silent(ggplot2::ggplot_build(plot_fond(f)))
  })
})

test_that("MNT : pics impossibles et plaques de mer à 0 m retirés", {
  r <- terra::rast(nrows = 50, ncols = 50, xmin = 0, xmax = 5000, ymin = 0, ymax = 5000,
                   crs = "EPSG:2154")
  set.seed(3)
  m <- matrix(stats::runif(2500, 1, 300), 50, 50)
  m[1, 1:10] <- 7367; m[30:40, 5:15] <- 0; m[20, 20] <- 0
  terra::values(r) <- as.vector(t(m))
  x <- fondcarto:::nettoyer_mnt(r)
  expect_equal(unname(terra::minmax(x)[, 1]), c(0, max(m[m < 4000])), tolerance = 1e-4)
  expect_equal(sum(is.na(terra::values(x))), 10 + 121)
  expect_null(fondcarto:::nettoyer_mnt(terra::ifel(r > 4000 | r == 0, 5, r)))
})

test_that("style vidal, voies ferrées et départements", {
  avec_faux_ign({
    fond <- get_carto(pnr("Chartreuse"), villes = 4, sommets = 2, voies_ferrees = TRUE,
                      departements = TRUE)
    expect_gt(nrow(fond$voies_ferrees), 0)
    expect_false("Voie de service" %in% fond$voies_ferrees$nature)
    expect_true(any(fond$voies_ferrees$tunnel))
    expect_true("vidal" %in% styles_fond())
    for (s in c("vidal", "couleur", "cassini", "panorama")) {
      g <- plot_fond(fond, style = s)
      expect_silent(ggplot2::ggplot_build(g))
    }
    g <- plot_fond(fond, style = "vidal")
    expect_true(any(vapply(g$layers, function(l) inherits(l$geom, "GeomText") &&
                             !inherits(l$geom, "GeomTextRepel"), logical(1))))
    tv <- fondcarto:::traverses(fond$voies_ferrees[!fond$voies_ferrees$tunnel, ], 1000, 300)
    expect_gt(nrow(tv), 5)
    nf <- fondcarto:::noms_fleuves(fond$eau_lignes, 3, 70000)
    expect_true(is.null(nf) || all(abs(nf$angle) <= 90))
  })
})

test_that("cadre gradué, graticule, échelle et nord selon le style", {
  avec_faux_ign({
    fond <- get_carto(pnr("Chartreuse"), villes = 3)
    expect_gt(length(fondcarto:::cadre_gradue(fond$emprise)), 0)
    expect_gt(nrow(fondcarto:::graticule_lignes(fond$emprise)), 0)
    for (s in c("vidal", "ecole", "cassini", "panorama", "couleur")) {
      g <- plot_fond(fond, style = s, cadre = TRUE, graticule = TRUE)
      expect_silent(ggplot2::ggplot_build(g))
      expect_null(g$scales$get_scales("fill"))     # aucune échelle de remplissage ajoutée
    }
  })
})

test_that("noms des mers seulement en mer", {
  bb <- sf::st_bbox(c(xmin = 300000, ymin = 6820000, xmax = 620000, ymax = 7020000), crs = 2154)
  r <- terra::rast(xmin = 300000, xmax = 620000, ymin = 6820000, ymax = 7020000, res = 2000,
                   crs = "EPSG:2154")
  terra::values(r) <- ifelse(terra::yFromCell(r, seq_len(terra::ncell(r))) > 6940000, NA, 100)
  nm <- fondcarto:::noms_mers(bb, r)
  expect_true("MANCHE" %in% nm$nom)
  terra::values(r) <- 100
  expect_null(fondcarto:::noms_mers(bb, r))
})

test_that("vidal : bornes adaptées au territoire", {
  r <- terra::rast(nrows = 50, ncols = 50, xmin = 0, xmax = 5e4, ymin = 0, ymax = 5e4,
                   crs = "EPSG:2154")
  terra::values(r) <- seq(1, 300, length.out = 2500)
  b <- fondcarto:::bornes_territoire(r)
  expect_equal(length(b), 3)
  expect_true(b[2] < b[3] && b[3] < 500)
  terra::values(r) <- seq(1, 3000, length.out = 2500)
  expect_equal(fondcarto:::bornes_territoire(r), c(0, 200, 500))
})
