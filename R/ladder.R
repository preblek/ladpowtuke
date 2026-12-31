# The reciprocal rungs use ordinary reciprocals, as in the Stata graphical ladder.
# Computing negative powers directly avoids overflow of an intermediate x^k.
rungs <- list(
  cube     = list("Cube", "x^3", function(x) x^3),
  square   = list("Square", "x^2", function(x) x^2),
  identity = list("Identity", "x", identity),
  sqrt     = list("Square root", "sqrt(x)", sqrt),
  log      = list("Natural log", "log(x)", log),
  invsqrt  = list("Inverse square root", "1/sqrt(x)", function(x) 1/sqrt(x)),
  inverse  = list("Inverse", "1/x", function(x) 1/x),
  invsq    = list("Inverse square", "1/x^2", function(x) x^(-2)),
  invcube  = list("Inverse cube", "1/x^3", function(x) x^(-3)),
  asinh    = list("Inverse hyperbolic sine", "asinh(x)", asinh),
  log1p    = list("Log plus one", "log(1+x)", log1p)
)

resolve_input <- function(x, variable, expr, variable_expr) {
  if (is.data.frame(x)) {
    if (is.symbol(variable_expr) && as.character(variable_expr) %in% names(x))
      variable <- as.character(variable_expr)
    if (!is.character(variable) || length(variable) != 1L || is.na(variable) ||
        !nzchar(variable) || sum(names(x) == variable, na.rm = TRUE) != 1L)
      stop("Select one unique numeric column, for example ladder_hist(data, 'gdp').",
           call. = FALSE)
    label <- variable
    x <- x[[variable]]
  } else {
    if (!is.null(variable))
      stop("Use 'variable' only with a data frame.", call. = FALSE)
    label <- if (is.symbol(expr) || is.call(expr) && identical(expr[[1]], as.name("$")))
      deparse1(expr) else "x"
  }
  if (!is.numeric(x) || !is.null(dim(x)) || !length(x) || is.complex(x))
    stop("Supply a nonempty numeric vector.", call. = FALSE)
  list(x = as.numeric(x), label = label)
}

resolve_rungs <- function(transformations) {
  if (is.null(transformations)) transformations <- names(rungs)[1:9]
  if (!is.character(transformations) || !length(transformations) ||
      anyNA(transformations) || anyDuplicated(transformations) ||
      !all(transformations %in% names(rungs)))
    stop("Choose distinct transformations from: ",
         paste(names(rungs), collapse = ", "), ".", call. = FALSE)
  unname(transformations)
}

# Preserve input positions so pairs can be compared without dropping a row.
apply_rung <- function(v, key) {
  domain <- is.finite(v) & switch(key, sqrt = v >= 0, log = , invsqrt = v > 0,
                                 inverse = , invsq = , invcube = v != 0,
                                 log1p = v > -1, TRUE)
  y <- rep(NA_real_, length(v))
  y[domain] <- rungs[[key]][[3L]](v[domain])
  list(key = key, y = y, valid = is.finite(y), outside = sum(!domain))
}

ladder_data <- function(input, transformations, sample) {
  transformations <- resolve_rungs(transformations)
  x <- input$x
  v <- x[is.finite(x)]
  values <- lapply(transformations, function(key) apply_rung(v, key))
  common <- Reduce("&", lapply(values, function(a) a$valid))
  if (sample == "common" && !any(common))
    stop("No observations are valid for every requested transformation.",
         call. = FALSE)
  lapply(values, function(a) {
    keep <- if (sample == "common") common else a$valid
    info <- rungs[[a$key]]
    meta <- data.frame(
      transformation = a$key, formula = info[[2L]], sample = sample,
      n_total = length(x), n_missing = sum(is.na(x)),
      n_infinite = sum(is.infinite(x)), n_zero = sum(v == 0),
      n_negative = sum(v < 0), n_domain = a$outside,
      n_overflow = sum(!a$valid) - a$outside,
      n_available = sum(a$valid), n_common = sum(common),
      n_used = sum(keep), n_lost = length(v) - sum(keep),
      n_excluded = length(x) - sum(keep)
    )
    list(meta = meta, label = info[[1L]], y = a$y[keep])
  })
}

# Scale before centering and taking powers to protect moments on large scales.
describe_values <- function(y) {
  n <- length(y)
  if (!n) return(data.frame(mean = NA_real_, sd = NA_real_, min = NA_real_,
    q1 = NA_real_, median = NA_real_, q3 = NA_real_, max = NA_real_,
    skewness = NA_real_, excess_kurtosis = NA_real_))
  q <- stats::quantile(y, names = FALSE)
  scale <- max(abs(y))
  u <- if (scale > 0) y / scale else y
  s <- stats::sd(u)
  variable <- n > 1L && is.finite(s) && s > 0
  if (variable) z <- (u - mean(u)) / (s * sqrt((n - 1) / n))
  data.frame(mean = mean(y), sd = s * scale, min = q[1], q1 = q[2],
    median = q[3], q3 = q[4], max = q[5],
    skewness = if (variable && n >= 3L) mean(z^3) else NA_real_,
    excess_kurtosis = if (variable && n >= 4L) mean(z^4) - 3 else NA_real_)
}

ladder_summary <- function(x, variable = NULL, transformations = NULL,
                            sample = c("available", "common")) {
  input <- resolve_input(x, variable, substitute(x), substitute(variable))
  panels <- ladder_data(input, transformations, match.arg(sample))
  do.call(rbind, lapply(panels, function(a) cbind(a$meta, describe_values(a$y))))
}
