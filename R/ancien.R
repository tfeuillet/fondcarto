# Outils des styles anciens ("ecole", "cassini") : hachures du relief, lignes
# d'eau le long des côtes, forêts en petits arbres.

# Graine fixe sans toucher au générateur aléatoire de l'utilisateur
avec_graine <- function(graine, code) {
  if (!exists(".Random.seed", envir = globalenv())) stats::runif(1)
  ancienne <- get(".Random.seed", envir = globalenv())
  on.exit(assign(".Random.seed", ancienne, envir = globalenv()))
  set.seed(graine)
  force(code)
}

# Hachures à la manière des cartes de Cassini : de petits traits dans le sens
# de la plus grande pente, d'autant plus épais et serrés que la pente est
# forte. Renvoie un data.frame de segments (x0, y0, x1, y1, classe 1 à 4).
hachures_relief <- function(mnt, n_cote = 240) {
  cle <- paste("hach", n_cote, terra::ncol(mnt), terra::nrow(mnt),
               paste(round(as.vector(terra::ext(mnt))), collapse = ","),
               signif(sum(terra::values(mnt, mat = FALSE), na.rm = TRUE), 12))
  if (identical(.memo$hach_cle, cle)) return(.memo$hach)
  fa <- ceiling(max(terra::ncol(mnt), terra::nrow(mnt)) / n_cote)
  m <- if (fa > 1) terra::aggregate(mnt, fact = fa, fun = "mean", na.rm = TRUE) else mnt
  m[m < -10] <- NA
  pa <- terra::terrain(m, v = c("slope", "aspect"), unit = "radians")
  v <- terra::as.data.frame(pa, xy = TRUE, na.rm = TRUE)
  if (nrow(v) < 10) return(NULL)
  pente <- tan(v$slope)
  ref <- stats::quantile(pente, 0.97, na.rm = TRUE)
  if (!is.finite(ref) || ref <= 0) return(NULL)
  t <- pmin(pente / ref, 1)
  v <- v[t > 0.15, ]; t <- t[t > 0.15]
  if (!nrow(v)) return(NULL)
  cel <- terra::res(m)[1]
  res <- avec_graine(1789, {
    x <- v$x + stats::runif(nrow(v), -0.3, 0.3) * cel
    y <- v$y + stats::runif(nrow(v), -0.3, 0.3) * cel
    # pentes fortes : traits longs ; pentes douces : traits courts
    L <- cel * (0.7 + 0.6 * t) / 2
    dx <- sin(v$aspect) * L; dy <- cos(v$aspect) * L
    data.frame(x0 = x - dx, y0 = y - dy, x1 = x + dx, y1 = y + dy,
               classe = cut(t, c(0, 0.3, 0.5, 0.75, 1.01), labels = FALSE))
  })
  .memo$hach_cle <- cle; .memo$hach <- res
  res
}

# Lignes d'eau : traits parallèles au rivage, de plus en plus espacés et pâles
# vers le large. La terre est lue dans le MNT (pas de valeur en mer).
lignes_eau <- function(mnt, bb, n = 8) {
  if (is.null(mnt)) return(NULL)
  cle <- paste("le", n, terra::ncol(mnt), round(as.vector(terra::ext(mnt))), collapse = ",")
  if (identical(.memo$le_cle, cle)) return(.memo$le)
  r <- mnt
  f <- max(1, round(max(terra::ncol(r), terra::nrow(r)) / 500))
  if (f > 1) r <- terra::aggregate(r, fact = f, fun = "max", na.rm = TRUE)
  if (!anyNA(terra::values(r, mat = FALSE))) return(NULL)
  terre <- terra::ifel(is.na(r), NA, 1)
  if (is.na(terra::global(terre, "max", na.rm = TRUE)[1, 1])) return(NULL)
  cote <- max(bb[["xmax"]] - bb[["xmin"]], bb[["ymax"]] - bb[["ymin"]])
  pas <- cote / 260
  terre <- sf_depuis_terra(terra::as.polygons(terre), sf::st_crs(bb))
  terre <- sf::st_union(sf::st_make_valid(terre))
  terre <- suppressWarnings(sf::st_simplify(terre, dTolerance = pas / 2))
  # petits îlots et rochers ignorés
  terre <- sf::st_cast(terre, "POLYGON")
  terre <- terre[as.numeric(sf::st_area(terre)) > (pas * 6)^2]
  if (!length(terre)) return(NULL)
  terre <- sf::st_union(terre)
  cadre <- sf::st_as_sfc(bb)
  d <- pas * cumsum(1.15^(0:(n - 1)))
  li <- lapply(seq_len(n), function(i) {
    b <- sf::st_buffer(terre, d[i], nQuadSegs = 6)
    b <- suppressWarnings(sf::st_simplify(b, dTolerance = pas / 3))
    sf::st_boundary(b)
  })
  g <- do.call(c, li)
  g <- suppressWarnings(sf::st_intersection(g, cadre))
  res <- sf::st_sf(alpha = seq(0.95, 0.25, length.out = n)[!sf::st_is_empty(g)],
                   geometry = g[!sf::st_is_empty(g)])
  res <- suppressWarnings(sf::st_set_crs(res, sf::st_crs(bb)))
  .memo$le_cle <- cle; .memo$le <- res
  res
}

# Forêts en petits arbres semés en quinconce irrégulier
petits_arbres <- function(veg, bb, max_n = 15000) {
  cote <- max(bb[["xmax"]] - bb[["xmin"]], bb[["ymax"]] - bb[["ymin"]])
  ecart <- cote / 230
  u <- sf::st_union(sf::st_geometry(veg))
  aire <- as.numeric(sf::st_area(u))
  n <- aire / ecart^2
  if (n < 1) return(NULL)
  if (n > max_n) { ecart <- ecart * sqrt(n / max_n); n <- max_n }
  avec_graine(1789, {
    pts <- suppressWarnings(sf::st_sample(u, size = round(n), type = "hexagonal"))
    if (!length(pts)) return(NULL)
    xy <- sf::st_coordinates(pts)[, 1:2, drop = FALSE]
    data.frame(x = xy[, 1] + stats::runif(nrow(xy), -0.2, 0.2) * ecart,
               y = xy[, 2] + stats::runif(nrow(xy), -0.2, 0.2) * ecart)
  })
}

# Pointillé des zones bâties (le « Ville » de la légende de Cassini)
pointille <- function(ub, bb, max_n = 15000) {
  cote <- max(bb[["xmax"]] - bb[["xmin"]], bb[["ymax"]] - bb[["ymin"]])
  ecart <- cote / 260
  u <- sf::st_union(sf::st_geometry(ub))
  n <- as.numeric(sf::st_area(u)) / ecart^2
  if (n < 1) return(NULL)
  n <- min(n, max_n)
  avec_graine(1756, {
    pts <- suppressWarnings(sf::st_sample(u, size = round(n), type = "hexagonal"))
    if (!length(pts)) return(NULL)
    xy <- sf::st_coordinates(pts)[, 1:2, drop = FALSE]
    data.frame(x = xy[, 1] + stats::runif(nrow(xy), -0.25, 0.25) * ecart,
               y = xy[, 2] + stats::runif(nrow(xy), -0.25, 0.25) * ecart)
  })
}

# Grandes villes (style Cassini) : préfectures, sous-préfectures et les trois
# plus peuplées de la carte
grande_ville <- function(v) {
  cv <- categorie_ville(v$statut, nrow(v))
  cv != "autre" | (!is.null(v$rang) & v$rang <= 3)
}

# Petite église (clocher à flèche et croix, nef) entourée de deux maisons,
# comme les paroisses des cartes de Cassini. x, y : pied de l'église ; s :
# hauteur de l'icône (unités de la carte). Renvoie des polygones et des traits.
icones_eglise <- function(x, y, s) {
  formes <- list(
    clocher = cbind(c(-0.30, -0.12, -0.12, -0.30), c(0, 0, 0.55, 0.55)),
    fleche  = cbind(c(-0.33, -0.09, -0.21), c(0.55, 0.55, 0.85)),
    nef     = cbind(c(-0.12, 0.25, 0.25, -0.12), c(0, 0, 0.30, 0.30)),
    toit    = cbind(c(-0.12, 0.25, 0.20, -0.12), c(0.30, 0.30, 0.42, 0.42)),
    maison1 = cbind(c(0.33, 0.58, 0.58, 0.455, 0.33), c(0, 0, 0.20, 0.33, 0.20)),
    maison2 = cbind(c(-0.62, -0.40, -0.40, -0.51, -0.62), c(0, 0, 0.17, 0.28, 0.17)))
  n <- length(x)
  poly <- do.call(rbind, lapply(seq_len(n), function(i) do.call(rbind, lapply(
    seq_along(formes), function(j) data.frame(
      x = x[i] + formes[[j]][, 1] * s, y = y[i] + formes[[j]][, 2] * s,
      id = paste(i, j))))))
  croix <- data.frame(x0 = c(-0.21, -0.26), y0 = c(0.85, 0.95), x1 = c(-0.21, -0.16),
                      y1 = c(1.05, 0.95))
  traits <- do.call(rbind, lapply(seq_len(n), function(i) data.frame(
    x0 = x[i] + croix$x0 * s, y0 = y[i] + croix$y0 * s,
    x1 = x[i] + croix$x1 * s, y1 = y[i] + croix$y1 * s)))
  list(poly = poly, traits = traits)
}

# Îlots de ville « à la Cassini » quand la couche urbain manque : un polygone
# irrégulier (forme stable pour une ville donnée) autour du chef-lieu ; rayon
# selon la population, préfectures plus grandes
ilots_villes <- function(x, y, population, prefecture, cote, graine = NULL) {
  pop <- ifelse(is.na(population), 20000, population)
  # environ la taille réelle de la ville (1,3 km de rayon pour 30 000
  # habitants), sans descendre sous une taille lisible à l'échelle de la carte
  r <- pmax(1300 * pmin(sqrt(pop / 30000), 3), cote / 110) * ifelse(prefecture, 1.3, 1)
  do.call(rbind, lapply(seq_along(x), function(i) {
    g <- if (is.null(graine)) i else sum(utf8ToInt(enc2utf8(as.character(graine[i]))))
    avec_graine(g, {
      n <- 14
      a <- sort(stats::runif(n, 0, 2 * pi))
      rr <- r[i] * (0.65 + 0.5 * stats::runif(n))
      # contour lissé (moyenne glissante) : îlot compact mais pas rond
      rr <- (rr + c(rr[-1], rr[1]) + c(rr[n], rr[-n])) / 3
      data.frame(x = x[i] + rr * cos(a), y = y[i] + rr * sin(a) * 0.85, id = i)
    })
  }))
}

# --- Vieillissement de toute la carte -------------------------------------------
# Bruit lisse : grille grossière (g x g) interpolée en bilinéaire par produits
# matriciels (rapide, même pour 1500 x 1500 pixels).
bruit_lisse <- function(nr, nc, g) {
  poids <- function(n) {
    u <- (seq_len(n) - 1) / max(1, n - 1) * g + 1
    i0 <- pmin(floor(u), g); f <- u - i0
    W <- matrix(0, n, g + 1)
    W[cbind(seq_len(n), i0)] <- 1 - f
    W[cbind(seq_len(n), i0 + 1)] <- f
    W
  }
  G <- matrix(stats::rnorm((g + 1)^2), g + 1)
  m <- poids(nr) %*% G %*% t(poids(nc))
  m / max(stats::sd(as.vector(m)), 1e-9)
}

# Texture procédurale posée par-dessus toute la carte (fond, couches, textes,
# légende) : deux calques semi-transparents, l'un brun (jaunissement, taches
# de rousseur, auréole, coins usés, pliures en option), l'autre couleur papier
# (encre délavée par endroits, arête claire des pliures). Rien n'est lu sur
# disque : tout est calculé, à la taille de la carte. Graine fixe : la même
# carte vieillit toujours de la même façon.
texture_vieillissement <- function(ratio, force, papier, pliures = FALSE, px = 1400) {
  # mémorisée pendant la session : même carte redessinée = texture prête
  cle <- paste(round(ratio, 4), force, papier, pliures, px)
  if (identical(.memo$texture_cle, cle)) return(.memo$texture)
  tx <- texture_vieillissement_calcul(ratio, force, papier, pliures, px)
  .memo$texture_cle <- cle; .memo$texture <- tx
  tx
}

texture_vieillissement_calcul <- function(ratio, force, papier, pliures = FALSE, px = 1400) {
  if (ratio >= 1) { nr <- px; nc <- max(2, round(px / ratio)) } else {
    nc <- px; nr <- max(2, round(px * ratio)) }
  avec_graine(1951, {
    yy <- matrix(seq(0, 1, length.out = nr), nr, nc)
    xx <- matrix(seq(0, 1, length.out = nc), nr, nc, byrow = TRUE)
    d <- min(nr, nc)
    # jaunissement : grandes marbrures + bords et coins roussis
    jaune <- 0.07 * pmax(0, bruit_lisse(nr, nc, 4) + 0.3) +
      0.03 * pmax(0, bruit_lisse(nr, nc, 14))
    bord <- pmax(abs(2 * xx - 1), abs(2 * yy - 1))
    jaune <- jaune + 0.16 * bord^8 + 0.05 * bord^3
    # rousseurs (petites taches d'oxydation)
    n_t <- round(30 * min(force, 1.5))
    if (n_t > 0) for (k in seq_len(n_t)) {
      cx <- stats::runif(1); cy <- stats::runif(1)
      r <- stats::runif(1, 0.002, 0.012) * (1 + 2 * stats::rbeta(1, 1, 6))
      dist2 <- ((xx - cx) * nc / d)^2 + ((yy - cy) * nr / d)^2
      jaune <- jaune + stats::runif(1, 0.10, 0.3) * exp(-dist2 / (2 * r^2))
    }
    # une auréole d'eau : anneau plus foncé, intérieur à peine teinté
    cx <- stats::runif(1, 0.6, 0.85); cy <- stats::runif(1, 0.15, 0.4)
    r <- stats::runif(1, 0.07, 0.11)
    dist <- sqrt(((xx - cx) * nc / d)^2 + ((yy - cy) * nr / d)^2) *
      (1 + 0.12 * bruit_lisse(nr, nc, 6) + 0.04 * bruit_lisse(nr, nc, 25))
    bris <- pmax(0, pmin(1, 0.6 + 0.6 * bruit_lisse(nr, nc, 12)))  # anneau incomplet
    jaune <- jaune + 0.09 * bris * exp(-((dist - r) / 0.005)^2) +
      0.03 * stats::plogis((r - dist) / 0.01)
    # pliures (en option) : carte pliée en 3 dans la largeur et en 2 dans la hauteur
    delave <- 0.22 * pmax(0, bruit_lisse(nr, nc, 7) - 0.5)    # encre délavée par plaques
    if (pliures) {
      # pliures de papier réel : tracé qui ondule et dévie un peu, marque
      # tantôt nette tantôt presque effacée, pans de part et d'autre
      # légèrement inégaux, usure en tache irrégulière aux croisements
      plis <- list(list(xx, yy, 1/3 + stats::runif(1, -0.012, 0.012)),
                   list(xx, yy, 2/3 + stats::runif(1, -0.012, 0.012)),
                   list(yy, xx, 1/2 + stats::runif(1, -0.012, 0.012)))
      ondule <- bruit_lisse(nr, nc, 5); ondule_fin <- bruit_lisse(nr, nc, 22)
      marque <- pmax(0, pmin(1, 0.55 + 0.5 * bruit_lisse(nr, nc, 9)))
      ep <- (1.3 + 0.9 * pmax(0, bruit_lisse(nr, nc, 16))) / d
      sombre <- 0; clair <- 0; pan <- 0
      for (pl in plis) {
        pente <- stats::runif(1, -0.008, 0.008)
        u <- pl[[1]] - pl[[3]] - pente * (pl[[2]] - 0.5) -
          0.0035 * ondule - 0.0008 * ondule_fin
        sombre <- sombre + exp(-(u / ep)^2)
        clair <- clair + exp(-((u - 2 * ep) / (2.2 * ep))^2)
        pan <- pan + exp(-abs(u) / 0.035) * (u > 0)        # un pan un peu plus terne
      }
      jaune <- jaune + 0.17 * sombre * marque + 0.025 * pan
      delave <- delave + 0.22 * clair * marque
      # croisements : papier fatigué, en tache irrégulière
      for (cx in c(plis[[1]][[3]], plis[[2]][[3]])) {
        r2 <- ((xx - cx) * nc / d)^2 + ((yy - plis[[3]][[3]]) * nr / d)^2
        delave <- delave + 0.18 * exp(-r2 / 0.0005) *
          pmax(0, 0.7 + 0.6 * bruit_lisse(nr, nc, 40))
      }
    }
    # grain fin du papier
    grain <- stats::rnorm(nr * nc)
    jaune <- jaune + 0.035 * pmax(0, grain)
    delave <- delave + 0.03 * pmax(0, -grain)
    a_j <- pmax(0, pmin(0.8, force * jaune))
    a_d <- pmax(0, pmin(0.7, force * delave))
    brun <- grDevices::col2rgb("#6B4A1E") / 255
    pap <- grDevices::col2rgb(papier) / 255
    list(jaune = matrix(grDevices::rgb(brun[1], brun[2], brun[3], a_j), nr, nc),
         delave = matrix(grDevices::rgb(pap[1], pap[2], pap[3], a_d), nr, nc))
  })
}
