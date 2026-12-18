# Grands ensembles du relief et « pays » (cartes murales Vidal de la Blache) :
# nom, ancrage en lon/lat, rang (1 : à l'échelle de la France, 2 : d'une
# région, 3 : d'un département). Noms de plusieurs mots sur deux lignes,
# comme sur les cartes de Vidal de la Blache (« Bassin / de Paris »).
.regions_nat <- utils::read.csv(text = "nom;lon;lat;rang
Bassin|de Paris;2.75;48.45;1
Massif|Central;2.85;45.35;1
Massif|Armoricain;-2.55;47.95;1
Bassin|d'Aquitaine;0.05;44.35;1
Alpes;6.45;45.05;1
Pyrénées;0.55;42.85;1
Jura;5.95;46.75;1
Vosges;7.0;48.2;1
Corse;9.05;42.2;1
Ardennes;4.7;49.88;2
Flandre;2.6;50.78;2
Artois;2.35;50.42;2
Picardie;2.4;49.82;2
Pays de Caux;0.8;49.66;2
Pays|de Bray;1.6;49.58;3
Vexin;1.8;49.15;2
Cotentin;-1.5;49.42;2
Bessin;-0.8;49.25;3
Plaine|de Caen;-0.3;49.12;3
Pays d'Auge;0.2;49.08;2
Suisse|normande;-0.5;48.88;3
Collines|normandes;-0.65;48.98;2
Perche;0.8;48.35;2
Beauce;1.6;48.2;2
Brie;3.0;48.68;2
Gâtinais;2.6;48.15;3
Champagne;4.2;48.92;2
Argonne;5.0;49.15;3
Woëvre;5.7;49.05;3
Barrois;5.25;48.58;3
Plateau|lorrain;6.4;48.82;2
Plaine|d'Alsace;7.55;48.35;2
Sundgau;7.25;47.6;3
Plateau|de Langres;5.15;47.78;2
Côte-d'Or;4.8;47.12;3
Morvan;4.0;47.2;2
Sologne;1.95;47.5;2
Touraine;0.7;47.22;2
Berry;2.1;46.9;2
Brenne;1.25;46.72;3
Monts d'Arrée;-3.9;48.42;2
Montagnes|Noires;-3.6;48.18;3
Landes|de Lanvaux;-2.75;47.82;3
Bocage|vendéen;-1.3;46.8;2
Gâtine;-0.4;46.6;3
Marais|poitevin;-0.95;46.36;2
Saintonge;-0.6;45.72;2
Médoc;-0.95;45.25;2
Entre-deux-Mers;-0.3;44.75;3
Landes|de Gascogne;-0.75;44.1;2
Armagnac;0.05;43.72;2
Pays basque;-1.2;43.25;2
Béarn;-0.5;43.28;3
Périgord;0.85;45.12;2
Quercy;1.6;44.5;2
Limousin;1.65;45.72;2
Bourbonnais;3.1;46.45;2
Limagne;3.25;45.92;2
Auvergne;2.95;45.42;2
Chaîne|des Puys;2.95;45.8;3
Monts|du Cantal;2.72;45.08;3
Monts|du Forez;3.8;45.62;2
Forez;4.12;45.62;3
Velay;3.9;45.05;2
Margeride;3.4;44.85;2
Aubrac;2.98;44.65;2
Grands|Causses;3.2;44.25;2
Cévennes;3.78;44.22;2
Montagne|Noire;2.3;43.45;2
Plaine|du Languedoc;3.55;43.52;2
Corbières;2.6;42.95;2
Camargue;4.55;43.55;2
Crau;4.85;43.62;3
Luberon;5.4;43.8;3
Massif|des Maures;6.3;43.27;2
Estérel;6.85;43.5;3
Alpes|de Provence;6.05;44.05;2
Baronnies;5.3;44.33;3
Diois;5.4;44.7;3
Vercors;5.45;45.0;2
Chartreuse;5.8;45.36;2
Bauges;6.15;45.66;3
Belledonne;5.97;45.2;3
Écrins;6.3;44.9;2
Vanoise;6.78;45.36;2
Massif|du Mont-Blanc;6.86;45.88;2
Bresse;5.2;46.55;2
Dombes;5.05;46.0;2
Beaujolais;4.55;46.08;2
Charolais;4.2;46.45;2
Lévézou;2.88;44.22;3
Ségala;2.3;44.3;3
Causse|du Larzac;3.2;43.93;3
Causse|Méjean;3.5;44.24;3
Causse|de Sauveterre;3.3;44.38;3
Causse|Comtal;2.65;44.43;3
Viadène;2.8;44.76;3
Châtaigneraie;2.35;44.75;3
Mont Lozère;3.75;44.43;3
Mont Aigoual;3.58;44.12;3
Devès;3.72;45.0;3
Mézenc;4.2;44.92;3
Boutières;4.38;44.96;3
Coirons;4.55;44.68;3
Livradois;3.62;45.55;3
Monts|Dore;2.82;45.55;3
Cézallier;3.0;45.33;3
Artense;2.55;45.45;3
Combrailles;2.65;46.0;3
Monts|de la Madeleine;3.75;46.05;3
Monts|du Lyonnais;4.45;45.65;3
Pilat;4.6;45.37;3
Plateau|de Millevaches;2.05;45.6;2
Monts|de Lacaune;2.65;43.7;3
Espinouse;2.95;43.58;3
Sidobre;2.45;43.65;3
Minervois;2.7;43.3;3
Lauragais;1.8;43.4;3
Albères;3.0;42.47;3
Canigou;2.45;42.53;3
Cerdagne;2.0;42.45;3
Capcir;2.15;42.68;3
Couserans;1.1;42.9;3
Comminges;0.7;43.05;3
Bigorre;0.1;43.05;3
Chablais;6.6;46.25;3
Bornes;6.3;45.97;3
Aravis;6.47;45.88;3
Beaufortain;6.62;45.7;3
Tarentaise;6.6;45.52;3
Maurienne;6.45;45.25;3
Grandes|Rousses;6.13;45.15;3
Taillefer;5.92;45.05;3
Oisans;6.1;44.98;3
Trièves;5.68;44.84;3
Dévoluy;5.9;44.68;3
Champsaur;6.17;44.7;3
Queyras;6.85;44.75;3
Ubaye;6.7;44.42;3
Mercantour;7.1;44.15;2
Préalpes|de Nice;7.2;43.85;3
Mont|Ventoux;5.28;44.17;3
Montagne|de Lure;5.75;44.12;3
Monts|de Vaucluse;5.3;43.98;3
Plateau|de Valensole;5.95;43.83;3
Alpilles;4.85;43.76;3
Sainte-Victoire;5.57;43.53;3
Sainte-Baume;5.75;43.33;3
Bugey;5.55;45.88;3
Revermont;5.35;46.3;3
Vosges|du Nord;7.45;48.95;3
Thiérache;4.0;49.9;3
Alpes|mancelles;-0.05;48.36;3
Bocage|normand;-0.95;48.78;3
Mauges;-0.9;47.2;3
Castagniccia;9.4;42.4;3
Balagne;8.95;42.57;3
Marche;1.9;46.2;2
Rouergue;2.5;44.38;2
Albigeois;2.05;43.95;3
Boischaut;1.95;46.62;3
Champagne|berrichonne;2.0;46.95;3
Angoumois;0.2;45.72;3
Gévaudan;3.35;44.6;3
Vivarais;4.5;44.85;2
Garrigues;3.8;43.82;3
Planèze;3.0;45.07;3
Causse|de Gramat;1.7;44.72;3
Causse|de Limogne;1.75;44.4;3
Nivernais;3.4;47.1;2
Mâconnais;4.75;46.4;3
Terres|Froides;5.35;45.52;3
Bièvre;5.22;45.38;3
Valloire;4.95;45.28;3
Plateau|de Chambaran;5.2;45.24;3
Alpes|de Savoie;6.4;45.55;2
Alpes|du Dauphiné;6.05;44.95;2
Bordelais;-0.45;44.85;3
Bazadais;-0.2;44.4;3
Pays|d'Albret;0.0;44.12;3
Agenais;0.6;44.3;2
Pays|de Serres;0.95;44.3;3
Chalosse;-0.6;43.68;3
Lomagne;0.8;43.88;3
Double;0.25;45.15;3
Périgord|blanc;0.7;45.22;3
Périgord|noir;1.2;44.88;3
Plateau|de Lannemezan;0.35;43.12;3
Petites|Pyrénées;0.9;43.15;3
", sep = ";", stringsAsFactors = FALSE, encoding = "UTF-8")

# Hiérarchie typographique des cartes murales (Kaeppelin, Vidal de la Blache) :
# montagnes, massifs, causses et plateaux en capitales droites ; « pays »
# (Beauce, Rouergue, Limagne…) en italique. Les grands ensembles (rang 1)
# sont tous en capitales.
.massifs_noms <- c("Corse", "Ardennes", "Morvan", "Aubrac", "Margeride", "Cévennes",
  "Corbières", "Vercors", "Chartreuse", "Bauges", "Belledonne", "Écrins", "Vanoise",
  "Lévézou", "Mézenc", "Boutières", "Coirons", "Devès", "Livradois", "Cézallier", "Pilat",
  "Espinouse", "Sidobre", "Albères", "Canigou", "Chablais", "Bornes", "Aravis",
  "Beaufortain", "Grandes|Rousses", "Taillefer", "Dévoluy", "Mercantour", "Alpilles",
  "Sainte-Victoire", "Sainte-Baume", "Luberon", "Estérel", "Baronnies", "Vosges|du Nord",
  "Alpes|mancelles", "Collines|normandes", "Landes|de Lanvaux", "Ségala", "Garrigues",
  "Combrailles", "Planèze", "Alpes|de Savoie", "Alpes|du Dauphiné", "Alpes|de Provence",
  "Préalpes|de Nice", "Argonne", "Petites|Pyrénées")
.regions_nat$massif <- .regions_nat$rang == 1 | .regions_nat$nom %in% .massifs_noms |
  grepl("^(Mont|Massif|Montagne|Causse|Plateau|Chaîne|Grands)", .regions_nat$nom)
# chaînes allongées écrites le long de leur axe, sur une ligne (degrés)
.regions_nat$angle <- 0
local({
  a <- c("Cévennes" = 48, "Margeride" = -58, "Coirons" = -35, "Jura" = 52,
         "Monts|de la Madeleine" = -80, "Chaîne|des Puys" = 80, "Belledonne" = 62,
         "Vosges" = 72, "Boutières" = 35, "Monts|du Forez" = -75, "Espinouse" = 25,
         "Corbières" = 0, "Monts|du Lyonnais" = 0)
  i <- match(names(a), .regions_nat$nom)
  .regions_nat$angle[i[!is.na(i)]] <<- a[!is.na(i)]
})

# Choisit les noms à écrire selon la taille de la carte (rang 1 sur la
# France, rangs 1-2 sur une grande région, 2-3 sur un département ou moins), sur
# terre, hors légende, échelle et noms de mers, sans chevauchement (les rangs
# les plus hauts d'abord). Chaque nom peut glisser un peu autour de son
# ancrage pour éviter les villes (`obstacles` : matrice xmin, xmax, ymin,
# ymax). Renvoie X, Y, nom (avec retour à la ligne), taille, angle, police
# (capitales droites pour les massifs, italique pour les pays) et rectangle
# occupé.
placer_regions <- function(bb, mnt, u_mm, taille, interdits = list(), obstacles = NULL) {
  if (is.null(mnt)) return(NULL)
  crs <- sf::st_crs(mnt)
  d <- .regions_nat
  xy <- tryCatch(sf::sf_project("EPSG:4326", crs$wkt, cbind(d$lon, d$lat)),
                 error = function(e) NULL)
  if (is.null(xy)) return(NULL)
  dx <- bb[["xmax"]] - bb[["xmin"]]; dy <- bb[["ymax"]] - bb[["ymin"]]
  cote <- max(dx, dy) / 1000
  rangs <- if (cote > 600) 1 else if (cote > 250) 1:2 else 2:3
  # taille des lettres selon le rang et l'échelle
  f_rang <- if (cote > 600) c(1.35, 1, 0.85) else if (cote > 250) c(1.6, 1.05, 0.9) else
    c(1.8, 1.15, 0.95)
  d$X <- xy[, 1]; d$Y <- xy[, 2]
  d <- d[d$rang %in% rangs, ]
  d <- d[d$X > bb[["xmin"]] & d$X < bb[["xmax"]] & d$Y > bb[["ymin"]] & d$Y < bb[["ymax"]], ]
  if (!nrow(d)) return(NULL)
  d <- d[order(d$rang), ]
  chev <- function(a, b) a[1] < b[2] && b[1] < a[2] && a[3] < b[4] && b[3] < a[4]
  n_obs <- function(r) {
    if (is.null(obstacles) || !nrow(obstacles)) return(0)
    sum(r[1] < obstacles[, 2] & obstacles[, 1] < r[2] & r[3] < obstacles[, 4] &
          obstacles[, 3] < r[4])
  }
  pris <- list()
  out <- list()
  for (i in seq_len(nrow(d))) {
    a <- d$angle[i] * pi / 180
    lignes <- strsplit(d$nom[i], "|", fixed = TRUE)[[1]]
    if (a != 0) lignes <- paste(lignes, collapse = " ")
    if (d$massif[i]) lignes <- toupper(lignes)
    # taille pleine, puis un peu réduite si la place manque (rivières,
    # villes déjà posées)
    meilleur <- NULL
    for (f_t in c(1, 0.82)) {
      t_i <- taille * f_rang[d$rang[i]] * f_t
      # capitales plus larges que l'italique
      larg <- max(nchar(lignes)) * (if (d$massif[i]) 0.68 else 0.56) * t_i * u_mm
      haut <- (0.75 + 1.2 * (length(lignes) - 1)) * t_i * u_mm
      # emprise du texte tourné
      lx <- abs(cos(a)) * larg + abs(sin(a)) * haut
      ly <- abs(sin(a)) * larg + abs(cos(a)) * haut
      # positions possibles, de la plus proche à la plus lointaine (glissement
      # limité : un nom reste sur son massif)
      pas <- min(larg, 25 * u_mm)
      dec <- expand.grid(fx = c(0, -0.2, 0.2, -0.4, 0.4, -0.6, 0.6),
                         fy = c(0, 0.5, -0.5, 1, -1, 1.6, -1.6))
      dec$dist <- sqrt(dec$fx^2 + (dec$fy * 0.3)^2)
      dec <- dec[order(dec$dist), ]
      for (k in seq_len(nrow(dec))) {
        cx <- d$X[i] + dec$fx[k] * pas; cy <- d$Y[i] + dec$fy[k] * min(haut, 8 * u_mm)
        r <- c(cx - lx / 2, cx + lx / 2, cy - ly / 2, cy + ly / 2)
        if (r[1] < bb[["xmin"]] + 0.04 * dx || r[2] > bb[["xmax"]] - 0.04 * dx ||
            r[3] < bb[["ymin"]] + 0.04 * dy || r[4] > bb[["ymax"]] - 0.04 * dy) next
        if (any(vapply(c(interdits, pris), function(b) chev(r, b), TRUE))) next
        # sur terre : la plus grande partie du nom, le long du texte
        s_ <- rep(seq(-larg / 2, larg / 2, length.out = 9), 3)
        t_ <- rep(c(-haut / 2, 0, haut / 2), each = 9)
        px <- cx + s_ * cos(a) - t_ * sin(a); py <- cy + s_ * sin(a) + t_ * cos(a)
        v <- terra::extract(mnt, cbind(px, py))[, 1]
        if (mean(!is.na(v)) < 0.8) next
        sc <- n_obs(r) * 10 + dec$dist[k]
        if (is.null(meilleur) || sc < meilleur$sc) meilleur <- list(sc = sc, r = r, x = cx, y = cy, t = t_i)
        if (sc < 1) break
      }
      if (!is.null(meilleur) && meilleur$sc < 10) break
    }
    # un pays ou un massif ne recouvre jamais une ville ; un grand ensemble
    # (rang 1) le peut, au mieux
    if (is.null(meilleur) || (d$rang[i] > 1 && meilleur$sc >= 10)) next
    r <- meilleur$r
    pris[[length(pris) + 1]] <- r
    out[[length(out) + 1]] <- data.frame(
      nom = paste(lignes, collapse = "\n"), X = meilleur$x, Y = meilleur$y, taille = meilleur$t,
      rang = d$rang[i], angle = d$angle[i],
      police = if (d$massif[i]) "plain" else "italic",
      xmin = r[1], xmax = r[2], ymin = r[3], ymax = r[4])
  }
  if (!length(out)) return(NULL)
  do.call(rbind, out)
}
