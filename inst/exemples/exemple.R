# =============================================================================
#  fondcarto : exemples d'utilisation
#  (chemin de ce fichier : system.file("exemples/exemple.R", package = "fondcarto"))
#  Le premier lancement télécharge les données IGN (quelques minutes pour un
#  département) ; les suivants sont instantanés grâce au cache.
# =============================================================================
library(fondcarto)
library(ggplot2)

# 1. Un département, avec ses communes -------------------------------------
fond <- get_carto(dep("Loire-Atlantique"), communes = TRUE)
fond                              # résumé de ce qui a été téléchargé
plot_fond(fond)                   # style "couleur" par défaut
plot_fond(fond, style = "sobre", titre = TRUE)

# 2. Un PNR, pour y poser ses propres données -----------------------------
fond_ch <- get_carto(pnr("Chartreuse"), urbain = TRUE, villes = TRUE,
                          marge_km = 3)

mes_sites <- sf::st_as_sf(
  data.frame(site = c("A", "B"), lon = c(5.80, 5.75), lat = c(45.35, 45.40)),
  coords = c("lon", "lat"), crs = 4326)          # lon/lat : reprojeté tout seul

carte <- plot_fond(fond_ch, style = "publi") +
  geom_sf(data = mes_sites, shape = 21, fill = "#E66100", size = 3)
carte

ggsave("carte_chartreuse.png", carte, width = 16, height = 18, units = "cm",
       dpi = 300, bg = "white")
ggsave("carte_chartreuse.pdf", carte, width = 16, height = 18, units = "cm")

# 3. Autres façons de choisir son territoire --------------------------------
plot_fond(get_carto(commune("Grenoble", dep = "Isère"), routes = TRUE))
plot_fond(get_carto(dep(c("Isère", "Savoie"))), style = "relief")
plot_fond(get_carto(bbox(centre = c(5.72, 45.19), rayon_km = 15)))
plot_fond(get_carto(mes_sites, marge_km = 5))   # emprise de vos données

# Tout en une ligne
carte_rapide(region("Bretagne"), style = "sobre")

# 4. Faire son propre rendu : les couches sont des objets sf / terra --------
names(fond)            # zone, emprise, mnt, communes, eau_lignes, ...
terra::plot(fond$mnt)
ggplot() + geom_sf(data = fond$communes, fill = "grey95") +
  geom_sf(data = fond$eau_lignes, colour = "steelblue")
