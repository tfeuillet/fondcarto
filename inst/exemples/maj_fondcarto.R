# ---------------------------------------------------------------------------
# Mise à jour de fondcarto dans le projet RStudio (~/fondcarto)
#
# 1. Déposez le nouveau fondcarto_X.Y.Z.tar.gz dans le dossier du projet
#    (onglet Files > Upload). Les anciennes archives peuvent rester.
# 2. Redémarrez R (Session > Restart R, ou Ctrl+Maj+F10).
# 3. Lancez ce script en entier (Ctrl+Maj+S).
#
# Vos propres fichiers (test.R, fondcarto.Rproj, cartes, ce script…) ne
# sont pas touchés : seules les sources du package sont remplacées.
# ---------------------------------------------------------------------------

# --- 1. la plus récente archive du dossier ---------------------------------
archives <- list.files(pattern = "^fondcarto_[0-9.]+\\.tar\\.gz$")
if (length(archives) == 0) stop("Aucun fondcarto_X.Y.Z.tar.gz dans ", getwd())
versions <- numeric_version(sub("^fondcarto_(.*)\\.tar\\.gz$", "\\1", archives))
archive  <- archives[order(versions, decreasing = TRUE)][1]
message("Archive utilisée : ", archive)

# --- 2. remplacer les sources (sans laisser de vieux fichiers) --------------
# on efface d'abord les dossiers du package : un fichier renommé entre deux
# versions (ex. get_data_carto.R -> get_carto.R) ne doit pas rester
# le cache de la vignette (blocs déjà calculés) est mis de côté puis remis
cache_vig <- "vignettes/fondcarto_cache"
garde <- "cache_vignette_temporaire"          # même disque : simple renommage
if (dir.exists(cache_vig)) {
  unlink(garde, recursive = TRUE)
  file.rename(cache_vig, garde)
}
unlink(c("R", "man", "tests", "vignettes", "inst"), recursive = TRUE)
unlink(c("DESCRIPTION", "NAMESPACE", "README.md"))   # .Rbuildignore et .gitignore viennent avec l'archive
tmp <- tempfile("fondcarto_")
untar(archive, exdir = tmp)
src <- file.path(tmp, "fondcarto")
file.copy(list.files(src, full.names = TRUE, all.files = TRUE, no.. = TRUE),
          ".", recursive = TRUE, overwrite = TRUE)
unlink(tmp, recursive = TRUE)
if (dir.exists(garde)) file.rename(garde, cache_vig)
list.files()   # DESCRIPTION, R/, vignettes/… + vos fichiers

# --- 3. désinstaller l'ancienne version, installer la nouvelle -------------
if ("fondcarto" %in% rownames(installed.packages()))
  remove.packages("fondcarto")
install.packages(archive, repos = NULL, type = "source")

library(fondcarto)
packageVersion("fondcarto")   # doit afficher le numéro de l'archive

# --- 4. construire la vignette ----------------------------------------------
unlink(c("vignettes/fondcarto.rmarkdown", "vignettes/fondcarto_files"), recursive = TRUE)
# Seuls les blocs nouveaux ou modifiés sont recalculés (cache de la vignette).
# Pour tout recalculer (par ex. si une correction change les cartes) :
# unlink("vignettes/fondcarto_cache", recursive = TRUE)
quarto::quarto_render("vignettes/fondcarto.qmd")
file.copy("vignettes/fondcarto.html", "fondcarto.html", overwrite = TRUE)
browseURL("fondcarto.html")

# --- au besoin ---------------------------------------------------------------
# vider_cache()             # tout retélécharger (seulement si une carte semble fausse)
# devtools::load_all()      # si vous modifiez vous-même les fichiers de R/
