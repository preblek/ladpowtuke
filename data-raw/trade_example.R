# Run with Rscript --vanilla data-raw/trade_example.R from the package root.
# All inputs are invented. No external files are read.
set.seed(1117, kind = "Mersenne-Twister", normal.kind = "Inversion",
         sample.kind = "Rejection")
n_target <- 30L
n_partner <- 8L
n_period <- 5L
d <- expand.grid(partner = seq_len(n_partner), target = seq_len(n_target),
                 period = seq_len(n_period), KEEP.OUT.ATTRS = FALSE)
pair <- d$partner + n_partner * (d$target - 1L)
n_pair <- n_target * n_partner
size <- exp(log(28) + 2 * qnorm(ppoints(n_target)))
growth <- runif(n_target, -0.03, 0.10)
d$target_gdp_billions <- round(size[d$target] *
                               (1 + growth[d$target])^(d$period - 1L), 3)
km <- round(17000 * rbeta(n_pair, 2, 4))
km[1:3] <- c(0, 0, 20)
d$distance_km <- km[pair]
baseline <- rnorm(n_pair, log(0.03), 1.85)
share <- exp(baseline[pair] + rnorm(nrow(d), 0, 0.55))
share[sample.int(nrow(d), 30L)] <- 0
d$dependence_pp <- signif(share, 4)
trade_example <- d
save(trade_example, file = "data/trade_example.rda", version = 2, compress = "xz")
