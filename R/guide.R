#' Ouvrir le guide illustré de fondcarto
#'
#' Construit le guide (la vignette du package, avec de nombreux exemples
#' ggplot2, tmap, mapsf et terra) à partir des vraies données IGN, puis
#' l'ouvre. Utile si le package a été installé sans ses vignettes, ou si
#' Quarto n'était pas disponible à l'installation.
#'
#' Avec Quarto (installé avec RStudio récent), le guide a sa mise en page
#' complète : sommaire latéral, onglets, encadrés. Sans Quarto, il est
#' construit avec R Markdown, plus simplement. La première construction
#' télécharge deux territoires (quelques minutes) ; les suivantes utilisent
#' le cache.
#'
#' @param dossier Dossier où écrire `guide_fondcarto.html`.
#' @param ouvrir Ouvrir le guide une fois construit.
#' @return Invisiblement, le chemin du fichier HTML.
#' @export
guide_fondcarto <- function(dossier = getwd(), ouvrir = interactive()) {
  src <- system.file("guide", "fondcarto.qmd", package = "fondcarto")
  if (!nzchar(src)) stop("Guide introuvable dans le package.", call. = FALSE)
  tmp <- tempfile("guide_"); dir.create(tmp)
  qmd <- file.path(tmp, "guide_fondcarto.qmd")
  file.copy(src, qmd)
  file.copy(file.path(dirname(src), "logo.png"), tmp)
  file.copy(file.path(dirname(src), "fondcarto.css"), tmp)
  html <- file.path(tmp, "guide_fondcarto.html")
  quarto_cli <- Sys.which("quarto")
  if (requireNamespace("quarto", quietly = TRUE) && !is.null(quarto::quarto_path())) {
    quarto::quarto_render(qmd, quiet = TRUE)
  } else if (nzchar(quarto_cli)) {
    old <- setwd(tmp); on.exit(setwd(old), add = TRUE)
    status <- system2(quarto_cli, c("render", shQuote(basename(qmd)), "--quiet"))
    if (status != 0) stop("La construction du guide avec Quarto a \u00e9chou\u00e9.", call. = FALSE)
  } else {
    if (!requireNamespace("rmarkdown", quietly = TRUE))
      stop("Il faut Quarto ou le package rmarkdown pour construire le guide.", call. = FALSE)
    message("Quarto absent : guide construit avec R Markdown (mise en page simplifi\u00e9e).")
    rmarkdown::render(qmd, output_file = basename(html), quiet = TRUE,
                      output_format = rmarkdown::html_document(
                        toc = TRUE, toc_float = TRUE, number_sections = TRUE,
                        theme = "cosmo", self_contained = TRUE))
  }
  dest <- file.path(dossier, "guide_fondcarto.html")
  file.copy(html, dest, overwrite = TRUE)
  message("Guide : ", normalizePath(dest))
  if (ouvrir) utils::browseURL(dest)
  invisible(dest)
}
