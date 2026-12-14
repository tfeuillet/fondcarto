.onLoad <- function(libname, pkgname) {
  # notre « + » doit l'emporter sur celui de ggplot2 (voir remonter_habillage)
  if (getRversion() >= "4.3.0")
    registerS3method("chooseOpsMethod", "fondcarto_gg", choose_ops_fondcarto,
                     envir = asNamespace("base"))
}

.onAttach <- function(libname, pkgname) {
  # Sous Windows, PostGIS (ou QGIS) fixe souvent PROJ_LIB vers sa propre base
  # proj.db, plus ancienne. terra garde la sienne, mais sf prend celle de
  # PostGIS : les deux ne décrivent plus le Lambert-93 de la même façon
  # (« empty srs », « st_crs(x) == st_crs(y) n'est pas TRUE »). On remet sf
  # sur sa propre base (ou celle de terra), pour cette session.
  p <- paste(Sys.getenv(c("PROJ_LIB", "PROJ_DATA")), collapse = " ")
  if (.Platform$OS.type == "windows" && nzchar(trimws(p)) &&
      grepl("postgres|postgis|qgis|osgeo", p, ignore.case = TRUE)) {
    ok <- reparer_proj()
    packageStartupMessage(
      "fondcarto : la variable PROJ_LIB pointe vers ", trimws(p),
      " (base de projections de PostGIS ou QGIS, incompatible).\n",
      if (ok) paste0("Corrig\u00e9 automatiquement pour cette session : rien \u00e0 faire.\n",
                     "Pour ne plus voir ce message : supprimez PROJ_LIB des variables ",
                     "d'environnement de Windows (PostGIS et QGIS n'en ont pas besoin).")
      else paste0("Correction automatique impossible. Ajoutez au d\u00e9but de votre script, ",
                  "avant library(fondcarto) :\n  Sys.unsetenv(c(\"PROJ_LIB\", \"PROJ_DATA\"))\n",
                  "puis red\u00e9marrez R (Session > Restart R)."))
  }
}

# sf et terra sur la même base proj.db, la leur, plutôt que celle de PostGIS
reparer_proj <- function() {
  cand <- c(system.file("proj", package = "sf"), system.file("proj", package = "terra"))
  cand <- cand[nzchar(cand) & file.exists(file.path(cand, "proj.db"))]
  if (!length(cand)) return(FALSE)
  ok <- tryCatch({
    sf::sf_proj_search_paths(cand[1])
    f <- tryCatch(utils::getFromNamespace(".set_proj_search_paths", "terra"),
                  error = function(e) NULL)
    if (!is.null(f)) f(cand[1])
    Sys.unsetenv(c("PROJ_LIB", "PROJ_DATA"))
    TRUE
  }, error = function(e) FALSE)
  ok && !is.na(sf::st_crs(2154))
}
