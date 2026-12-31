# Each input describes one specification. Draw identifiers are local to it.
prediction_numeric <- function(x, name) {
  if (!is.numeric(x) || is.complex(x) || !is.null(dim(x)) ||
      !length(x) || any(!is.finite(x)))
    stop("'", name, "' must contain finite numeric values.", call. = FALSE)
  as.numeric(x)
}

prediction_id <- function(x, name) {
  if (!(is.numeric(x) || is.character(x) || is.factor(x)) ||
      !is.null(dim(x)) || !length(x) || anyNA(x) ||
      (is.numeric(x) && any(!is.finite(x))) ||
      (!is.numeric(x) && any(!nzchar(trimws(as.character(x))))))
    stop("Supply complete, nonempty identifiers for '", name, "'.", call. = FALSE)
  if (is.factor(x)) as.character(x) else x
}

interval_probs <- function(level) c((1 - level)/2, (1 + level)/2)

# One column per predictor value and one row per posterior draw. A single
# ID index across a specification also permits paired outcome differences.
prediction_curve <- function(model, outcome, x, value, lower, upper, id, nd, level) {
  grid <- sort(unique(x))
  draws <- NULL
  if (is.null(id)) {
    if (length(grid) != length(x))
      stop("Duplicate predictor value in ", model, " / ", outcome,
           ". Use 'draw' for repeated posterior draws.", call. = FALSE)
    i <- order(x)
    avg <- value[i]
    lo <- lower[i]
    hi <- upper[i]
  } else {
    # Index numeric predictor values directly. String conversion can merge
    # adjacent floating-point values on prediction grids.
    pos <- (match(x, grid) - 1) * nd + id
    if (length(pos) != nd * length(grid) || anyDuplicated(pos))
      stop("Each predictor value must contain the same draw IDs exactly once in ",
           model, " / ", outcome, ".", call. = FALSE)
    draws <- matrix(NA_real_, nrow = nd, ncol = length(grid))
    draws[pos] <- value
    avg <- colMeans(draws)
    bounds <- apply(draws, 2L, stats::quantile, probs = interval_probs(level),
                    names = FALSE)
    lo <- bounds[1, ]
    hi <- bounds[2, ]
  }
  list(data = data.frame(model = model, outcome = outcome, x = grid,
                         estimate = avg, lower = lo, upper = hi, n_draws = nd),
       draws = draws)
}

ladder_compare <- function(predictions, x, outcome = NULL, estimate = "estimate",
                           lower = NULL, upper = NULL, draw = NULL,
                           scale = c("response", "probability", "percent"),
                           level = 0.95, observed = NULL, sample_ids = NULL) {
  scale <- match.arg(scale)
  if (is.data.frame(predictions)) predictions <- list(Model = predictions)
  models <- names(predictions)
  if (!is.list(predictions) || !length(predictions) || is.null(models) ||
      anyNA(models) || any(!nzchar(trimws(models))) || anyDuplicated(models) ||
      !all(vapply(predictions, is.data.frame, logical(1))))
    stop("Use one data frame or a uniquely named list of data frames.", call. = FALSE)
  if (is.null(lower) != is.null(upper) || (!is.null(draw) && !is.null(lower)))
    stop("Supply both interval bounds or neither. Omit both when using draws.", call. = FALSE)
  fields <- Filter(Negate(is.null), list(x, outcome, estimate, lower, upper, draw))
  if (is.null(x) || is.null(estimate) ||
      !all(vapply(fields, function(z) is.character(z) && length(z)==1L &&
                  !is.na(z) && nzchar(z), logical(1))) || anyDuplicated(unlist(fields)))
    stop("Use distinct, single column names for prediction fields.", call. = FALSE)
  if (!is.numeric(level) || length(level) != 1L || !is.finite(level) ||
      level <= 0 || level >= 1)
    stop("'level' must be strictly between zero and one.", call. = FALSE)
  if (!is.null(observed)) observed <- prediction_numeric(observed, "observed")
  same_sample <- NA
  if (!is.null(sample_ids)) {
    if (!is.list(sample_ids) || anyDuplicated(names(sample_ids)) ||
        !setequal(names(sample_ids), models))
      stop("Name 'sample_ids' to match the prediction list.", call. = FALSE)
    ids <- lapply(sample_ids, prediction_id, name = "sample_ids")
    if (any(vapply(ids, anyDuplicated, integer(1)) != 0L))
      stop("Use one unique ID per estimation row in each model.", call. = FALSE)
    same_sample <- all(vapply(ids, setequal, logical(1), ids[[1L]]))
    if (!same_sample)
      warning("Estimation samples differ. Changes may reflect sample composition.",
              call. = FALSE)
  }

  curves <- list()
  outcomes <- NULL
  for (m in models) {
    d <- predictions[[m]]
    required <- unlist(fields)
    if (!nrow(d) || !all(required %in% names(d)) ||
        any(required %in% names(d)[duplicated(names(d))]))
      stop("Check for empty data or missing or duplicated columns in ", m, ".", call. = FALSE)
    v <- prediction_numeric(d[[x]], x)
    y <- prediction_numeric(d[[estimate]], estimate)
    if (scale != "response" && (min(y) < 0 || max(y) > if (scale == "percent") 100 else 1))
      stop("Predictions outside the specified ", scale, " scale in ", m, ".", call. = FALSE)
    lo <- hi <- rep(NA_real_, length(v))
    if (!is.null(lower)) {
      lo <- prediction_numeric(d[[lower]], lower)
      hi <- prediction_numeric(d[[upper]], upper)
      if (any(lo > hi)) stop("Lower bounds exceed upper bounds in ", m, ".", call. = FALSE)
    }
    group <- if (is.null(outcome)) rep("Prediction", length(v)) else
      as.character(prediction_id(d[[outcome]], outcome))
    if (is.null(outcomes)) outcomes <- unique(group)
    if (!setequal(outcomes, group))
      stop("All models must have the same outcome labels.", call. = FALSE)
    id <- NULL
    nd <- 0L
    if (!is.null(draw)) {
      id <- prediction_id(d[[draw]], draw)
      ids <- unique(id)
      nd <- length(ids)
      if (nd < 2L) stop("Supply at least two distinct draw IDs per model.", call. = FALSE)
      id <- match(id, ids)
    }
    for (g in outcomes) {
      i <- which(group == g)
      curves[[length(curves)+1L]] <- prediction_curve(
        m, g, v[i], y[i], lo[i], hi[i], id[i], nd, level)
    }
  }
  same_grid <- all(vapply(curves, function(z)
    identical(z$data$x, curves[[1L]]$data$x), logical(1)))
  if (!same_grid)
    warning("Prediction grids differ. Contrasts require both endpoints on every curve.",
            call. = FALSE)
  structure(list(curves = curves, models = models, outcomes = outcomes,
                 predictor = x, scale = scale, observed = observed,
                 same_grid = same_grid, same_sample = same_sample,
                 level = if (!is.null(draw)) level else NULL),
            class = "ladder_compare")
}

as.data.frame.ladder_compare <- function(x, row.names = NULL, optional = FALSE, ...) {
  tab <- do.call(rbind, lapply(x$curves, function(z) z$data))
  rownames(tab) <- row.names
  tab
}

print.ladder_compare <- function(x, ...) {
  cat("Predictor:", x$predictor, "  Scale:", x$scale, "\n")
  cat("Common grid:", x$same_grid, "  Same estimation rows:",
      if (is.na(x$same_sample)) "unchecked" else x$same_sample, "\n")
  if (is.null(x$level)) cat("Point estimates only for changes. No paired draws supplied.\n")
  else cat("Paired draws within each model.", paste0(100*x$level, "% central intervals.\n"))
  tab <- as.data.frame(x)
  print(utils::head(tab, 12L), row.names = FALSE, ...)
  if (nrow(tab) > 12L) cat("Showing 12 of", nrow(tab), "rows. Use as.data.frame() for all rows.\n")
  invisible(x)
}

# Tolerate only rounding noise, e.g. a quantile read back from a CSV.
endpoint_index <- function(grid, value, model, outcome) {
  i <- match(value, grid)
  if (!is.na(i)) return(i)
  close <- which(abs(grid - value) <= 1e-12 * abs(value))
  if (length(close) != 1L)
    stop("Endpoint ", value, " is missing or ambiguous in ", model, " / ", outcome,
         ". Supply an existing grid value. No interpolation is performed.", call. = FALSE)
  close
}

ladder_contrasts <- function(comparison, from, to, outcome_pair = NULL) {
  if (!inherits(comparison, "ladder_compare"))
    stop("Supply a ladder_compare result.", call. = FALSE)
  from <- prediction_numeric(from, "from")
  to <- prediction_numeric(to, "to")
  if (length(from) != 1L || length(to) != 1L)
    stop("Provide one 'from' and one 'to' value.", call. = FALSE)
  if (!is.null(outcome_pair) &&
      (!is.character(outcome_pair) || length(outcome_pair) != 2L ||
       anyDuplicated(outcome_pair) || !all(outcome_pair %in% comparison$outcomes)))
    stop("Choose two distinct outcome names for 'outcome_pair'.", call. = FALSE)
  mult <- if (comparison$scale == "probability") 100 else 1
  endpoints <- function(z) {
    d <- z$data
    i <- vapply(c(from, to), function(v)
      endpoint_index(d$x, v, d$model[1], d$outcome[1]), integer(1))
    if (from != to && i[1] == i[2])
      stop("The endpoints resolve to a single grid value.", call. = FALSE)
    list(avg = d$estimate[i], draws = z$draws[, i, drop = FALSE])
  }
  results <- list()
  for (m in comparison$models) {
    curves <- Filter(function(z) z$data$model[1L] == m, comparison$curves)
    names(curves) <- comparison$outcomes
    if (is.null(outcome_pair)) {
      values <- lapply(curves, endpoints)
    } else {
      a <- endpoints(curves[[outcome_pair[1]]])
      b <- endpoints(curves[[outcome_pair[2]]])
      values <- list(list(avg = a$avg - b$avg,
                          draws = if (!is.null(a$draws)) a$draws - b$draws))
      names(values) <- paste(outcome_pair, collapse = " minus ")
    }
    for (g in names(values)) {
      v <- values[[g]]
      change <- mult * diff(v$avg)
      bounds <- rep(NA_real_, 2L)
      positive <- NA_real_
      nd <- 0L
      if (!is.null(v$draws)) {
        delta <- mult * (v$draws[,2] - v$draws[,1])
        change <- mean(delta)
        bounds <- stats::quantile(delta, interval_probs(comparison$level), names = FALSE)
        positive <- mean(delta > 0)
        nd <- length(delta)
      }
      if (!all(is.finite(c(v$avg, change))))
        stop("Non-finite contrast. Rescale the supplied values.", call. = FALSE)
      results[[length(results)+1L]] <- data.frame(
        model = m, outcome = g, from = from, to = to,
        from_estimate = v$avg[1], to_estimate = v$avg[2],
        change = change, lower = bounds[1], upper = bounds[2],
        prob_positive = positive, n_draws = nd)
    }
  }
  out <- do.call(rbind, results)
  out$direction <- sign(out$change)
  out$direction_changed <- if (length(comparison$models) == 1L) NA else
    as.logical(stats::ave(out$direction, out$outcome,
                          FUN = function(v) any(v < 0) && any(v > 0)))
  out$direction <- c("decrease","unchanged","increase")[out$direction + 2L]
  out$units <- if (comparison$scale == "response") "response" else "percentage points"
  observed <- comparison$observed
  if (!is.null(observed)) {
    out$n_observed <- sum(observed >= min(from, to) & observed <= max(from, to))
    out$outside_range <- min(from, to) < min(observed) || max(from, to) > max(observed)
  }
  structure(out, class = c("ladder_contrasts","data.frame"),
            predictor = comparison$predictor, level = comparison$level,
            same_sample = comparison$same_sample)
}
