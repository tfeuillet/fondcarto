# Polices des styles anciens. Les fichiers (licence libre OFL, Google Fonts)
# sont téléchargés une fois dans le cache de fondcarto, puis déclarés avec
# systemfonts : ils s'affichent avec les sorties ragg (export PNG de
# exporter_carte(), et le panneau Plots de RStudio réglé sur le moteur AGG).

.depot_gf <- "https://raw.githubusercontent.com/google/fonts/main/ofl/"
.polices <- list(
  # styles modernes : linéales lisibles, dessinées pour l'écran
  "Fira Sans" = list(dossier = "firasans", plain = "FiraSans-Regular.ttf",
                     italic = "FiraSans-Italic.ttf", bold = "FiraSans-Bold.ttf",
                     bolditalic = "FiraSans-BoldItalic.ttf"),
  "Fira Sans Condensed" = list(dossier = "firasanscondensed",
                               plain = "FiraSansCondensed-Regular.ttf",
                               italic = "FiraSansCondensed-Italic.ttf",
                               bold = "FiraSansCondensed-Bold.ttf",
                               bolditalic = "FiraSansCondensed-BoldItalic.ttf"),
  "Alegreya Sans" = list(dossier = "alegreyasans", plain = "AlegreyaSans-Regular.ttf",
                         italic = "AlegreyaSans-Italic.ttf", bold = "AlegreyaSans-Bold.ttf",
                         bolditalic = "AlegreyaSans-BoldItalic.ttf"),
  "PT Sans" = list(dossier = "ptsans", plain = "PT_Sans-Web-Regular.ttf",
                   italic = "PT_Sans-Web-Italic.ttf", bold = "PT_Sans-Web-Bold.ttf",
                   bolditalic = "PT_Sans-Web-BoldItalic.ttf"),
  # école : didone du XIXe siècle, celle des cartes murales et des manuels
  "Old Standard TT" = list(dossier = "oldstandardtt", plain = "OldStandard-Regular.ttf",
                           italic = "OldStandard-Italic.ttf", bold = "OldStandard-Bold.ttf",
                           bolditalic = "OldStandard-Italic.ttf"),
  # panorama : garalde des ouvrages du début du XXe siècle
  "Crimson Text" = list(dossier = "crimsontext", plain = "CrimsonText-Regular.ttf",
                        italic = "CrimsonText-Italic.ttf", bold = "CrimsonText-Bold.ttf",
                        bolditalic = "CrimsonText-BoldItalic.ttf"),
  # Cassini : caractères de Fell (XVIIe s.), numérisés par Igino Marini
  "IM FELL English" = list(dossier = "imfellenglish", plain = "IMFeENrm28P.ttf",
                           italic = "IMFeENit28P.ttf", bold = "IMFeENrm28P.ttf",
                           bolditalic = "IMFeENit28P.ttf")
)

#' Installer les polices des styles anciens
#'
#' Télécharge (une fois, dans le cache) les polices libres (licence OFL,
#' Google Fonts) des styles de [plot_fond()] et les déclare pour la session :
#' Fira Sans (`"couleur"`, `"relief"`), Alegreya Sans (`"publi"`), PT Sans
#' (`"sobre"`), Fira Sans Condensed (`"suisse"`), Old Standard TT (`"ecole"`),
#' Crimson Text (`"panorama"`) et IM FELL English (`"cassini"`). C'est fait
#' tout seul au premier dessin de chaque style ; cette fonction les installe
#' toutes d'un coup. Pour garder les polices par défaut de R :
#' `options(fondcarto.polices = FALSE)`.
#'
#' Il faut les packages systemfonts et ragg. Les exports de
#' [exporter_carte()] utilisent alors la police ; dans RStudio, choisissez
#' aussi Tools > Global Options > General > Graphics > Backend : AGG.
#' Sans eux, une police à empattements ordinaire est utilisée.
#'
#' @param forcer Retélécharger même si les fichiers sont déjà là.
#' @return Invisiblement, `TRUE` si les polices sont utilisables.
#' @export
installer_polices <- function(forcer = FALSE) {
  ok <- vapply(names(.polices), function(n) installer_police(n, forcer = forcer,
                                                              silencieux = FALSE),
               logical(1))
  invisible(all(ok))
}

installer_police <- function(nom, forcer = FALSE, silencieux = TRUE) {
  if (!requireNamespace("systemfonts", quietly = TRUE)) {
    if (!silencieux) message("Installez le package systemfonts (et ragg) pour les ",
                             "polices des styles anciens.")
    return(FALSE)
  }
  p <- .polices[[nom]]
  if (is.null(p)) return(FALSE)
  dossier <- file.path(dossier_cache(), "polices")
  dir.create(dossier, showWarnings = FALSE, recursive = TRUE)
  noms <- unique(c(p$plain, p$italic, p$bold, p$bolditalic))
  fichiers <- file.path(dossier, noms)
  for (i in seq_along(fichiers))
    if (forcer || !file.exists(fichiers[i]) || file.size(fichiers[i]) < 1000) {
      if (i == 1) message("Police \u00ab ", nom, " \u00bb : t\u00e9l\u00e9chargement (une fois)...")
      r <- tryCatch(utils::download.file(paste0(.depot_gf, p$dossier, "/", noms[i]),
                                         fichiers[i], mode = "wb", quiet = TRUE),
                    error = function(e) 1, warning = function(w) 1)
      if (!identical(r, 0L) && !identical(r, 0)) {
        unlink(fichiers[i])
        if (!silencieux) message("  \u00e9chec du t\u00e9l\u00e9chargement de ", noms[i])
        return(FALSE)
      }
    }
  f <- function(x) file.path(dossier, x)
  copier_polices_utilisateur(fichiers)
  ok <- tryCatch({
    # déjà connue du système (copiée lors d'une session précédente) : systemfonts
    # refuse alors de la déclarer une seconde fois, et ce n'est pas utile
    if (!nom %in% systemfonts::registry_fonts()$family &&
        !nom %in% systemfonts::system_fonts()$family)
      systemfonts::register_font(nom, plain = f(p$plain), bold = f(p$bold),
                                 italic = f(p$italic), bolditalic = f(p$bolditalic))
    TRUE
  }, error = function(e) FALSE)
  if (ok && !silencieux) message("Police « ", nom, " » prête (", dossier, ").")
  ok
}

# Nom de police utilisable pour un style : la police choisie si elle est
# disponible, sinon celle de R (à empattements pour les styles anciens)
police_style <- function(nom, ancien = FALSE) {
  repli <- if (isTRUE(ancien)) "serif" else ""
  if (is.null(nom) || nom %in% c("", "serif", "sans", "mono")) return(nom %||% "")
  if (isFALSE(getOption("fondcarto.polices", TRUE))) return(repli)
  cle <- paste0("police_", nom)
  if (!is.null(.memo[[cle]])) return(.memo[[cle]])
  ok <- requireNamespace("systemfonts", quietly = TRUE) &&
    (nom %in% systemfonts::registry_fonts()$family ||
       nom %in% systemfonts::system_fonts()$family ||
       installer_police(nom))
  if (!ok)
    message("Police \u00ab ", nom, " \u00bb indisponible : police par d\u00e9faut de R ",
            "(voir ?installer_polices).")
  res <- if (ok) nom else repli
  .memo[[cle]] <- res
  res
}

# Copie dans le dossier de polices de l'utilisateur (Linux, macOS) : les
# périphériques graphiques ordinaires (cairo, quartz : panneau Plots de
# RStudio, png()) trouvent alors aussi la police, après un redémarrage de R.
copier_polices_utilisateur <- function(fichiers) {
  sys <- Sys.info()[["sysname"]]
  dest <- switch(sys, Linux = file.path(Sys.getenv("HOME"), ".local", "share", "fonts"),
                 Darwin = file.path(Sys.getenv("HOME"), "Library", "Fonts"), NULL)
  if (is.null(dest) || !nzchar(Sys.getenv("HOME"))) return(invisible(FALSE))
  cibles <- file.path(dest, basename(fichiers))
  if (all(file.exists(cibles))) return(invisible(TRUE))
  ok <- tryCatch({
    dir.create(dest, showWarnings = FALSE, recursive = TRUE)
    all(file.copy(fichiers, cibles, overwrite = TRUE))
  }, error = function(e) FALSE)
  if (ok && sys == "Linux" && nzchar(Sys.which("fc-cache")))
    try(system2("fc-cache", c("-f", shQuote(dest)), stdout = FALSE, stderr = FALSE),
        silent = TRUE)
  if (ok && is.null(.memo$polices_copiees)) {
    .memo$polices_copiees <- TRUE
    message("Polices copi\u00e9es dans ", dest, " : red\u00e9marrez R une fois pour ",
            "les voir aussi dans le panneau Plots.")
  }
  invisible(ok)
}
