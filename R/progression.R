# Barres de progression (package cli, déjà installé avec ggplot2).
# Elles n'apparaissent que pour une opération qui dure plus de 2 s, et
# s'effacent à la fin. options(fondcarto.progression = FALSE) les coupe.

progression_active <- function() {
  isTRUE(getOption("fondcarto.progression", TRUE)) &&
    requireNamespace("cli", quietly = TRUE)
}

# Barre liée à la fonction appelante : fermée automatiquement à sa sortie
barre <- function(texte, total, .envir = parent.frame()) {
  if (!progression_active()) return(NULL)
  cli::cli_progress_bar(
    name = texte, total = total, clear = TRUE, .envir = .envir,
    format = paste0("{cli::pb_name} {cli::pb_bar} {cli::pb_current}/{cli::pb_total}",
                    " | {cli::pb_elapsed} | reste {cli::pb_eta}"))
}

avancer <- function(id, n = 1, total = NULL, texte = NULL, .envir = parent.frame()) {
  if (is.null(id)) return(invisible())
  args <- list(id = id, inc = n, .envir = .envir)
  if (!is.null(total)) args$total <- total
  if (!is.null(texte)) args$status <- texte
  do.call(cli::cli_progress_update, args)
  invisible()
}

# Étape de durée inconnue (dessin, export) : « Dessin de la carte… » puis
# « ✔ Dessin de la carte [3.1s] »
etape <- function(texte, .envir = parent.frame()) {
  if (!progression_active()) return(NULL)
  cli::cli_progress_step(texte, .envir = .envir)
}
