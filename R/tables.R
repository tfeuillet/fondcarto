# Codes et noms officiels (COG INSEE) des départements et régions
# (tables internes, utilisées par dep() et region())

departements <- data.frame(
  code = c("01", "02", "03", "04", "05", "06", "07", "08", "09", "10", "11", "12",
    "13", "14", "15", "16", "17", "18", "19", "2A", "2B", "21", "22", "23",
    "24", "25", "26", "27", "28", "29", "30", "31", "32", "33", "34", "35",
    "36", "37", "38", "39", "40", "41", "42", "43", "44", "45", "46", "47",
    "48", "49", "50", "51", "52", "53", "54", "55", "56", "57", "58", "59",
    "60", "61", "62", "63", "64", "65", "66", "67", "68", "69", "70", "71",
    "72", "73", "74", "75", "76", "77", "78", "79", "80", "81", "82", "83",
    "84", "85", "86", "87", "88", "89", "90", "91", "92", "93", "94", "95",
    "971", "972", "973", "974", "976"),
  nom = c("Ain", "Aisne", "Allier", "Alpes-de-Haute-Provence", "Hautes-Alpes",
    "Alpes-Maritimes", "Ard\u00e8che", "Ardennes", "Ari\u00e8ge", "Aube", "Aude",
    "Aveyron", "Bouches-du-Rh\u00f4ne", "Calvados", "Cantal", "Charente",
    "Charente-Maritime", "Cher", "Corr\u00e8ze", "Corse-du-Sud", "Haute-Corse",
    "C\u00f4te-d'Or", "C\u00f4tes-d'Armor", "Creuse", "Dordogne", "Doubs", "Dr\u00f4me",
    "Eure", "Eure-et-Loir", "Finist\u00e8re", "Gard", "Haute-Garonne", "Gers",
    "Gironde", "H\u00e9rault", "Ille-et-Vilaine", "Indre", "Indre-et-Loire", "Is\u00e8re",
    "Jura", "Landes", "Loir-et-Cher", "Loire", "Haute-Loire",
    "Loire-Atlantique", "Loiret", "Lot", "Lot-et-Garonne", "Loz\u00e8re",
    "Maine-et-Loire", "Manche", "Marne", "Haute-Marne", "Mayenne",
    "Meurthe-et-Moselle", "Meuse", "Morbihan", "Moselle", "Ni\u00e8vre", "Nord",
    "Oise", "Orne", "Pas-de-Calais", "Puy-de-D\u00f4me", "Pyr\u00e9n\u00e9es-Atlantiques",
    "Hautes-Pyr\u00e9n\u00e9es", "Pyr\u00e9n\u00e9es-Orientales", "Bas-Rhin", "Haut-Rhin", "Rh\u00f4ne",
    "Haute-Sa\u00f4ne", "Sa\u00f4ne-et-Loire", "Sarthe", "Savoie", "Haute-Savoie",
    "Paris", "Seine-Maritime", "Seine-et-Marne", "Yvelines", "Deux-S\u00e8vres",
    "Somme", "Tarn", "Tarn-et-Garonne", "Var", "Vaucluse", "Vend\u00e9e", "Vienne",
    "Haute-Vienne", "Vosges", "Yonne", "Territoire de Belfort", "Essonne",
    "Hauts-de-Seine", "Seine-Saint-Denis", "Val-de-Marne", "Val-d'Oise",
    "Guadeloupe", "Martinique", "Guyane", "La R\u00e9union", "Mayotte"),
  stringsAsFactors = FALSE)

regions <- data.frame(
  code = c("01", "02", "03", "04", "06", "11", "24", "27", "28", "32", "44", "52",
    "53", "75", "76", "84", "93", "94"),
  nom = c("Guadeloupe", "Martinique", "Guyane", "La R\u00e9union", "Mayotte",
    "\u00cele-de-France", "Centre-Val de Loire", "Bourgogne-Franche-Comt\u00e9",
    "Normandie", "Hauts-de-France", "Grand Est", "Pays de la Loire", "Bretagne",
    "Nouvelle-Aquitaine", "Occitanie", "Auvergne-Rh\u00f4ne-Alpes",
    "Provence-Alpes-C\u00f4te d'Azur", "Corse"),
  stringsAsFactors = FALSE)
