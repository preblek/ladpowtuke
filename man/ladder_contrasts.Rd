\name{ladder_contrasts}
\alias{ladder_contrasts}
\alias{plot.ladder_contrasts}
\title{Measure changes between two saved predictions}
\description{
Calculate the change in an outcome or in the gap between two outcomes.
With posterior draws, the function computes the change within each draw
before summarizing the distribution.
}
\usage{
ladder_contrasts(comparison, from, to, outcome_pair = NULL)

\method{plot}{ladder_contrasts}(x, ..., title = NULL, ncol = 3L)
}
\arguments{
\item{comparison}{An object returned by \code{\link{ladder_compare}}.}
\item{from, to}{Single numeric predictor values present on every relevant
curve. The function subtracts the prediction at \code{from} from the
prediction at \code{to}. It does not interpolate.}
\item{outcome_pair}{Optional character vector of two distinct outcome
names. Subtract the second outcome from the first at each endpoint,
then compute the change in this gap.}
\item{x}{An object returned by \code{ladder_contrasts()}.}
\item{...}{Unused.}
\item{title}{Optional plot title.}
\item{ncol}{Maximum number of panels per row.}
}
\details{
When draws are available, the function pairs them by ID within each
specification. It never pairs draws across models. Two pointwise
intervals alone do not describe uncertainty in a change. With only
summary inputs, the bounds and probability of a positive change are
missing. The plot then displays point estimates alone.
}
\value{
A \code{ladder_contrasts} data frame with a row per model and outcome
or requested gap. \code{from_estimate} and \code{to_estimate} retain
the input scale. \code{change}, \code{lower} and \code{upper} use
percentage points for probabilities and percentages, or the original
response units otherwise. With draws, these are the mean and central
interval of the paired changes at the level set in \code{ladder_compare()}.
\code{prob_positive} is the fraction of strictly positive changes and
\code{n_draws} counts draws.

\code{direction} describes the sign of the change.
\code{direction_changed} flags outcomes with both positive and negative
point estimates of change across specifications. It is \code{NA} for
one specification. With observed values, \code{n_observed} counts
observations between the endpoints inclusive and \code{outside_range}
flags endpoints beyond the observed range. The plot method returns a ggplot.
}
\examples{
d <- expand.grid(id = 1:3, x = c(1, 2))
d$p <- c(.20, .30, .40, .25, .45, .50)
draws <- rbind(transform(d, outcome = "A"),
               transform(d, outcome = "B", p = 1 - p))
comp <- ladder_compare(draws, "x", "outcome", "p",
                       draw = "id", scale = "probability")
changes <- ladder_contrasts(comp, 1, 2)
plot(changes)
ladder_contrasts(comp, 1, 2, outcome_pair = c("A", "B"))
}
\seealso{\code{\link{ladder_compare}}, \code{\link{ladder_support}}}
