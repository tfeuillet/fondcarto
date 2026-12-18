# Dossier du cache de fondcarto

Par défaut, le dossier standard de R pour les caches utilisateur
(`tools::R_user_dir("fondcarto", "cache")`). On peut le changer avec
`options(fondcarto.cache = "mon/dossier")`, ou une fois pour toutes avec
la variable d'environnement `FONDCARTO_CACHE` (dans `.Renviron`).

## Utilisation

``` r
dossier_cache()
```

## Valeur de retour

Le chemin du dossier (créé s'il n'existe pas).

## Détails

Le cache est un simple dossier de fichiers : on peut le copier sur une
autre machine ou le partager (dossier réseau, dossier commun sur un
serveur RStudio) pour réutiliser des données déjà téléchargées.
