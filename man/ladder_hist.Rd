\name{ladder_hist}
\alias{ladder_hist}
\alias{ladder_qq}
\alias{ladder_summary}
\title{Compare distributions across transformations}
\description{
Compare histograms, normal Q-Q plots, or a table of descriptive statistics
for the same variable. Each panel reports sample retention. Neither a model
nor a normality test is fitted.
}
\usage{
ladder_hist(x, variable = NULL, transformations = NULL,
        sample = c("available", "common"), bins = 30L,
        normal = TRUE, ncol = 3L, title = NULL, separate = FALSE)

ladder_qq(x, variable = NULL, transformations = NULL,
        sample = c("available", "common"), ncol = 3L,
        title = NULL, max_points = 1500L, separate = FALSE)

ladder_summary(x, variable = NULL, transformations = NULL,
                sample = c("available", "common"))
}
\arguments{
  \item{x}{A nonempty numeric vector or data frame. Units matter for
  \code{asinh} and \code{log1p}. Convert units before calling the function.}
  \item{variable}{One bare or quoted column name when \code{x} is a data
  frame. A matching column takes precedence over an object in the environment.
  For programming, use \code{ladder_hist(data[[name]])}.}
  \item{transformations}{Distinct names in the desired order. The default
  \code{NULL} uses the nine rungs below. Use a character vector to select a
  subset or include either extension.}
  \item{sample}{With \code{"available"}, use all finite results per panel.
  With \code{"common"}, use only rows with finite results for every
  requested transformation. The latter requires a nonempty intersection.}
  \item{bins}{Number of equal-width bins per panel, from 2 to 10000.}
  \item{normal}{If true, overlay the expected share in a bin of the
  same width under a normal distribution with the panel mean and sample SD.}
  \item{ncol}{Number of panel columns, a positive integer up to 10000.}
  \item{title}{Plot title. Use \code{""} to suppress the default.}
  \item{separate}{Return a named list of individual ggplots, one per
  transformation. Common sample selection takes place before splitting.}
  \item{max_points}{Maximum points per Q-Q panel, an integer of at least
  two. Use \code{Inf} to draw every observation. Full data determine plotting
  positions and the reference line. Thinning is deterministic and retains
  both extremes.}
}
\details{
The default order follows the graphical ladder in Stata:
\code{cube}, \code{square}, \code{identity}, \code{sqrt}, \code{log},
\code{invsqrt}, \code{inverse}, \code{invsq}, \code{invcube}.
Their formulas are \eqn{x^3}, \eqn{x^2}, \eqn{x}, \eqn{\sqrt{x}},
\eqn{\ln x}, \eqn{1/\sqrt{x}}, \eqn{1/x}, \eqn{1/x^2} and \eqn{1/x^3}.
Ordinary reciprocals reverse order on positive inputs. The square and
inverse square lose sign when the input has both signs. Logs and inverse
square roots require positive values. Square roots include zero.
Other reciprocals exclude zero. The extensions \code{asinh} and
\code{log1p} accept all finite real values and values greater than -1,
respectively. No shift is applied implicitly.

Axes adjust to the data in each panel. Histogram heights are proportions
of the included observations. The normal overlay integrates the reference
distribution over a moving window one bin wide. A normal Q-Q plot compares
ordered observations with \code{qnorm(ppoints(n))}. Its dashed line passes
through the first and third quartiles. Constant samples have no reference
line. Empty panels are labeled when using available observations.

Skewness and excess kurtosis use central moments with divisor n:
\eqn{m_3/m_2^{3/2}} and \eqn{m_4/m_2^2 - 3}. They are undefined for
constant samples, with minimum counts of three and four respectively.
Standard deviation uses divisor n - 1. Quartiles use R's type 7 definition.
All rows receive equal weight. These functions do not select a preferred
transformation.
}
\value{
\code{ladder_hist} and \code{ladder_qq} return editable ggplot objects.
With \code{separate = TRUE} they return a list named by transformation.
Use \code{\link{ladder_save}} to export one or all of the plots.
\code{ladder_summary} returns a data frame with one row per requested
transformation. The columns are:
\describe{
\item{transformation, formula, sample}{Name, expression, and sampling rule.}
\item{n_total, n_missing, n_infinite}{Input count, NA or NaN count,
and count of positive or negative infinities.}
\item{n_zero, n_negative}{Numbers of finite zero and negative input values.}
\item{n_domain, n_overflow}{Finite inputs outside the mathematical domain,
and in-domain inputs producing a non-finite result.}
\item{n_available, n_common}{Valid count for this transformation and
intersection count across the requested transformations.}
\item{n_used, n_lost, n_excluded}{Rows summarized, finite inputs omitted,
and all rows omitted including pre-existing non-finite values.}
\item{mean, sd, min, q1, median, q3, max, skewness, excess_kurtosis}{
Descriptive statistics in the transformed units. Undefined values are NA.}
}}
\references{
Tukey, J. W. (1977). \href{https://books.google.com/books/about/Exploratory_Data_Analysis.html?id=UT9dAAAAIAAJ}{\emph{Exploratory Data Analysis}}.
Addison-Wesley. See Chapter 3, \dQuote{Easy Re-expression}.

StataCorp. \emph{Ladder of powers}. \url{https://www.stata.com/manuals/rladder.pdf}
}
\examples{
ladder_hist(mtcars, "mpg")
ladder_qq(airquality$Ozone, transformations = c("identity", "sqrt", "log"))
v <- c(0, 0, 1, 2, 4, 8, 16, NA)
tr <- c("identity", "log", "asinh")
ladder_summary(v, transformations = tr)
ladder_summary(v, transformations = tr, sample = "common")
ladder_hist(v, transformations = tr, bins = 8, title = "Recorded flows")
}
