library(ladpowtuke)
eq <- function(x,y) isTRUE(all.equal(x,y, tolerance=1e-10,check.attributes=FALSE))
reject <- function(x) inherits(try(force(x), silent = TRUE), "try-error")
types <- c("cube","square","identity","sqrt","log","invsqrt","inverse","invsq","invcube")
tr <- c(types,"asinh","log1p")
s <- function(x, ...) ladder_summary(x, transformations = tr, ...)
x <- c(-2,-1,-.5,0,1,2,4,NA,NaN,Inf,-Inf)
a <- s(x)
stopifnot(identical(ladder_summary(x)$transformation, types),
          identical(a$transformation,tr), all(a$n_zero == 1),all(a$n_negative == 3),
          all(a$n_missing == 2), all(a$n_infinite == 2),
          identical(as.integer(a$n_used), c(7L,7L,7L,4L,3L,3L,6L,6L,6L,7L,5L)),
          all(a$n_total == a$n_used + a$n_excluded),
          all(a$n_lost == a$n_domain + a$n_overflow),
          all(a$n_common == 3L))
b <- s(x,sample="common")
stopifnot(all(b$n_used == 3), identical(a$n_available,b$n_available),
          eq(b$mean,s(c(1,2,4))$mean),eq(b$n_lost,rep(4,11)),
          eq(s(1:4)$skewness[3],0), eq(s(1:4)$excess_kurtosis[3],-1.36),
          eq(s(1:4)$sd[3],sd(1:4)), eq(a$mean[10],mean(asinh(x[1:7]))))
stopifnot(all(is.na(s(rep(1,5))$skewness)),all(is.na(s(1)$sd)),
          all(s(c(NA_real_,Inf))$n_used == 0),
          s(c(-1,0))$n_used[5]==0, s(c(1e120,1,2))$n_overflow[1]==1,
          is.finite(s(c(1e120,1,2))$skewness[3]))
d <- data.frame(x=x)
stopifnot(identical(ladder_summary(d,x),ladder_summary(x)),
          identical(ladder_summary(d,"x"),ladder_summary(x)),
          identical(ladder_summary(x),ladder_summary(rev(x))) ||
          eq(ladder_summary(x),ladder_summary(rev(x))))
stopifnot(reject(ladder_summary(-2:0,sample="common")),reject(ladder_summary(matrix(1:4,2))),
          reject(ladder_summary(factor("1"))),reject(ladder_summary(numeric())),
          reject(ladder_summary(x,transformations=c("log","log"))),
          reject(ladder_summary(x,transformations="unknown")),
          reject(ladder_summary(d,"bad")),reject(ladder_summary(d)),
          reject(ladder_hist(x,bins=1)),reject(ladder_hist(x,normal=NA)),
          reject(ladder_qq(x,ncol=0)),reject(ladder_qq(x,max_points=1)))
