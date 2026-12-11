.onLoad <- function(libname, pkgname) {
  # notre « + » doit l'emporter sur celui de ggplot2 (voir remonter_habillage)
  if (getRversion() >= "4.3.0")
    registerS3method("chooseOpsMethod", "fondcarto_gg", choose_ops_fondcarto,
                     envir = asNamespace("base"))
}

.onAttach <- function(libname, pkgname) {
  # Sous Windows, PostGIS (ou QGIS) fixe souvent PROJ_LIB vers une ancienne
  # base proj.db, incompatible avec sf et terra : erreurs « empty srs » ou
  # « DATABASE.LAYOUT.VERSION ». On le signale, sans rien modifier.
  p <- Sys.getenv("PROJ_LIB", "")
  if (.Platform$OS.type == "windows" && nzchar(p) &&
      grepl("postgres|postgis|qgis|osgeo", p, ignore.case = TRUE))
    packageStartupMessage(
      "fondcarto : la variable PROJ_LIB pointe vers ", p, ".\n",
      "Si vous avez une erreur \u00ab empty srs \u00bb ou \u00ab proj.db \u00bb, ",
      "ajoutez au d\u00e9but de votre script, avant library(fondcarto) :\n",
      "  Sys.unsetenv(\"PROJ_LIB\")\n",
      "puis red\u00e9marrez R (Session > Restart R).")
}
