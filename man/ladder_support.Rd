\name{ladder_support}
\alias{ladder_support}
\alias{plot.ladder_support}
\alias{print.ladder_support}
\title{Count observations and distinct units within intervals}
\description{
Count rows, unique predictor values and distinct identifiers in each
range of a predictor. Repeated measurements can make a large sample
represent only a few distinct units.
}
\usage{
ladder_support(x, variable = NULL, breaks = NULL, ids = NULL,
               units = NULL)

\method{plot}{ladder_support}(x, ..., counts = NULL,
                         title = "Observations and distinct values", ncol = 3L)

\method{print}{ladder_support}(x, ...)
}
\arguments{
\item{x}{A numeric vector or data frame with at least one finite predictor
value. For plot and print methods, a \code{ladder_support} result.}
\item{variable}{One bare or quoted numeric column name for data frame input.}
\item{breaks}{Strictly increasing cut points on the original scale.
The outer intervals always extend to negative and positive infinity.
Use a single number to split at one threshold. By default the internal
cut points are the 25th, 50th and 75th percentiles of finite rows.
Tied cut points and default cut points at the maximum are removed.}
\item{ids}{Optional character vector naming columns to count separately,
or a named list of column names. Use multiple columns in one list element
to count combinations such as countries and years. Labels must be unique.
The names \code{rows} and \code{values} are reserved.}
\item{units}{Optional label for the input units, with no conversion.}
\item{...}{Arguments passed to the data frame print method. No additional
arguments are accepted by the plot method.}
\item{counts}{Names of count columns to plot, in order. Default is all.}
\item{title}{Plot title. Use an empty string to omit it.}
\item{ncol}{Maximum number of plot columns.}
}
\details{
Each interval excludes its lower bound and includes its upper bound.
For example, \code{breaks = 830} compares values at or below 830
with values strictly above 830. Empty intervals have counts of zero.
Non-finite predictor values are excluded. An incomplete identifier
is skipped only for its own count. Other identifiers and row counts
are unaffected.

A unit contributes at most once to each interval but can appear in
multiple intervals. Adding the counts across intervals can overstate
the number of units. Default percentiles weight each observation equally.
Counts describe coverage and do not measure statistical independence.
}
\value{
A data frame of class \code{ladder_support} with columns \code{lower},
\code{upper}, \code{n_rows}, \code{n_values} and an \code{n_} column per
requested ID. The \code{n_excluded} attribute counts non-finite input
rows. \code{missing_ids} gives incomplete row counts by affected identifier
among retained rows. The plot method returns a ggplot with separate
count axes. The print method returns the input invisibly.
}
\examples{
ladder_support(c(0, 0, 1, 3, NA), breaks = c(0, 1, 2))
data(trade_example)
s <- ladder_support(trade_example, target_gdp_billions,
                    breaks = c(100, 500, 830),
                    ids = list(targets = "target",
                               target_periods = c("target", "period")),
                    units = "USD billions")
s
plot(s, counts = c("n_rows", "n_target_periods", "n_targets"))
}
\seealso{\code{\link{ladder_changes}}, \code{\link{ladder_summary}}}
