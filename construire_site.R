# Construire le site du package (pkgdown + guide Quarto), puis commit + push.
# À lancer depuis le dossier du package : source("construire_site.R")
# 1. Le guide, page Quarto autonome (sommaire à gauche, sections numérotées)
quarto::quarto_render("inst/guide/fondcarto.qmd")
dir.create("pkgdown/assets", showWarnings = FALSE, recursive = TRUE)
file.copy("inst/guide/fondcarto.html", "pkgdown/assets/guide.html", overwrite = TRUE)
# 2. Le site : accueil (README), fonctions, et le guide copié tel quel
pkgdown::build_site(".")
# 3. Pas de Jekyll sur GitHub Pages : sinon il réécrit les pages (fichiers .md)
file.create("docs/.nojekyll")
