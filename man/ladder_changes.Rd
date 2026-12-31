\name{ladder_changes}
\alias{ladder_changes}
\alias{plot.ladder_changes}
\alias{print.ladder_changes}
\title{Compare the same change on several scales}
\description{
Compute the signed difference between transformed endpoints for each
pair of values. The output describes a predictor, without fitting a model.
}
\usage{
ladder_changes(from, to,
               transformations = c("identity", "sqrt", "log", "asinh"),
               units = NULL)

\method{plot}{ladder_changes}(x, ..., title = "Changes across transformations",
                         ncol = 2L)

\method{print}{ladder_changes}(x, ...)
}
\arguments{
\item{from, to}{Numeric starting and ending values in the original units.
Supply vectors of equal length or a single endpoint to reuse in every pair.}
\item{transformations}{Distinct transformation names. See
\code{\link{ladder_hist}} for the full set. Explicit \code{NULL}
requests the nine standard ladder transformations.}
\item{units}{Optional label for the original scale. This does not rescale values.}
\item{x}{A result from \code{ladder_changes()}.}
\item{...}{Arguments passed to the data frame print method. No additional
arguments are accepted by the plot method.}
\item{title}{Plot title. Use an empty string to omit it.}
\item{ncol}{Maximum number of plot columns.}
}
\details{
For each transformation \eqn{f}, the calculation is
\eqn{f(\mathrm{to})-f(\mathrm{from})}. For example, doubling two
positive starting values gives the same log difference. The difference
on the original scale depends on the starting value. A decreasing
transformation such as the reciprocal can reverse the sign of a change.

If either endpoint is missing, non-finite or outside the domain, or if
the result overflows, the affected change is \code{NA}. Other changes
remain available. The plot uses separate axes. Compare the lengths of
the changes within each panel. A change on a predictor scale is not
a change in predicted probability.
}
\value{
A data frame of class \code{ladder_changes}, with \code{from}, \code{to}
and one column per transformation, in request order. The optional
\code{units} label is an attribute. The plot method returns a ggplot
and the print method returns the input invisibly.
}
\examples{
start <- c(10, 100, 1000)
z <- ladder_changes(start, start + 10, units = "USD billions")
z
plot(z)
ladder_changes(0, c(0.5, 1, 10), c("identity", "log", "asinh"))
}
\seealso{\code{\link{ladder_support}}, \code{\link{ladder_save}}}
