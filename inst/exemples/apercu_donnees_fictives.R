# Aperçu des 4 styles sur DONNÉES FICTIVES (faux serveur IGN des tests) :
# sert seulement à voir le rendu sans connexion. À lancer depuis le dossier du package.
library(ggplot2); library(sf); library(fondcarto); library(grid)
source("tests/testthat/helper-faux-ign.R")   # depuis le dossier du package
options(fondcarto.cache = tempfile())
assignInNamespace("telecharger", faux_telecharger, "fondcarto")
fond <- get_carto(pnr("Chartreuse"), communes = TRUE, urbain = TRUE, routes = TRUE,
                       villes = 6)
print(fond)
sites <- st_as_sf(data.frame(x = c(5.75, 5.82, 5.88), y = c(45.33, 45.38, 45.30)),
                  coords = c("x", "y"), crs = 4326)
cartes <- lapply(styles_fond(), function(s)
  plot_fond(fond, style = s) + geom_sf(data = sites, shape = 21, fill = "#E66100", size = 2.5) +
    labs(title = paste0('style = "', s, '"')))
png("apercu_fondcarto_fictif.png", width = 2000, height = 2250, res = 200)
grid.newpage()
pushViewport(viewport(layout = grid.layout(3, 2, heights = unit(c(0.1, 0.45, 0.45), "npc"))))
grid.text("APERÇU SUR DONNÉES FICTIVES (relief, rivières, communes, villes, routes inventés)\nseul le rendu des styles est représentatif, pas la géographie",
          gp = gpar(col = "#B00020", fontface = "bold", fontsize = 12),
          vp = viewport(layout.pos.row = 1, layout.pos.col = 1:2))
for (i in 1:4) print(cartes[[i]], vp = viewport(layout.pos.row = 2 + (i - 1) %/% 2,
                                                layout.pos.col = 1 + (i - 1) %% 2))
dev.off()
