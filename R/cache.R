# Cache automatique : chaque couche téléchargée est gardée sur le disque et
# relue directement la fois suivante (même couche, même emprise).

#' Dossier du cache de fondcarto
#'
#' Par défaut, le dossier standard de R pour les caches utilisateur
#' (`tools::R_user_dir("fondcarto", "cache")`). On peut le changer avec
#' `options(fondcarto.cache = "mon/dossier")`, ou une fois pour toutes avec
#' la variable d'environnement `FONDCARTO_CACHE` (dans `.Renviron`).
#'
#' Le cache est un simple dossier de fichiers : on peut le copier sur une
#' autre machine ou le partager (dossier réseau, dossier commun sur un
#' serveur RStudio) pour réutiliser des données déjà téléchargées.
#'
#' @return Le chemin du dossier (créé s'il n'existe pas).
#' @export
dossier_cache <- function() {
  env <- Sys.getenv("FONDCARTO_CACHE", "")
  d <- getOption("fondcarto.cache",
                 if (nzchar(env)) env else tools::R_user_dir("fondcarto", "cache"))
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
  d
}

#' Vider le cache
#'
#' Supprime les données téléchargées, pour forcer un nouveau téléchargement
#' (par exemple après une mise à jour de la BD TOPO).
#'
#' @param motif Expression régulière : ne supprime que les fichiers dont le nom
#'   correspond (ex. `"mnt"`, `"hydro"`). `NULL` supprime tout.
#' @return Invisiblement, le nombre de fichiers supprimés.
#' @export
vider_cache <- function(motif = NULL) {
  f <- list.files(dossier_cache(), full.names = TRUE)
  if (!is.null(motif)) f <- f[grepl(motif, basename(f))]
  unlink(f)
  message(length(f), " fichier(s) supprim\u00e9(s) du cache.")
  invisible(length(f))
}

# Nom de fichier de cache stable pour une couche et une emprise (arrondie au
# km vers l'extérieur)
fichier_cache <- function(nom, bb = NULL, ext = "gpkg", suffixe = NULL) {
  cle <- nom
  if (!is.null(bb)) {
    b <- arrondir_km(bb)
    cle <- paste(cle, paste(round(as.numeric(b) / 1000), collapse = "_"), sep = "_")
  }
  if (!is.null(suffixe)) cle <- paste(cle, suffixe, sep = "_")
  if (crs_travail() != 2154) cle <- paste0(cle, "_epsg", crs_travail())   # outre-mer
  cle <- gsub("[^A-Za-z0-9_.-]", "-", cle)
  file.path(dossier_cache(), paste0(cle, ".", ext))
}

arrondir_km <- function(bb) {
  bb[c("xmin", "ymin")] <- floor(bb[c("xmin", "ymin")] / 1000) * 1000
  bb[c("xmax", "ymax")] <- ceiling(bb[c("xmax", "ymax")] / 1000) * 1000
  bb
}

# Lit dans le cache ou calcule puis écrit. `calcul` renvoie un sf, un
# SpatRaster ou NULL (NULL = couche vide, mémorisée aussi).
en_cache <- function(fichier, calcul, garder_vide = TRUE) {
  vide <- paste0(fichier, ".vide")
  if (file.exists(vide)) {
    if (garder_vide) return(NULL)
    unlink(vide)
  }
  if (file.exists(fichier)) {
    if (grepl("\\.tif$", fichier)) return(terra::rast(fichier))
    x <- sf::st_read(fichier, quiet = TRUE)
    for (cl in names(x)[vapply(x, is.character, logical(1))])
      Encoding(x[[cl]]) <- "UTF-8"
    return(x)
  }
  x <- calcul()
  if (is.null(x) || (inherits(x, "sf") && nrow(x) == 0)) {
    if (garder_vide) writeLines("", vide)
    return(NULL)
  }
  if (inherits(x, "SpatRaster")) {
    terra::writeRaster(x, fichier, overwrite = TRUE)
    return(terra::rast(fichier))
  }
  sf::st_write(x, fichier, delete_dsn = TRUE, quiet = TRUE)
  x
}
