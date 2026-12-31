\name{trade_example}
\alias{trade_example}
\docType{data}
\title{Simulated trade data for comparing transformations}
\description{
A balanced teaching panel of 30 hypothetical targets, eight partners and
five periods. All values are simulated. No real countries or years are identified.
}
\usage{trade_example}
\format{
A data frame with 1,200 rows and six columns.
\describe{
\item{partner}{Integer identifying a fictional trading partner.}
\item{target}{Integer identifying a fictional target.}
\item{period}{Time index from 1 to 5.}
\item{target_gdp_billions}{Target GDP in billions of US dollars. The same
value is repeated for all partners in a target and period.}
\item{distance_km}{Distance between partners in kilometers. Two pairs share
a border, coded as zero in all five periods.}
\item{dependence_pp}{Target share of the partner's trade in percentage
points. A value of 1 means one percent. Thirty observations have zero trade.}
}}
\source{
Generated with a fixed seed in \code{data-raw/trade_example.R} in the
source repository. These data illustrate the effect of transformations
and should not be used for empirical inference.
}
\examples{
data(trade_example)
head(trade_example)
ladder_summary(trade_example, distance_km, c("identity", "log", "asinh"))
}
\keyword{datasets}
