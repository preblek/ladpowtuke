library(ladpowtuke)
data("trade_example", package = "ladpowtuke")
d <- trade_example
stopifnot(identical(dim(d), c(1200L, 6L)), all(is.finite(as.matrix(d))),
          !anyDuplicated(d[c("partner", "target", "period")]),
          nrow(unique(d[c("target", "period", "target_gdp_billions")])) == 150L,
          nrow(unique(d[c("partner", "target", "distance_km")])) == 240L,
          all(d$target_gdp_billions > 0), all(d$distance_km >= 0),
          all(d$dependence_pp >= 0 & d$dependence_pp <= 100))
forms <- c("identity", "log", "asinh")
a <- ladder_summary(d, distance_km, forms)
b <- ladder_summary(d, distance_km, forms, sample = "common")
s <- ladder_summary(d, dependence_pp, forms)
stopifnot(all(a$n_used == c(1200, 1190, 1200)), all(b$n_used == 1190),
          all(s$n_used == c(1200, 1170, 1200)))
