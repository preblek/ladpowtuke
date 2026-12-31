# ladpowtuke

Explore [Tukey's ladder of powers](https://books.google.com/books/about/Exploratory_Data_Analysis.html?id=UT9dAAAAIAAJ)
and see how rescaling a numeric variable changes its distribution and
which observations remain available. Compare saved predictions across
models and calculate changes from paired posterior draws. The package
produces editable ggplot2 graphics and does not fit models.

[Tutorial](https://preblek.github.io/ladpowtuke/articles/trade.html) |
[Examples](https://preblek.github.io/ladpowtuke/articles/examples.html) |
[Reference](https://preblek.github.io/ladpowtuke/reference/index.html) |
[Download version 0.5.0](https://github.com/preblek/ladpowtuke/releases/tag/v0.5.0)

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

## Compare changes and count distinct units (0.4.0)

An extra 10 billion dollars doubles a 10 billion dollar economy and adds
only one percent to a trillion dollar economy. Compare the same increase
on four scales, then count how many targets and target-periods contribute
to each range of GDP in the simulated panel.

```r
gdp <- c(10, 100, 1000)
changes <- ladder_changes(gdp, gdp + 10, units = "USD billions")
changes
plot(changes)

support <- ladder_support(
  trade_example, target_gdp_billions, breaks = c(100, 500, 830),
  ids = list(targets = "target", target_periods = c("target", "period")),
  units = "USD billions"
)
support
plot(support, counts = c("n_rows", "n_target_periods", "n_targets"))
```

Each interval includes its upper endpoint. The last row counts GDP
strictly above 830 billion dollars. A target can contribute to several
intervals over time, so adding up the target counts can double count it.
See the [practical guide](https://preblek.github.io/ladpowtuke/articles/guidance.html)
for help choosing a scale.

## Compare saved predictions (0.5.0)

Here are two hypothetical sets of predicted probabilities. Give both
specifications the same GDP values in billions, even if one uses log GDP.

```r
levels_gdp <- data.frame(gdp = c(100, 500, 1500), p = c(.30, .40, .34))
log_gdp <- data.frame(gdp = levels_gdp$gdp, p = c(.30, .36, .44))
profiles <- ladder_compare(list(Levels = levels_gdp, Logged = log_gdp),
                           "gdp", estimate = "p", scale = "probability")
plot(profiles, xlab = "GDP (billions)")
ladder_contrasts(profiles, 500, 1500)
```

The predicted probability falls 6 percentage points in one specification
and rises 8 in the other. To quantify uncertainty in each change, supply
individual predictions and identify the draw column with `draw = "id"`.
[Try the paired draws example](https://preblek.github.io/ladpowtuke/articles/examples.html#calculate-a-change-within-each-posterior-draw).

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
