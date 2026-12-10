.onLoad <- function(libname, pkgname) {
  # notre « + » doit l'emporter sur celui de ggplot2 (voir remonter_habillage)
  if (getRversion() >= "4.3.0")
    registerS3method("chooseOpsMethod", "fondcarto_gg", choose_ops_fondcarto,
                     envir = asNamespace("base"))
}
