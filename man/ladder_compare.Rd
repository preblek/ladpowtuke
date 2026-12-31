\name{ladder_compare}
\alias{ladder_compare}
\alias{plot.ladder_compare}
\alias{print.ladder_compare}
\alias{as.data.frame.ladder_compare}
\title{Compare saved predictions across specifications}
\description{
Compare predictions on a common predictor scale. Supply a table of point
estimates or individual posterior draws. No model fitting is required.
}
\usage{
ladder_compare(predictions, x, outcome = NULL, estimate = "estimate",
  lower = NULL, upper = NULL, draw = NULL,
  scale = c("response", "probability", "percent"),
  level = 0.95, observed = NULL, sample_ids = NULL)

\method{plot}{ladder_compare}(x, ..., title = "Predictions across specifications",
  xlab = x$predictor, ylab = NULL, ncol = 3L, points = TRUE)

\method{print}{ladder_compare}(x, ...)

\method{as.data.frame}{ladder_compare}(x, row.names = NULL, optional = FALSE, ...)
}
\arguments{
\item{predictions}{A data frame or a named list of data frames, one per
specification. Supply the same column names and outcome labels throughout.}
\item{x}{Name of the numeric predictor column as a string. For methods,
the object returned by \code{ladder_compare()}.}
\item{outcome}{Optional name of the outcome column as a string.}
\item{estimate}{Name of the numeric prediction column as a string.}
\item{lower, upper}{Optional column names for the lower and upper bounds
of pointwise intervals. Omit both when supplying draws.}
\item{draw}{Optional name of the column identifying each posterior draw.
Each ID must occur once at each predictor value for each outcome within
a specification. Supply at least two draws.}
\item{scale}{Use \code{"response"} for native units, \code{"probability"}
for values from 0 to 1 or \code{"percent"} for values from 0 to 100.}
\item{level}{Central interval probability for posterior draws. Supplied
pointwise bounds are displayed as given.}
\item{observed}{Optional numeric vector of observed predictor values
for rug marks and counts in \code{ladder_contrasts()}.}
\item{sample_ids}{Optional list named like the specifications, containing
one unique identifier per estimation row. A single unnamed data frame
is assigned the label \code{"Model"}.}
\item{...}{Extra arguments to print the table. Unused by the other methods.}
\item{title, xlab, ylab}{Plot title and axis labels.}
\item{ncol}{Maximum number of panels per row.}
\item{points}{Show the supplied grid points along each curve. A single
prediction always appears as a point.}
\item{row.names}{Optional row names for the returned table.}
\item{optional}{Accepted for compatibility with \code{as.data.frame()}.}
}
\details{
For each specification, use one row per predictor value and outcome,
or one row per draw at each combination. Draw IDs must identify the
same posterior draw across all outcomes and predictor values in that
specification. Different specifications can have different draw counts.

Use predictor values in the same original units, even when the fitted
models used different transformations. Check that the other predictors,
weights and prediction settings are comparable. The function warns
about unequal grids and differences in supplied estimation IDs. It
cannot check differences in prediction settings from the estimates alone.
}
\value{
A \code{ladder_compare} list containing \code{curves}, \code{models},
\code{outcomes}, \code{predictor}, \code{scale}, \code{observed},
\code{same_grid}, \code{same_sample} (\code{NA} when unchecked) and
\code{level} (\code{NULL} for summaries). The curves retain paired draws
when supplied. \code{as.data.frame()} returns estimates and pointwise
bounds by model, outcome and predictor value. For draws these are means
and central quantile intervals. \code{plot()} returns an editable ggplot
and \code{print()} returns the input invisibly.
}
\examples{
# Hypothetical predictions at the same three GDP values in billions.
a <- data.frame(gdp = c(100, 500, 1500), p = c(.30, .40, .34))
b <- data.frame(gdp = a$gdp, p = c(.30, .36, .44))
comp <- ladder_compare(list(Levels = a, Logged = b), "gdp",
                       estimate = "p", scale = "probability")
as.data.frame(comp)
plot(comp, xlab = "GDP (billions)")
ladder_contrasts(comp, 500, 1500)
}
\seealso{\code{\link{ladder_contrasts}}, \code{\link{ladder_save}}}
