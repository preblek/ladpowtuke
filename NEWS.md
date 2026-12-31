# ladpowtuke 0.5.0

* Plot saved predictions on a common scale with `ladder_compare()`.
  Check the prediction grid and optionally compare estimation row IDs.
* Use `ladder_contrasts()` to measure a change in one outcome or in the
  gap between two outcomes. With posterior draws, changes are paired
  by draw ID within each specification.
* Both plot methods return editable ggplots. No model fitting is required.

# ladpowtuke 0.4.0

* Compare signed differences between pairs of values with `ladder_changes()`.
  Undefined changes remain visible as missing values.
* Count rows, distinct values, and individual or composite identifiers by
  interval with `ladder_support()`.
* Use `plot()` on either table for an editable ggplot that works with
  `ladder_save()`.

# ladpowtuke 0.3.0

First [GitHub release](https://github.com/preblek/ladpowtuke/releases/tag/v0.3.0).

* Compare the nine standard ladder transformations with `asinh()` and `log1p()`.
* Inspect histograms, normal Q-Q plots, summary statistics and sample exclusions.
* Choose all available observations or a common sample.
* Edit individual ggplot2 panels and save them as PDF, PNG, JPEG, TIFF, SVG or EPS.
* Work through the trade tutorial using 1,200 simulated observations included in the package.
