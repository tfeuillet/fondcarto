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
unlink(c("R", "man", "tests", "vignettes", "inst"), recursive = TRUE)
unlink(c("DESCRIPTION", "NAMESPACE", "README.md", ".Rbuildignore"))
tmp <- tempfile("fondcarto_")
untar(archive, exdir = tmp)
src <- file.path(tmp, "fondcarto")
file.copy(list.files(src, full.names = TRUE, all.files = TRUE, no.. = TRUE),
          ".", recursive = TRUE, overwrite = TRUE)
unlink(tmp, recursive = TRUE)
list.files()   # DESCRIPTION, R/, vignettes/… + vos fichiers

# --- 3. désinstaller l'ancienne version, installer la nouvelle -------------
if ("fondcarto" %in% rownames(installed.packages()))
  remove.packages("fondcarto")
install.packages(archive, repos = NULL, type = "source")

library(fondcarto)
packageVersion("fondcarto")   # doit afficher le numéro de l'archive

# --- 4. construire la vignette ----------------------------------------------
unlink(c("vignettes/fondcarto.rmarkdown", "vignettes/fondcarto_files"), recursive = TRUE)
quarto::quarto_render("vignettes/fondcarto.qmd")   # premier rendu : quelques minutes
file.copy("vignettes/fondcarto.html", "fondcarto.html", overwrite = TRUE)
browseURL("fondcarto.html")

# --- au besoin ---------------------------------------------------------------
# vider_cache()             # tout retélécharger (seulement si une carte semble fausse)
# devtools::load_all()      # si vous modifiez vous-même les fichiers de R/

library(remotes)
remotes::install_github("tfeuillet/fondcarto", force = T)
library(fondcarto)

vanoise <- get_carto(parc_national("vanoise"), sommets = 10, villes = 3)
plot_fond(vanoise, exporter = c("png","gpkg"))

pyr <- get_carto(pnr("Pyrénées ariégeoises"), villes = 6, sommets = 4, routes = TRUE)
plot_fond(pyr, taille_echelle = .8, taille_villes = 4, taille_legende = 1.3, pos_legende = "haut-gauche")

reunion <- get_carto(dep("reunion"), villes = 7, sommets = 3, routes = TRUE)
plot_fond(reunion, taille_echelle = 0.7, taille_legende = 1.3, pos_legende = "haut-gauche", taille_villes = 4)

rhone <- get_carto(dep("Rhone"), villes = 3, sommets = 5, routes = TRUE, marge_km = 0.5)
plot_fond(rhone, style = "publi")

bret <- get_carto(region("bretagne"), villes = 5, sommets = 3)
plot_fond(bret)


library(tmap)
tmap_mode("view")
tm_fond(rhone)

reunion <- get_carto(commune("villers-bocage", dep = 14), villes = 5, routes = T, urbain = T, marge_km = 0.5)
plot_fond(reunion, taille_echelle = .5)

fond <- get_carto(dep("Calvados"), villes = 5, routes = F, urbain = F, eau = T, sommets = 5)
plot_fond(fond, style = "relief", titre= T, taille_villes = 4)

tmp <- get_carto(region("ile de france"), urbain = T, villes = T, sommets = 2, routes = T, communes = T)
plot_fond(tmp, taille_echelle = .5, titre = T)
plot(st_geometry(tmp$eau_lignes))

fond2 <- get_data_carto(commune("Caen"))
plot_fond(fond2)

tmp <- get_data_carto(pnr("Marais cotentin"))
liste_pnr()

cotentin <- get_data_carto(pnr("Marais du Cotentin et du Bessin"),villes = T, routes = T)
plot_fond(cotentin, masque = "voile")

liste_pnr()

cotentin <- get_data_carto(pnr("Pyrénées Ariégeoises"),villes = T, routes = T, sommets = T)
plot_fond(cotentin, masque = "voile")

pyr <- get_carto(parc_national("Pyrénées", "coeur"), villes = 3, sommets = 6)
plot_fond(pyr, taille_villes = 5)

paris <- get_data_carto(commune("Paris"), villes = T)
plot_fond(paris)

nantes <- get_data_carto(commune("Nantes"), villes = T, routes = T)
plot_fond(nantes, exporter = "png")
library(tmap)
tmap_mode("view")
tm_fond(nantes)

nor <- get_data_carto(region("Normandie"), villes = 6)
plot_fond(nor)



install.packages(c("usethis", "gitcreds"))
library(usethis)
library(gitcreds)

# 1. une seule fois sur Huma-Num : qui tu es pour Git
usethis::use_git_config(user.name = "Thierry Feuillet", user.email = "thierry.feuillet@unicaen.fr")

# 2. une seule fois : un jeton GitHub (une page s'ouvre, garde les cases cochées,
#    clique sur Generate token, copie le jeton), puis colle-le ici :
usethis::create_github_token()
gitcreds::gitcreds_set()

# 3. transformer le projet en dépôt Git (réponds oui ; RStudio redémarre)
usethis::use_git()

# 4. créer le dépôt sur GitHub et tout envoyer
usethis::use_github()

library(fondcarto)
may <- get_carto(dep("mayotte"), villes = 4, sommets = 4)
plot_fond(may)

tmp <- get_carto(commune("Caen", dep = 14), villes = 2, routes = T)
plot_fond(tmp, exag = 10)



boussay <- get_carto(commune("Boussay",dep = 44), villes = 2, urbain= T, routes = T)
plot_fond(boussay)


ave <- get_carto(dep(c("12","81","15")), sommets = 10, villes = 5, routes = T)
plot_fond(ave, pos_legende = "haut-gauche")

liste_parcs_nationaux()


guyane <- get_carto(dep("guyane"), villes = 10, sommets = 5)
plot_fond(guyane)

mer <- get_carto(parc_national("vanoise",'tout'), sommets = 10)
plot_fond(mer, style = "publi")

mer <- get_carto(commune("caen"))
plot_fond(mer, exag = 10, pos_legende = "haut-gauche", titre = T, masque = "voile", 
          echelle = F, legende = F)


library(remotes)
install_github("tfeuillet/fondcarto", force = TRUE)
library(fondcarto)

cha <- get_carto(c("aveyron","tarn"), courbes = T, vegetation = F, sommets = 1, villes = 8, routes = T)
plot_fond(cha, style = "couleur", pos_legende = "haut-droite", exag = 5, titre = T, taille_villes = 4)

plot_fond(get_carto(commune("oudon")))


caen <- get_carto(commune("caen"), vegetation = T, urbain = T, ville = 6, voisinage = 2)
plot_fond(caen, style = "panorama", vieillissement = 0.1, legende = F)


library(fondcarto)
reunion <- get_carto("Chartreuse", 
                     sommets = 0, 
                     villes = F, vegetation = F, urbain = F)
plot_fond(reunion,style = "cassini", taille_villes = 5, legende = F)

doubs <- get_carto("doubs", sommets = 4, villes = 6, vegetation = T, urbain = T,eau = F)
plot_fond(doubs,style = "cassini", vieillissement = 1.2, taille_villes = 4, legende = F, titre = T)

u <- paste0("https://data.geopf.fr/wfs/ows?SERVICE=WFS&VERSION=2.0.0&REQUEST=GetFeature",
            "&TYPENAMES=BDTOPO_V3:cours_d_eau&OUTPUTFORMAT=application/json&SRSNAME=EPSG:5490",
            "&COUNT=5000&BBOX=14.38,-61.24,14.89,-60.80,urn:ogc:def:crs:EPSG::4326")
options(timeout = 900)
system.time(download.file(u, tempfile(), quiet = TRUE))   # sans filtre
system.time(download.file(paste0(u, "&PROPERTYNAME=cleabs,toponyme,importance,geometrie"),
                          tempfile(), quiet = TRUE))      # avec filtre (actuel)


u <- paste0("https://data.geopf.fr/wfs/ows?SERVICE=WFS&VERSION=2.0.0&REQUEST=GetFeature",
            "&TYPENAMES=BDTOPO_V3:cours_d_eau&OUTPUTFORMAT=application/json&SRSNAME=EPSG:2975",
            "&COUNT=5000&BBOX=-21.40,55.20,-20.85,55.85,urn:ogc:def:crs:EPSG::4326")

f <- tempfile(fileext = ".json")
system.time(download.file(u, f, quiet = TRUE))
file.size(f)                       # taille en octets
substr(readLines(f, n = 1, warn = FALSE), 1, 120)
system.time(x <- sf::st_read(f, quiet = TRUE)); nrow(x)


system.time(fondcarto:::lire_geojson(f))          # lecture telle que la fait le package
Sys.setenv(OGR_GEOJSON_MAX_OBJ_SIZE = "0"); system.time(sf::st_read(f, quiet = TRUE))

library(fondcarto)
reunion <- get_carto("La Réunion", 
                     villes = 3, 
                     sommets = 3, 
                     routes = TRUE)
plot_fond(reunion, 
          taille_villes = 5, 
          titre = TRUE, 
          legende = FALSE)

chartreuse <- get_carto("Chartreuse", 
                     villes = 3, 
                     sommets = 4)
plot_fond(chartreuse, 
          taille_villes = 5, 
          titre = TRUE, 
          legende = FALSE)

calvados <- get_carto("rouen", voisinage = 1)
plot_fond(calvados, style = "cassini")

library(tmap)
tmap_mode("view")
tm_fond(calvados)

plot_fond(reunion, taille_villes = 5, legende = FALSE, titre = FALSE, source = FALSE, exporter = "reunion.png", largeur_cm = 20, dpi = 300)


library(fondcarto)
salon <- get_carto(commune(c("salon-de-provence","vernegues"), dep = 13), vegetation = T, routes = T, urbain = F, villes = 5, sommets = 3)
plot_fond(salon, exag = .5, style = "cassini", vieillissement = 3)

map_int()




salon <- get_carto("chambéry", voisinage = 2, routes = T, villes = 4, sommets = 2, courbes = F)
plot_fond(salon, taille_legende = 0.7, style = "ecole", pos_legende = "bas-droite", legende = F)

packageVersion("fondcarto")



calvados <- get_carto("loire atlantique", villes = "prefectures", 
                      sommets = 1, urbain = T, routes = T)
plot_fond(calvados, taille_legende = 1, 
          style = "vidal", fond_echelle = F, taille_villes = 8)

library(fondcarto)

caen <- get_carto("caen", voisinage = 1, routes = T, urbain = "centre",  
                 voies_ferrees = T, vegetation = F, villes = "caen", marge_km = 15)
c_caen <- plot_fond(caen, style = "nuit", legende = F, contour = F, echelle = F, taille_titre = 1.6, 
          source = F, masque = "aucun", villes = T, titre = "Caen (2023-...)", couleurs = list(encre = "grey80"))

nantes <- get_carto("nantes", voisinage = 1, routes = T, urbain = "centre",  
                 voies_ferrees = T, vegetation = F, villes = "nantes", marge_km = 15)
c_nantes <- plot_fond(nantes, style = "nuit", legende = F, contour = F, echelle = F, taille_titre = 1.6,
          source = F, masque = "aucun", villes = T, titre = "Nantes (2006-2010)", couleurs = list(encre = "grey80"))

paris <- get_carto("paris", voisinage = 1, routes = T, urbain = "centre",  
                    voies_ferrees = T, vegetation = F, villes = c("paris","châtillon"), marge_km = 35)
c_paris <- plot_fond(paris, style = "nuit", legende = F, contour = F, echelle = F, taille_titre = 1.6,
          source = F, masque = "aucun", villes = T, titre = "Paris-Châtillon (2010-2011 | 2012-2023)", couleurs = list(encre = "grey80"))

rodez <- get_carto("rodez", voisinage = 1, routes = T, urbain = "centre",  
                   voies_ferrees = T, vegetation = F, villes = "rodez", marge_km = 10)
c_rodez <- plot_fond(rodez, style = "nuit", legende = F, contour = F, echelle = F, taille_titre = 1.6,
          source = F, masque = "aucun", villes = T, titre = "Rodez (2011-2012)", couleurs = list(encre = "grey80"))

planche(c_nantes, c_rodez, c_paris, c_caen, fichier = "planche.jpg", format = c(30, 40), marge_cm = 2)

exporter_carte(planche + ggplot2::theme(plot.margin = ggplot2::margin(15, 15, 15, 15)),
               "planche.jpg", largeur_cm = 30, hauteur_cm = 40, dpi = 300)

aveyron <- get_carto("aveyron", villes = c("prefectures","Laguiole","marvejols"))
tmp <- plot_fond(aveyron, style = "vidal", noms_massifs = T, vieillissement = 0.6,couleurs = list(encre = "grey20"),
          pos_legende = "haut-gauche", titre = "L'Aveyron", taille_titre = 2, fond_echelle = F)

exporter_carte(tmp + ggplot2::theme(plot.margin = ggplot2::margin(15, 15, 15, 15)),
               "aveyron.jpg", largeur_cm = 30, hauteur_cm = 40, dpi = 300)
exporter_carte(tmp + ggplot2::theme(plot.margin = ggplot2::margin(15, 15, 15, 15)),
               "aveyron.pdf", largeur_cm = 30, hauteur_cm = 40, dpi = 300)

aveyron <- get_carto("aveyron", villes = c("prefectures","Laguiole","marvejols"))
tmp2 <- plot_fond(aveyron, style = "vif", noms_massifs = T, vieillissement = 0.6, couleurs = list(encre = "grey20"),
                 pos_legende = "haut-gauche", titre = "L'Aveyron", taille_titre = 2, fond_echelle = F)
exporter_carte(tmp2, "aveyron2.pdf", largeur_cm = 50)


bretagne <- get_carto("bretagne", villes = c("prefectures"))
plot_fond(bretagne, style = "vif", noms_massifs = T, vieillissement = 0.4,
                  pos_legende = "haut-gauche", titre = "Bretagne", taille_titre = 2, fond_echelle = F)

normandie <- get_carto("normandie", villes = c("prefectures"), sommets = 2)
plot_fond(normandie, style = "panorama", noms_massifs = T, vieillissement = 0.6, pliures = F, taille_villes = 5,
          pos_legende = "haut-gauche", titre = "Normandie", taille_titre = 2, fond_echelle = F)

paris <- get_carto("paris", villes = c("prefectures","châtillon"), sommets = 1, vegetation = T, marge_km = 15, communes = T)
plot_fond(paris, style = "panorama", noms_massifs = T, vieillissement = 0.7, 
          pliures = F, taille_villes = 5, 
          graticule = T, couleurs = list(commune="darkred", encre = "grey20"),
          pos_legende = "haut-gauche", titre = "Paris", taille_titre = 2, 
          fond_echelle = F, masque = "aucun", contour = F)



pdl <- get_carto("auvergne rhone alpes", voies_ferrees = T, villes = 5)
plot_fond(pdl, style ="vidal")

france <- get_carto("france", villes = 10)
plot_fond(france, style = "cassini")


# Planche Calvados
# Planche Calvados
library(fondcarto)
library(purrr)

styles <- c("couleur", "publi", "sobre", "relief",
            "suisse", "vif", "nuit", "ecole", "cassini",
            "panorama", "vidal", "etat_major") |> set_names()

fond_calvados <- get_carto("calvados", villes = "prefectures", routes = T,
                           voies_ferrees = T, urbain = T, vegetation = T)  # une seule fois

fun_calvados <- function(style) {
  plot_fond(fond_calvados, pos_legende = "bas-droite",
            titre = paste("Le Calvados : style", style),
            taille_titre = 1, style = style)
}

fun_calvados("vidal")
cartes <- map(styles, fun_calvados)
cartes[["couleur"]]

do.call(planche, c(unname(cartes),
                   list(fichier = "test.jpg", format = c(100, 70),
                        marge_cm = 2, ncol = 3)))

la <- get_carto("loire atlantique", villes = c("prefectures","clisson"), routes = T, voies_ferrees = T)
plot_fond(la, style = "vidal")

plot_carto(la, style = "vif", 
           noms = c("massifs","villes","rivieres"), 
           graticule = "grey20", 
           villes = list(taille=3, couleur="grey10"))


