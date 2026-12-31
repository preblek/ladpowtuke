int_option <- function(x, name, minimum = 1L, maximum = 10000L) {
  if (!is.numeric(x) || length(x) != 1L || !is.finite(x) || x < minimum ||
      x > maximum || x != floor(x))
    stop("'", name, "' must be a whole number from ", minimum, " to ", maximum,
         ".", call. = FALSE)
  as.integer(x)
}

count_label <- function(x) format(x, big.mark = ",", trim = TRUE, scientific = FALSE)

axis_label <- function(x) {
  vapply(x, function(a) {
    if (!is.finite(a)) return("")
    format(signif(a, 4), trim = TRUE, scientific = abs(a) >= 1e5 ||
             (a != 0 && abs(a) < 0.001), big.mark = ",")
  }, character(1), USE.NAMES = FALSE)
}

hist_panel <- function(y, bins, normal) {
  # Bin on a scaled copy, retaining the original transformed units on the axis.
  scale <- max(abs(y))
  if (scale == 0) scale <- 1
  u <- y / scale
  limits <- range(u)
  if (limits[1] == limits[2]) {
    mid <- limits[1]
    return(list(points = data.frame(left = mid * scale - 0.04 * scale,
                                     right = mid * scale + 0.04 * scale, value = 1)))
  }
  edges <- seq(limits[1], limits[2], length.out = bins + 1L)
  if (anyDuplicated(edges * scale))
    stop("Bins are narrower than numeric precision. Reduce 'bins' or rescale x.",
         call. = FALSE)
  idx <- findInterval(u, edges, rightmost.closed = TRUE, all.inside = TRUE)
  pts <- data.frame(left = edges[-length(edges)] * scale, right = edges[-1L] * scale,
                    value = tabulate(idx, nbins = bins) / length(y))
  ref <- NULL
  if (normal) {
    centers <- seq(limits[1], limits[2], length.out = 501L)
    half <- diff(limits) / (2 * bins)
    mu <- mean(u)
    sigma <- stats::sd(u)
    # Probability in a moving bin of the same width as a histogram bar.
    ref <- data.frame(x = centers * scale,
      value = stats::pnorm(centers + half, mu, sigma) -
              stats::pnorm(centers - half, mu, sigma))
  }
  list(points = pts, line = ref)
}

qq_panel <- function(y, max_points) {
  n <- length(y)
  y <- sort(y)
  z <- stats::qnorm(stats::ppoints(n))
  idx <- seq_len(n)
  if (n > max_points) {
    # Space ranks more closely in the tails, always retaining both endpoints.
    idx <- unique(1L + round((n - 1) * (1 - cos(seq(0, pi, length.out = max_points))) / 2))
  }
  ref <- NULL
  if (n > 1L && y[1] < y[n]) {
    q <- stats::quantile(y, c(.25, .75), names = FALSE)
    slope <- diff(q) / diff(stats::qnorm(c(.25, .75)))
    ends <- range(z)
    ref <- data.frame(x = ends, value = mean(q) + ends * slope)
  }
  list(points = data.frame(x = z[idx], value = y[idx]), line = ref)
}

ladder_plot <- function(input, panels, type, ncol, title, separate, ...) {
  ncol <- min(int_option(ncol, "ncol"), length(panels))
  if (!is.logical(separate) || length(separate) != 1L || is.na(separate))
    stop("'separate' must be TRUE or FALSE.", call. = FALSE)
  # Split only after ladder_data has applied any common-sample restriction.
  if (separate) {
    names(panels) <- vapply(panels, function(a) a$meta$transformation, character(1))
    return(lapply(panels, function(a)
      ladder_plot(input, list(a), type, 1L, title, FALSE, ...)))
  }
  hist <- type == "hist"
  if (is.null(title))
    title <- paste(if (hist) "Transformations of" else "Normal Q-Q plots for", input$label)
  if (!is.character(title) || length(title) != 1L || is.na(title))
    stop("'title' must be a single string.", call. = FALSE)
  labels <- vapply(panels, function(a) {
    m <- a$meta
    paste0(a$label, "\n", count_label(m$n_used), " used   /   ",
           count_label(m$n_excluded), " excluded")
  }, character(1))
  parts <- lapply(panels, function(a) {
    if (!length(a$y)) return(list(empty = data.frame(x = 0, value = 0)))
    if (hist) hist_panel(a$y, ...) else qq_panel(a$y, ...)
  })
  combine <- function(field) {
    do.call(rbind, lapply(seq_along(parts), function(i) {
      rows <- parts[[i]][[field]]
      if (!is.null(rows)) {
        rows$panel <- factor(labels[i], levels = labels)
        rows
      }
    }))
  }
  pts <- combine("points")
  line <- combine("line")
  empty <- combine("empty")
  p <- ggplot2::ggplot()
  if (!is.null(pts)) {
    if (hist) {
      p <- p + ggplot2::geom_rect(data = pts, ggplot2::aes(
        xmin = .data$left, xmax = .data$right, ymin = 0, ymax = .data$value),
        fill = "#357399", colour = "white", linewidth = .13)
    } else {
      p <- p + ggplot2::geom_point(data = pts, ggplot2::aes(x = .data$x, y = .data$value),
                                   colour = "#215F85", size = .85, alpha = .62)
    }
  }
  if (!is.null(line)) {
    p <- p + ggplot2::geom_line(data = line, ggplot2::aes(x = .data$x, y = .data$value),
                                colour = "#B64220", linewidth = .78, linetype = if (hist) 1 else 2)
  }
  if (!is.null(empty)) {
    p <- p + ggplot2::geom_text(data = empty, ggplot2::aes(x = .data$x, y = .data$value),
                                 label = "No valid values", colour = "#5C6875", size = 3.5)
  }
  if (hist) {
    p <- p + ggplot2::scale_y_continuous(labels = function(x) paste0(signif(100*x, 3), "%"),
      breaks = scales::breaks_extended(n = 4), expand = ggplot2::expansion(mult = c(0, .06)))
  } else {
    p <- p + ggplot2::scale_y_continuous(labels = axis_label, breaks = scales::breaks_extended(n = 4))
  }
  p + ggplot2::facet_wrap("panel", ncol = ncol,
                          scales = if (hist) "free" else "free_y", drop = FALSE) +
    ggplot2::scale_x_continuous(labels = axis_label, breaks = scales::breaks_extended(n = 4),
                                guide = ggplot2::guide_axis(check.overlap = TRUE)) +
    ggplot2::labs(title = if (nzchar(title)) title else NULL,
      x = if (hist) "Transformed value" else "Theoretical normal quantile",
      y = if (hist) "Share of observations per bin" else "Observed quantile") +
    ggplot2::theme_minimal(base_size = 11) +
    ggplot2::theme(
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major.x = ggplot2::element_blank(),
      panel.grid.major.y = ggplot2::element_line(colour = "#DFE6EA", linewidth = .35),
      panel.spacing = grid::unit(1.1, "lines"),
      strip.background = ggplot2::element_rect(fill = "#EDF2F5", colour = NA),
      strip.text = ggplot2::element_text(colour = "#17364B", face = "bold", size = 10,
                                         margin = ggplot2::margin(5, 2, 5, 2)),
      axis.text = ggplot2::element_text(colour = "#354F61", size = 9),
      plot.title.position = "plot",
      plot.title = ggplot2::element_text(face = "bold", colour = "#17364B",
                                         size = 15, margin = ggplot2::margin(b = 10)),
      plot.margin = ggplot2::margin(12, 16, 10, 12))
}

ladder_hist <- function(x, variable = NULL, transformations = NULL,
                    sample = c("available", "common"), bins = 30L,
                    normal = TRUE, ncol = 3L, title = NULL, separate = FALSE) {
  input <- resolve_input(x, variable, substitute(x), substitute(variable))
  panels <- ladder_data(input, transformations, match.arg(sample))
  bins <- int_option(bins, "bins", minimum = 2L)
  if (!is.logical(normal) || length(normal) != 1L || is.na(normal))
    stop("'normal' must be TRUE or FALSE.", call. = FALSE)
  ladder_plot(input, panels, "hist", ncol, title, separate, bins = bins, normal = normal)
}

ladder_qq <- function(x, variable = NULL, transformations = NULL,
                    sample = c("available", "common"), ncol = 3L,
                    title = NULL, max_points = 1500L, separate = FALSE) {
  input <- resolve_input(x, variable, substitute(x), substitute(variable))
  panels <- ladder_data(input, transformations, match.arg(sample))
  if (!identical(max_points, Inf))
    max_points <- int_option(max_points, "max_points", 2L, .Machine$integer.max)
  ladder_plot(input, panels, "qq", ncol, title, separate, max_points = max_points)
}
