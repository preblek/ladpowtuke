prediction_theme <- function() {
  ggplot2::theme_minimal(base_size = 11) +
    ggplot2::theme(
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major.x = ggplot2::element_blank(),
      strip.background = ggplot2::element_rect(fill = "#EDF2F5", colour = NA),
      strip.text = ggplot2::element_text(colour = "#17364B", face = "bold"),
      plot.title.position = "plot",
      plot.title = ggplot2::element_text(face = "bold", colour = "#17364B"),
      legend.position = "top", legend.justification = "left",
      panel.spacing = grid::unit(1, "lines"))
}

model_colours <- function(n) {
  if (n > 6L) return(grDevices::hcl.colors(n, "Dark 3"))
  c("#095D8E", "#AC4D1F", "#00775D", "#80458B", "#82640C", "#474D5D")[seq_len(n)]
}

plot.ladder_compare <- function(x, ..., title = "Predictions across specifications",
                                xlab = x$predictor, ylab = NULL, ncol = 3L,
                                points = TRUE) {
  if (length(list(...))) stop("Use named plot arguments.", call. = FALSE)
  if (!is.logical(points) || length(points) != 1L || is.na(points))
    stop("'points' must be TRUE or FALSE.", call. = FALSE)
  d <- as.data.frame(x)
  d$model <- factor(d$model, levels = x$models)
  d$outcome <- factor(d$outcome, levels = x$outcomes)
  n <- length(x$models)
  cols <- model_colours(n)
  p <- ggplot2::ggplot(d, ggplot2::aes(x = .data$x, y = .data$estimate,
                                       group = .data$model))
  if (!all(is.na(d$lower))) {
    p <- p + ggplot2::geom_ribbon(ggplot2::aes(ymin = .data$lower,
      ymax = .data$upper, fill = .data$model), alpha = .13, colour = NA,
      show.legend = FALSE) + ggplot2::scale_fill_manual(values = cols)
  }
  if (!is.null(x$observed)) {
    p <- p + ggplot2::geom_rug(data = data.frame(value = x$observed),
      ggplot2::aes(x = .data$value), inherit.aes = FALSE, sides = "b",
      colour = "#16384F", alpha = .24, linewidth = .3)
  }
  sizes <- vapply(x$curves, function(z) nrow(z$data), integer(1))
  multi <- rep(sizes > 1L, sizes)
  if (any(multi)) {
    p <- p + ggplot2::geom_line(data = d[multi, , drop = FALSE],
      ggplot2::aes(colour = .data$model, linetype = .data$model), linewidth = 1) +
      ggplot2::scale_linetype_manual(values = rep_len(c(1,2,3,4,5,6), n))
  }
  if (points || any(!multi)) {
    p <- p + ggplot2::geom_point(data = d[points | !multi, , drop = FALSE],
      ggplot2::aes(colour = .data$model, shape = .data$model), size = 1.9) +
      ggplot2::scale_shape_manual(values = rep_len(c(16,17,15,18,3,8), n))
  }
  if (x$scale != "response") {
    p <- p + ggplot2::scale_y_continuous(
      labels = scales::label_percent(scale = if (x$scale == "percent") 1 else 100),
      limits = function(lim) range(0, lim))
  }
  if (is.null(ylab)) ylab <- if (x$scale == "response") "Prediction" else "Predicted probability"
  p + ggplot2::scale_colour_manual(values = cols) +
    ggplot2::facet_wrap("outcome", ncol = min(int_option(ncol, "ncol"), length(x$outcomes))) +
    ggplot2::labs(title = title, x = xlab, y = ylab, colour = NULL, shape = NULL,
                  linetype = NULL) + prediction_theme()
}

plot.ladder_contrasts <- function(x, ..., title = NULL, ncol = 3L) {
  if (length(list(...))) stop("Use named plot arguments.", call. = FALSE)
  needed <- c("model","outcome","from","to","lower","upper","change","units")
  if (!all(needed %in% names(x)) || !nrow(x))
    stop("Keep the contrast columns and at least one row.", call. = FALSE)
  d <- as.data.frame(x)
  d$model <- factor(d$model, levels = rev(unique(d$model)))
  d$outcome <- factor(d$outcome, levels = unique(d$outcome))
  if (is.null(title))
    title <- paste("Change from", d$from[1L], "to", d$to[1L])
  p <- ggplot2::ggplot(d, ggplot2::aes(x = .data$change, y = .data$model,
                                       colour = .data$model)) +
    ggplot2::geom_vline(xintercept = 0, linetype = 2, colour = "#526879")
  if (any(!is.na(d$lower))) {
    p <- p + ggplot2::geom_segment(ggplot2::aes(x = .data$lower, xend = .data$upper,
                                                yend = .data$model), linewidth = .95)
  }
  p + ggplot2::geom_point(size = 3) +
    ggplot2::scale_colour_manual(values = rev(model_colours(nlevels(d$model)))) +
    ggplot2::facet_wrap("outcome", ncol = min(int_option(ncol,"ncol"), nlevels(d$outcome))) +
    ggplot2::labs(title = title, x = if (d$units[1] == "response") "Change" else
      "Change in predicted probability (percentage points)", y = NULL) +
    prediction_theme() + ggplot2::theme(legend.position = "none")
}
