# Run with Rscript pkgdown/build-site.R from the package root.
stopifnot(file.exists("_pkgdown.yml"))
pkgload::load_all(".", export_all = FALSE, quiet = TRUE)
dir.create("pkgdown/assets/images", recursive = TRUE, showWarnings = FALSE)
for (mobile in c(FALSE, TRUE)) {
  p <- ladpowtuke::ladder_hist(ladpowtuke::trade_example, distance_km,
    transformations = c("identity", "log", "asinh"), normal = FALSE,
    title = "Distance between trading partners", ncol = if (mobile) 1 else 3)
  if (mobile) p <- p + ggplot2::theme(plot.title = ggplot2::element_text(size = 13))
  ggplot2::ggsave(
    if (mobile) "pkgdown/assets/images/distance-mobile.png" else "pkgdown/assets/images/distance.png",
    p, device = ragg::agg_png, width = if (mobile) 4.4 else 9.4,
    height = if (mobile) 8.5 else 3.7, dpi = 180, bg = "white")
}
pkgload::unload("ladpowtuke")
pkgdown::build_site(preview = FALSE)
writeLines("Static site built with pkgdown.", "docs/.nojekyll")
stopifnot(all(file.exists(file.path("docs", c("index.html", "articles/trade.html",
  "articles/examples.html", "articles/guidance.html", "reference/index.html", "reference/trade_example.html",
  "reference/ladder_changes.html", "reference/ladder_support.html",
  "reference/ladder_compare.html", "reference/ladder_contrasts.html",
  "reference/ladder_hist.html", "reference/ladder_save.html", "news/index.html",
  "images/distance.png", "images/distance-mobile.png")))))
