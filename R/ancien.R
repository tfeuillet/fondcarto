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
  terre <- sf::st_as_sf(terra::as.polygons(terre))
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
