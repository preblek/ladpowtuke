check_units <- function(units) {
  if (!is.null(units) && (!is.character(units) || length(units) != 1L ||
                          is.na(units) || !nzchar(trimws(units))))
    stop("'units' must be a single nonempty label or NULL.", call. = FALSE)
}

ladder_changes <- function(from, to,
                           transformations = c("identity", "sqrt", "log", "asinh"),
                           units = NULL) {
  check_units(units)
  keys <- resolve_rungs(transformations)
  from <- resolve_input(from, NULL, substitute(from), NULL)$x
  to <- resolve_input(to, NULL, substitute(to), NULL)$x
  n <- max(length(from), length(to))
  if (!all(c(length(from), length(to)) %in% c(1L, n)))
    stop("Use equal lengths for 'from' and 'to', or supply one scalar.", call. = FALSE)
  out <- data.frame(from = rep_len(from, n), to = rep_len(to, n))
  for (key in keys) {
    change <- apply_rung(out$to, key)$y - apply_rung(out$from, key)$y
    change[!is.finite(change)] <- NA_real_
    out[[key]] <- change
  }
  structure(out, units = units, class = c("ladder_changes", "data.frame"))
}

print.ladder_changes <- function(x, ...) {
  units <- attr(x, "units", exact = TRUE)
  if (!is.null(units)) cat("Input units:", units, "\n")
  NextMethod("print")
  if (anyNA(x)) cat("NA indicates a missing, undefined or non-finite result.\n")
  invisible(x)
}

support_ids <- function(x, ids) {
  if (is.null(ids)) return(list())
  if (!is.data.frame(x))
    stop("Supply a data frame when using 'ids'.", call. = FALSE)
  if (is.character(ids) && is.null(names(ids)))
    ids <- stats::setNames(as.list(ids), ids)
  labels <- names(ids)
  if (!is.list(ids) || !length(ids) || is.null(labels) || anyNA(labels) ||
      any(!nzchar(trimws(labels))) || anyDuplicated(labels) ||
      any(labels %in% c("rows", "values")))
    stop("Use column names or a named list for 'ids'. Choose unique labels other than 'rows' and 'values'.",
         call. = FALSE)
  lapply(ids, function(cols) {
    if (!is.character(cols) || !length(cols) || anyNA(cols) || any(!nzchar(cols)) ||
        anyDuplicated(cols) || !all(cols %in% names(x)) ||
        any(cols %in% names(x)[duplicated(names(x))]))
      stop("Each ID must specify one or more distinct, existing columns.", call. = FALSE)
    # Integer codes avoid collisions between composite keys with separators.
    parts <- lapply(cols, function(nm) {
      z <- x[[nm]]
      if (!is.atomic(z) || !is.null(dim(z)))
        stop("ID columns must be atomic vectors.", call. = FALSE)
      out <- match(z, z)
      out[is.na(z)] <- NA_integer_
      out
    })
    as.data.frame(unname(parts), optional = TRUE)
  })
}

ladder_support <- function(x, variable = NULL, breaks = NULL, ids = NULL,
                           units = NULL) {
  check_units(units)
  input <- resolve_input(x, variable, substitute(x), substitute(variable))
  keys <- support_ids(x, ids)
  ok <- is.finite(input$x)
  v <- input$x[ok]
  if (!length(v)) stop("At least one finite observation is required.", call. = FALSE)
  if (is.null(breaks)) {
    breaks <- unique(stats::quantile(v, c(.25, .5, .75), names = FALSE))
    breaks <- breaks[breaks < max(v)]
  } else {
    if (!is.numeric(breaks) || !is.null(dim(breaks)) || !length(breaks) ||
        anyNA(breaks) || is.unsorted(breaks, strictly = TRUE))
      stop("'breaks' must be strictly increasing numeric cut points.", call. = FALSE)
    breaks <- as.numeric(breaks[is.finite(breaks)])
  }
  edges <- c(-Inf, breaks, Inf)
  n <- length(edges) - 1L
  bin <- cut(v, edges, right = TRUE, labels = FALSE)
  out <- data.frame(lower = edges[-length(edges)], upper = edges[-1L],
                    n_rows = tabulate(bin, n),
                    n_values = tabulate(bin[!duplicated(v)], n))
  missing_ids <- integer()
  for (label in names(keys)) {
    key <- keys[[label]][ok, , drop = FALSE]
    known <- stats::complete.cases(key)
    if (any(!known)) missing_ids[label] <- sum(!known)
    first <- !duplicated(data.frame(bin, key))
    out[[paste0("n_", label)]] <- tabulate(bin[known & first], n)
  }
  structure(out, class = c("ladder_support", "data.frame"), variable = input$label,
            units = units, n_excluded = sum(!ok), missing_ids = missing_ids)
}

print.ladder_support <- function(x, ...) {
  units <- attr(x, "units", exact = TRUE)
  cat("Intervals (lower, upper]", if (!is.null(units)) paste0(" in ", units), "\n", sep = "")
  NextMethod("print")
  excluded <- attr(x, "n_excluded", exact = TRUE)
  if (length(excluded) && excluded > 0)
    cat("Non-finite predictor rows excluded:", excluded, "\n")
  missing <- attr(x, "missing_ids", exact = TRUE)
  if (length(missing))
    cat("Rows omitted from individual ID counts:",
        paste(names(missing), missing, sep = " = ", collapse = ", "), "\n")
  invisible(x)
}

# Draw each scale separately. A shared numeric axis would make a log change
# look negligible beside the same increase measured in dollars.
comparison_plot <- function(x, keys, labels, panels, title, ncol, changes) {
  ncol <- int_option(ncol, "ncol")
  if (!is.character(title) || length(title) != 1L || is.na(title))
    stop("'title' must be a single string.", call. = FALSE)
  if (!nrow(x) || !length(keys) || anyDuplicated(keys) || !all(keys %in% names(x)))
    stop("Select one or more distinct result columns and at least one row.", call. = FALSE)
  d <- data.frame(row = rep(rev(seq_len(nrow(x))), times = length(keys)),
                  panel = factor(rep(panels, each = nrow(x)), levels = panels),
                  value = unlist(lapply(keys, function(k) x[[k]]), use.names = FALSE))
  d$pos <- ifelse(is.na(d$value), 0, d$value)
  d$label <- if (changes) axis_label(d$pos) else count_label(d$pos)
  d$label[is.na(d$value)] <- "NA"
  d$align <- ifelse(d$pos < 0, 1, 0)
  d$label <- ifelse(d$pos < 0, paste0(d$label, "   "), paste0("   ", d$label))
  valid <- d[!is.na(d$value), , drop = FALSE]
  units <- attr(x, "units", exact = TRUE)
  ytitle <- if (changes) "Endpoints" else "Range"
  if (!is.null(units)) ytitle <- paste0(ytitle, " (", units, ")")
  ggplot2::ggplot(d, ggplot2::aes(x = .data$pos, y = .data$row)) +
    ggplot2::geom_vline(xintercept = 0, colour = "#97ABB8", linewidth = .35) +
    ggplot2::geom_segment(data = valid, ggplot2::aes(x = 0, xend = .data$pos,
      yend = .data$row), colour = "#6696AA", linewidth = 1.6) +
    ggplot2::geom_point(data = valid, colour = "#086961", size = 2.6) +
    ggplot2::geom_text(ggplot2::aes(label = .data$label, hjust = .data$align),
                       colour = "#17364B", size = 3.15) +
    ggplot2::facet_wrap("panel", scales = "free_x", ncol = min(length(keys), ncol)) +
    ggplot2::scale_y_continuous(breaks = seq_len(nrow(x)), labels = rev(labels),
                                expand = ggplot2::expansion(add = .65)) +
    ggplot2::scale_x_continuous(breaks = scales::breaks_extended(n = 3),
      labels = axis_label, guide = ggplot2::guide_axis(check.overlap = TRUE),
      expand = ggplot2::expansion(mult = c(if (any(d$pos < 0)) .52 else .06, .52))) +
    ggplot2::labs(title = if (nzchar(title)) title else NULL, y = ytitle,
                  x = if (changes) "Change on each scale" else "Count within each interval") +
    ggplot2::theme_minimal(base_size = 11) +
    ggplot2::theme(panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major.y = ggplot2::element_blank(),
      strip.background = ggplot2::element_rect(fill = "#EDF2F5", colour = NA),
      strip.text = ggplot2::element_text(colour = "#17364B", face = "bold"),
      plot.title.position = "plot",
      plot.title = ggplot2::element_text(face = "bold", colour = "#17364B"),
      panel.spacing = grid::unit(1, "lines"))
}

endpoint_labels <- function(x) {
  labels <- axis_label(x)
  labels[!is.finite(x)] <- as.character(x[!is.finite(x)])
  # Do not let rounding collapse distinct nearby endpoints.
  if (anyDuplicated(labels[!duplicated(x)])) return(as.character(x))
  labels
}

plot.ladder_changes <- function(x, ..., title = "Changes across transformations",
                                ncol = 2L) {
  if (length(list(...))) stop("Use named 'title' or 'ncol' arguments.", call. = FALSE)
  if (!all(c("from", "to") %in% names(x)))
    stop("Keep the 'from' and 'to' columns to plot changes.", call. = FALSE)
  keys <- intersect(names(x), names(rungs))
  panels <- vapply(keys, function(k) rungs[[k]][[1L]], character(1))
  endpoints <- endpoint_labels(c(x$from, x$to))
  i <- seq_len(nrow(x))
  labels <- paste(endpoints[i], "to", endpoints[i + nrow(x)])
  comparison_plot(x, keys, labels, panels, title, ncol, TRUE)
}

plot.ladder_support <- function(x, ..., counts = NULL,
                                title = "Observations and distinct values", ncol = 3L) {
  if (length(list(...))) stop("Use named 'counts', 'title' or 'ncol' arguments.", call. = FALSE)
  if (!all(c("lower", "upper") %in% names(x)))
    stop("Keep the 'lower' and 'upper' columns to plot support.", call. = FALSE)
  available <- grep("^n_", names(x), value = TRUE)
  if (is.null(counts)) counts <- available
  if (!is.character(counts) || !all(counts %in% available))
    stop("Select count columns such as 'n_rows' and 'n_values'.", call. = FALSE)
  panels <- gsub("_", " ", sub("^n_", "", counts))
  panels[counts == "n_values"] <- "distinct values"
  panels <- make.unique(paste0(toupper(substr(panels, 1, 1)), substring(panels, 2)))
  endpoints <- endpoint_labels(c(x$lower, x$upper))
  i <- seq_len(nrow(x))
  lo <- endpoints[i]
  hi <- endpoints[i + nrow(x)]
  labels <- paste0("(", lo, ", ", hi, "]")
  labels[!is.finite(x$lower)] <- paste("Up to", hi[!is.finite(x$lower)])
  labels[!is.finite(x$upper)] <- paste("Over", lo[!is.finite(x$upper)])
  labels[!is.finite(x$lower) & !is.finite(x$upper)] <- "All values"
  comparison_plot(x, counts, labels, panels, title, ncol, FALSE)
}
