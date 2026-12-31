# Choosing a scale for your data

<div class="ladpowtuke-intro">
<p class="ladpowtuke-kicker">THE LADPOWTUKE R PACKAGE</p>
<p class="ladpowtuke-lead">Taking the log of distance removes every pair of countries that shares a border. How much does that change what you see?</p>
<p>Compare <a href="https://books.google.com/books/about/Exploratory_Data_Analysis.html?id=UT9dAAAAIAAJ">Tukey’s ladder of powers</a> with other transformations in R. Inspect the distribution of each variable, count the observations you lose and repeat the comparison on the same rows.</p>
<p class="ladpowtuke-actions"><a class="btn btn-primary" href="articles/examples.html#compare-saved-predictions">Try the 0.5.0 examples</a> <a class="btn btn-outline-primary" href="articles/trade.html">Start the tutorial</a></p>
</div>

## New in 0.5.0

In one model, the predicted probability of commercial expansion fell by
6.4 percentage points as GDP rose from $500 billion to $1.5 trillion.
In another, it rose by 8.9 points. Several predictors changed scale.
[Reproduce the comparison](articles/guidance.html#check-the-conclusion-you-would-put-in-the-paper)
using the saved probabilities.

- [`ladder_compare()`](reference/ladder_compare.html) plots predictions from different models at the same GDP values. [Try the example](articles/examples.html#compare-saved-predictions).
- [`ladder_contrasts()`](reference/ladder_contrasts.html) calculates the change in each model and flags reversals. With paired draws, it also estimates a credible interval for the change. [Work through six draws](articles/examples.html#calculate-a-change-within-each-posterior-draw).

## Explore the data before fitting a model

<figure class="ladpowtuke-hero">
<picture><source media="(max-width: 600px)" srcset="images/distance-mobile.png"><img src="images/distance.png" alt="Three distance histograms. The original and inverse hyperbolic sine include all 1,200 simulated observations. The logarithm excludes the ten shared-border observations."></picture>
<figcaption>Two pairs of countries share a border in all five periods. The natural log excludes those ten observations. The inverse hyperbolic sine keeps them at zero, well to the left of the other pairs.</figcaption>
</figure>

An extra $10 billion doubles a $10 billion economy but adds only 1% to a
trillion-dollar economy. [`ladder_changes()`](reference/ladder_changes.html)
shows what that increase looks like on each scale.
[**Compare the changes**](articles/examples.html#compare-the-same-increase-on-four-scales)

In the simulated trade data, 56 observations above $830 billion represent
only two countries. [`ladder_support()`](reference/ladder_support.html)
counts rows, distinct values and identifiers within each range.
[**Count countries and periods**](articles/examples.html#count-the-countries-behind-the-rows)

## Install ladpowtuke

Download the [R source package for version 0.5.0](https://github.com/preblek/ladpowtuke/releases/download/v0.5.0/ladpowtuke_0.5.0.tar.gz) and run these commands from your download folder in R 4.1 or later.

```r
install.packages(c("ggplot2", "rlang", "scales"))
install.packages("ladpowtuke_0.5.0.tar.gz", repos = NULL, type = "source")
library(ladpowtuke)
```

For the latest development version, use `remotes::install_github("preblek/ladpowtuke")`.

The [MIT License](https://github.com/preblek/ladpowtuke/blob/main/LICENSE.md) applies to ladpowtuke, including the original 0.3.0 release. That archive predates the license notice.

## Reproduce the comparison

The package includes a [simulated trade panel](reference/trade_example.html). Each row describes one pair of countries in one period. The following code reproduces the three distributions above.

```r
library(ladpowtuke)
data(trade_example)
forms <- c("identity", "log", "asinh")
ladder_hist(trade_example, distance_km, transformations = forms,
            normal = FALSE, title = "Distance between trading partners")
```

Now add `sample = "common"` to use only the 1,190 distances that all three transformations can accommodate.

```r
ladder_hist(trade_example, distance_km, transformations = forms,
            sample = "common", normal = FALSE)
```

The two transformed distributions now look remarkably similar. The first comparison changed both the scale and the observations. The second isolates the change in scale.

## Choosing a transformation

An additional 100 kilometers may matter more for two nearby countries than for two countries an ocean apart. That is a reason to consider a transformation. A more symmetric histogram alone cannot establish how distance affects trade.

- [Read the practical guide](articles/guidance.html) to decide whether to transform a predictor and check whether your conclusions depend on that choice.
- [Follow the tutorial](articles/trade.html) to compare GDP, commercial dependence and distance.
- [Try the examples](articles/examples.html) to explore zeros, negative values, measurement units and plot exports.
- [Browse the reference](reference/index.html) for function arguments and examples.

## Further reading

**The ladder of powers.** John W. Tukey (1977), [*Exploratory Data Analysis*](https://books.google.com/books/about/Exploratory_Data_Analysis.html?id=UT9dAAAAIAAJ), Addison-Wesley. Chapter 3, “Easy Re-expression,” introduces the idea of moving between scales.

**A visual introduction.** David Scott’s [*Tukey’s Ladder of Powers*](https://onlinestatbook.com/2/transformations/tukey.html) illustrates how a transformation can straighten a curved relationship. For negative powers Scott uses a minus sign to preserve the ordering of positive values. The package uses ordinary reciprocals, which reverse that ordering.

**Choosing a functional form.** [Rönkkö, Aalto, Tenhunen and Aguirre-Urreta (2022)](https://doi.org/10.1177/1094428121991907) explain why the expected relationship between variables should guide the choice of scale. Their discussion of curved relationships is particularly useful when a turning point appears near the edge of the data.

**Understanding normality.** [Lumley, Diehr, Emerson and Chen (2002)](https://doi.org/10.1146/annurev.publhealth.23.100901.140546) use simulations to examine mean comparisons and linear regression with highly skewed outcomes. Before transforming an outcome, consider whether the mean on the new scale still answers the question you set out to study.

**From coefficients to predictions.** [Rainey (2017)](https://doi.org/10.1017/pan.2017.11) examines what happens when we convert coefficients into predicted probabilities and other quantities. An unbiased coefficient estimate can still yield a biased prediction in a finite sample.

The [tutorial](articles/trade.html#further-reading) includes full references and links to the graphical ladder that inspired the package.
