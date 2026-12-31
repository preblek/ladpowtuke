# A single ggplot has no suffix. Lists use the transformation names as suffixes.
ladder_save <- function(plot, filename, formats = NULL, width = 7, height = 5,
                        units = "in", dpi = 300, overwrite = FALSE, ...) {
  if (!is.character(filename) || length(filename) != 1L || is.na(filename) ||
      !nzchar(filename) || endsWith(filename, "/") || grepl("%", filename, fixed = TRUE))
    stop("Supply one filename without a percent placeholder.", call. = FALSE)
  if (!is.logical(overwrite) || length(overwrite) != 1L || is.na(overwrite))
    stop("'overwrite' must be TRUE or FALSE.", call. = FALSE)
  filename <- path.expand(filename)
  ext <- tools::file_ext(filename)
  allowed <- c("pdf", "png", "svg", "jpeg", "jpg", "tiff", "tif", "eps")
  if (is.null(formats)) {
    formats <- ext
    filename <- tools::file_path_sans_ext(filename)
  } else if (tolower(ext) %in% allowed) {
    stop("Use a filename without an extension when specifying 'formats'.",
         call. = FALSE)
  }
  if (!is.character(formats) || !length(formats) ||
      !all(tolower(formats) %in% allowed) || anyDuplicated(tolower(formats)))
    stop("Supply distinct formats from ", paste(allowed, collapse = ", "), ".",
         call. = FALSE)
  if ("svg" %in% tolower(formats) && !capabilities("cairo"))
    stop("SVG export requires an R build with Cairo support.", call. = FALSE)

  if (inherits(plot, "ggplot")) {
    plots <- list(plot)
    stems <- filename
  } else {
    keys <- names(plot)
    if (!is.list(plot) || !length(plot) || is.null(keys) || anyNA(keys) ||
        anyDuplicated(tolower(keys)) || !all(grepl("^[A-Za-z0-9_-]+$", keys)) ||
        !all(vapply(plot, inherits, logical(1), what = "ggplot")))
      stop("Use a ggplot or a named list of ggplots with unique file-safe names.",
           call. = FALSE)
    plots <- plot
    stems <- paste0(filename, "_", keys)
  }
  idx <- rep(seq_along(plots), each = length(formats))
  paths <- paste0(stems[idx], ".", formats)
  if (!overwrite && any(file.exists(paths)))
    stop("File already exists: ", paths[which(file.exists(paths))[1L]],
         ". Set overwrite = TRUE to replace existing files.", call. = FALSE)
  folder <- dirname(filename)
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE))
    stop("Could not create output directory.", call. = FALSE)
  for (i in seq_along(paths)) {
    ext <- tolower(tools::file_ext(paths[i]))
    device <- if (ext == "svg") grDevices::svg else ext
    ggplot2::ggsave(filename = paths[i], plot = plots[[idx[i]]], device = device,
                    width = width, height = height, units = units, dpi = dpi, ...)
  }
  invisible(paths)
}
