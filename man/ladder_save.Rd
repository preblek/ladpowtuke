\name{ladder_save}
\alias{ladder_save}
\title{Save a plot or a named list of plots in one or more formats}
\description{
Export a ggplot or a set of plots produced with \code{separate = TRUE}.
List names are appended to the filename stem after an underscore.
}
\usage{
ladder_save(plot, filename, formats = NULL, width = 7, height = 5,
            units = "in", dpi = 300, overwrite = FALSE, ...)
}
\arguments{
\item{plot}{A ggplot or a nonempty list of ggplots named with unique
combinations of letters, digits, underscores and hyphens.}
\item{filename}{A single path including an extension, or a stem without
an extension when supplying \code{formats}. Parent folders are created
if necessary. Percent placeholders are unsupported.}
\item{formats}{Optional character vector of file formats. Use \code{pdf},
\code{png}, \code{svg}, \code{jpeg}, \code{jpg}, \code{tiff}, \code{tif}
or \code{eps}. SVG requires Cairo. Bitmap support depends on the R installation.}
\item{width, height}{Dimensions of each output file.}
\item{units}{Units of width and height, one of \code{"in"}, \code{"cm"},
\code{"mm"} or \code{"px"}.}
\item{dpi}{Resolution for bitmap images and pixel conversions.}
\item{overwrite}{If false, check for existing destination files before writing any plots.}
\item{...}{Additional arguments to \code{ggplot2::ggsave}, such as
\code{bg}. Choose options supported by all requested formats.}
}
\value{The output paths, returned invisibly in plot order and then format order.}
\seealso{\code{\link{ladder_hist}}, \code{\link[ggplot2]{ggsave}}}
\examples{
plots <- ladder_hist(mtcars, mpg, c("identity", "log"), separate = TRUE)
plots$log <- plots$log + ggplot2::labs(title = "Fuel economy")
ladder_save(plots$log, tempfile(fileext = ".pdf"))
ladder_save(plots, tempfile(), formats = "pdf")
}
