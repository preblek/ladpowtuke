# ladpowtuke

Explore how rescaling a numeric variable changes its distribution and
which observations remain available. The package produces descriptive
statistics and editable ggplot2 graphics. It does not fit models.

[Tutorial](https://preblek.github.io/ladpowtuke/articles/trade.html) |
[Examples](https://preblek.github.io/ladpowtuke/articles/examples.html) |
[Reference](https://preblek.github.io/ladpowtuke/reference/index.html) |
[Download the first release](https://github.com/preblek/ladpowtuke/releases/tag/v0.3.0)

## Getting started

Run these commands in R 4.1 or newer.
Building the vignette requires knitr, rmarkdown and Pandoc.

```r
install.packages(c("remotes", "knitr", "rmarkdown"))
remotes::install_github("preblek/ladpowtuke", build_vignettes = TRUE, upgrade = "never")
library(ladpowtuke)
vignette("trade", package = "ladpowtuke")
```

## Try the example data

The package includes 1,200 simulated observations for eight fictional
trading partners, 30 targets and five periods. No external data are needed.
See `?trade_example` for units and [the generator](data-raw/trade_example.R)
for the simulation code.

```r
data(trade_example)
head(trade_example)
ladder_hist(trade_example, target_gdp_billions)
ladder_summary(trade_example, dependence_pp, c("identity", "log", "asinh"))
```

## Compare scales

```r
ladder_hist(mtcars, mpg)
ladder_qq(mtcars, mpg)

km <- c(0, 0, 20, 50, 100, 250, 600, 1500, 5000, 9000, NA)
forms <- c("identity", "log", "asinh")
ladder_hist(km, transformations = forms, bins = 8, normal = FALSE)
fields <- c("formula", "n_missing", "n_domain", "n_used", "skewness")
ladder_summary(km, transformations = forms)[fields]
ladder_summary(km, transformations = forms, sample = "common")[fields]
```

By default, each transformation uses every observation for which it gives
a finite result. In the example, log distance excludes both zeros. Setting
`sample = "common"` restricts every panel to the same eight positive values.
The missing value is counted separately in both comparisons.

The default ladder includes `cube`, `square`, `identity`, `sqrt`, `log`,
`invsqrt`, `inverse`, `invsq` and `invcube`. The ordinary reciprocals
reverse the ordering of positive values. Request `asinh` and `log1p`
explicitly to compare alternatives that retain zeros.

See `?ladder_hist` for details about the plots and summary columns.

## Edit and export plots

Both `ladder_hist()` and `ladder_qq()` return a single ggplot by default.
With `separate = TRUE` each transformation gets its own editable plot.
A common sample is determined across the requested transformations before
the plots are separated.

```r
library(ggplot2)
plots <- ladder_hist(mtcars, mpg, c("identity", "log"), separate = TRUE)
plots$log <- plots$log + labs(title = "Fuel economy") + theme_classic()
plots$log
ladder_save(plots$log, "figures/log_mpg.pdf")
ladder_save(plots, "figures/mpg", formats = c("pdf", "png"), dpi = 300)
```

The last call writes four files, one PDF and one PNG for each of
`mpg_identity` and `mpg_log`. JPEG, TIFF, EPS and SVG are also supported.
SVG requires Cairo. Use `overwrite = TRUE` to replace existing files.
Individual plots also work with `ggplot2::ggsave()`.

## License

The [MIT License](https://github.com/preblek/ladpowtuke/blob/main/LICENSE.md)
applies to ladpowtuke, including version 0.3.0. The original release
archive predates this license notice.
