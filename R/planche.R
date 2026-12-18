#' Assembler une ou plusieurs cartes sur une planche (A4 à A0, sur mesure)
#'
#' Réunit plusieurs cartes de [plot_carto()] sur une même feuille, en grille,
#' toutes de la même taille et bien alignées : chaque carte est recadrée
#' autour de son centre aux proportions de sa case, puis redessinée (relief
#' compris) à la résolution de la feuille. Les cartes sont posées dans
#' l'ordre donné, ligne par ligne. Le fond de la page reprend le papier de
#' la première carte (bleu nuit pour `"nuit"`, papier vieilli pour les
#' styles anciens).
#'
#' @param ... Les cartes (résultats de [plot_carto()]), dans l'ordre de
#'   lecture, ou une seule liste de cartes.
#' @param fichier Fichier à écrire : `.png`, `.jpg`, `.tiff` ou `.pdf`.
#' @param format `"A4"`, `"A3"` (par défaut), `"A2"`, `"A1"`, `"A0"`, ou un
#'   format sur mesure `c(largeur, hauteur)` en cm : `c(30, 40)` pour un
#'   cadre 30 × 40 en portrait, `c(40, 30)` en paysage.
#' @param orientation `"portrait"` ou `"paysage"` (formats A seulement).
#' @param ncol Nombre de colonnes (par défaut : 2, ou 1 pour une seule carte).
#' @param titre Titre de la planche, en haut (facultatif).
#' @param sous_titre Ligne sous le titre (facultatif).
#' @param marge_cm Marge autour de la planche, en cm.
#' @param ecart_cm Écart entre les cartes, en cm.
#' @param dpi Résolution de l'image (300 pour l'impression).
#' @return Le chemin du fichier, invisiblement.
#' @examples
#' \dontrun{
#' n <- plot_carto(get_carto("Nantes"), style = "nuit", titre = "Nantes")
#' r <- plot_carto(get_carto("Rodez"), style = "nuit", titre = "Rodez")
#' planche(n, r, fichier = "planche.png", format = "A4", orientation = "paysage")
#' }
#' @export
planche <- function(..., fichier = "planche.png", format = "A3",
                    orientation = c("portrait", "paysage"), ncol = NULL,
                    titre = NULL, sous_titre = NULL, marge_cm = 1.5, ecart_cm = 0.8,
                    dpi = 300) {
  cartes <- list(...)
  if (length(cartes) == 1 && !inherits(cartes[[1]], "ggplot")) cartes <- cartes[[1]]
  if (!length(cartes) || !all(vapply(cartes, inherits, TRUE, "ggplot")))
    stop("planche() attend des cartes faites par plot_carto().", call. = FALSE)
  if (!requireNamespace("ragg", quietly = TRUE))
    stop("planche() demande le package ragg : install.packages(\"ragg\").", call. = FALSE)
  orientation <- match.arg(orientation)
  if (is.numeric(format)) {
    # format sur mesure : c(largeur, hauteur) en cm, par exemple c(30, 40)
    if (length(format) != 2 || any(is.na(format)) || any(format < 5))
      stop("format sur mesure : c(largeur, hauteur) en cm, par exemple c(30, 40).",
           call. = FALSE)
    dims <- format
    orientation <- if (format[1] > format[2]) "paysage" else "portrait"
    format <- paste0(format[1], " x ", format[2], " cm")
  } else {
    format <- toupper(format)
    if (!format %in% names(.formats_papier))
      stop("format doit être ", paste(names(.formats_papier), collapse = ", "),
           " ou c(largeur, hauteur) en cm.", call. = FALSE)
    dims <- .formats_papier[[format]]
    if (orientation == "paysage") dims <- rev(dims)
  }
  ext <- tolower(tools::file_ext(fichier))
  if (!ext %in% c("png", "jpg", "jpeg", "tiff", "pdf"))
    stop("fichier : .png, .jpg, .tiff ou .pdf.", call. = FALSE)
  W <- dims[1]
  H <- dims[2]
  n <- length(cartes)
  ncol <- ncol %||% if (n == 1) 1 else 2
  nrow <- ceiling(n / ncol)
  info1 <- cartes[[1]]$fondcarto %||% list()
  papier <- info1$papier %||% "white"
  encre <- if (isTRUE(info1$appel$style %in% names(.styles)))
    style_complet(.styles[[info1$appel$style]])$encre %||% "grey10" else "grey10"
  police <- info1$police %||% ""
  # bandeau du titre de la planche
  h_titre <- (if (!is.null(titre)) 1.6 else 0) + (if (!is.null(sous_titre)) 0.8 else 0) +
    (if (!is.null(titre) || !is.null(sous_titre)) 0.6 else 0)
  cw <- (W - 2 * marge_cm - (ncol - 1) * ecart_cm) / ncol
  ch <- (H - 2 * marge_cm - h_titre - (nrow - 1) * ecart_cm) / nrow
  if (cw <= 2 || ch <= 2) stop("Cases trop petites : moins de cartes par feuille ?",
                               call. = FALSE)
  # chaque carte est dessinée comme une carte de 16 cm de large, puis
  # agrandie ou réduite à sa case (texte et symboles dans les mêmes
  # proportions sur toutes les cartes)
  l16 <- 16; h16 <- l16 * ch / cw
  px_case <- round(cw / 2.54 * dpi)
  images <- vector("list", n)
  pb <- barre("Cartes de la planche", n)
  for (i in seq_len(n)) {
    p <- cartes[[i]]
    appel <- p$fondcarto$appel
    if (!is.null(appel)) {
      a_titre <- !is.null(appel$titre) && !isFALSE(appel$titre) &&
        !identical(appel$pos_titre, "dedans")
      a_source <- !isFALSE(appel$source)
      # hauteur de la carte seule : case moins titre, source et marges
      h_carte <- h16 - 0.45 - (if (a_titre) 0.95 * (appel$taille_titre %||% 1) else 0) -
        (if (a_source) 0.75 else 0)
      appel$fond <- recadrer_fond(appel$fond, h_carte / (l16 - 0.5))
      appel$px_max <- max(appel$px_max %||% 1500, min(4000, round(px_case * 1.1)))
      p2 <- tryCatch(suppressMessages(do.call(dessiner_fond, appel)), error = function(e) {
        warning("Carte ", i, " : recadrage impossible (", conditionMessage(e),
                "), carte gardée telle quelle.", call. = FALSE)
        NULL
      })
      if (!is.null(p2)) p <- ajouter_couches_utilisateur(p, p2)
    }
    capture <- ragg::agg_capture(width = l16, height = h16, units = "cm",
                                 res = dpi * cw / l16, background = papier)
    tryCatch({
      print(p)
      images[[i]] <- capture(native = TRUE)
    }, finally = grDevices::dev.off())
    avancer(pb)
  }
  ouvrir <- switch(ext,
    png = function() ragg::agg_png(fichier, width = W, height = H, units = "cm", res = dpi,
                                   background = papier),
    jpg = , jpeg = function() ragg::agg_jpeg(fichier, width = W, height = H, units = "cm",
                                             res = dpi, background = papier, quality = 92),
    tiff = function() ragg::agg_tiff(fichier, width = W, height = H, units = "cm", res = dpi,
                                     background = papier, compression = "lzw"),
    pdf = function() grDevices::cairo_pdf(fichier, width = W / 2.54, height = H / 2.54,
                                          bg = papier))
  ouvrir()
  tryCatch({
    grid::grid.newpage()
    grid::grid.rect(gp = grid::gpar(fill = papier, col = NA))
    cm <- function(x) grid::unit(x, "cm")
    y_haut <- H - marge_cm
    if (!is.null(titre)) {
      grid::grid.text(titre, x = cm(W / 2), y = cm(y_haut - 0.8),
                      gp = grid::gpar(fontsize = 30, fontface = "bold", col = encre,
                                      fontfamily = police))
      y_haut <- y_haut - 1.6
    }
    if (!is.null(sous_titre)) {
      grid::grid.text(sous_titre, x = cm(W / 2), y = cm(y_haut - 0.4),
                      gp = grid::gpar(fontsize = 15, col = encre, fontfamily = police))
      y_haut <- y_haut - 0.8
    }
    if (h_titre > 0) y_haut <- y_haut - 0.6
    # dernière ligne incomplète : cartes centrées
    for (i in seq_len(n)) {
      li <- (i - 1) %/% ncol; co <- (i - 1) %% ncol
      n_ligne <- min(ncol, n - li * ncol)
      x0 <- marge_cm + (ncol - n_ligne) * (cw + ecart_cm) / 2 + co * (cw + ecart_cm)
      y0 <- y_haut - li * (ch + ecart_cm)
      grid::grid.raster(images[[i]], x = cm(x0), y = cm(y0), width = cm(cw), height = cm(ch),
                        just = c("left", "top"), interpolate = TRUE)
    }
  }, finally = grDevices::dev.off())
  message("Planche ", format, " (", orientation, ", ", n, " cartes) : ",
          normalizePath(fichier))
  invisible(fichier)
}

# Recadre un fond autour de son centre aux proportions hauteur/largeur
# `ratio` (on retire de la largeur ou de la hauteur, jamais on n'ajoute :
# les données ne couvrent que l'emprise d'origine).
recadrer_fond <- function(fond, ratio) {
  bb <- fond$emprise
  w <- bb[["xmax"]] - bb[["xmin"]]; h <- bb[["ymax"]] - bb[["ymin"]]
  cx <- (bb[["xmax"]] + bb[["xmin"]]) / 2; cy <- (bb[["ymax"]] + bb[["ymin"]]) / 2
  if (h / w > ratio) h <- w * ratio else w <- h / ratio
  bb[["xmin"]] <- cx - w / 2; bb[["xmax"]] <- cx + w / 2
  bb[["ymin"]] <- cy - h / 2; bb[["ymax"]] <- cy + h / 2
  fond$emprise <- bb
  fond
}
