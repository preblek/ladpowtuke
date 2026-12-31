library(ladpowtuke)
fails <- function(x) inherits(try(force(x), silent = TRUE), "try-error")
same <- function(x,y) isTRUE(all.equal(x, y, tolerance = 1e-12, check.attributes = FALSE))
z <- ladder_changes(c(10,100,1000), c(20,110,1010), units = "billions")
stopifnot(is.data.frame(z), identical(names(z), c("from","to","identity","sqrt","log","asinh")),
          all(z$identity == 10), same(z$log, log(z$to / z$from)),
          same(z$sqrt, sqrt(z$to) - sqrt(z$from)),
          same(z$asinh, asinh(z$to) - asinh(z$from)),
          identical(attr(z,"units"), "billions"))
a <- ladder_changes(c(-1,0,1,2,NA_real_,Inf), 2,
                    c("identity","sqrt","log","asinh","inverse","log1p"))
stopifnot(nrow(a)==6, all(is.na(a$log[c(1,2,5,6)])),
          is.na(a$sqrt[1]), is.na(a$inverse[2]), is.na(a$log1p[1]),
          a$inverse[3]==-.5, a$identity[4]==0, a$asinh[2]==asinh(2),
          identical(ladder_changes(3,1:3)$identity,c(-2,-1,0)),
          is.na(ladder_changes(1,1e130,"cube")$cube),
          is.na(ladder_changes(-1e308,1e308,"identity")$identity),
          ncol(ladder_changes(1,2,NULL))==11L,
          fails(ladder_changes(1:2,1:3)),fails(ladder_changes(1,2,"bad")),
          fails(ladder_changes(1,2,units=NA)), fails(ladder_changes(numeric(),2)),
          fails(ladder_changes("1",2)),fails(ladder_changes(1,2,c("sqrt","sqrt"))))
d <- data.frame(v=c(-1,0,0,1,1,1,3,NA,Inf),
                id=c("A","A","B","B","B","B",NA,"C","D"),
                yr=c(1,1,1,2,2,3,3,4,5))
s <- ladder_support(d,v,c(0,1,2),ids=list(units="id",periods=c("id","yr")))
stopifnot(identical(s$n_rows,c(3L,3L,0L,1L)), identical(s$n_values,c(2L,1L,0L,1L)),
          identical(s$n_units,c(2L,1L,0L,0L)), identical(s$n_periods,c(2L,2L,0L,0L)),
          attr(s,"n_excluded")==2, all(attr(s,"missing_ids")==1),
          identical(ladder_support(d,"v",c(-Inf,0,1,2,Inf),ids="id")$n_id,s$n_units),
          identical(ladder_support(d$v,breaks=c(0,1,2))$n_rows,s$n_rows),
          ladder_support(rep(5,10))$n_rows==10L,
          identical(ladder_support(1:8)$n_rows,rep(2L,4)),
          identical(ladder_support(1:3,breaks=1)$n_rows,c(1L,2L)),
          fails(ladder_support(c(NA_real_,Inf))),fails(ladder_support(1:3,breaks=c(1,1))),
          fails(ladder_support(1:3,breaks=c(2,1))),fails(ladder_support(1:3,breaks=NA_real_)),
          fails(ladder_support(d,v,ids="bad")),fails(ladder_support(d,v,ids=list(rows="id"))),
          fails(ladder_support(1:3,ids="id")),fails(ladder_support(d,v,ids=list(c("id","yr")))))
# Repetition within a group and separator-like characters must not merge keys.
d2 <- data.frame(v=1,a=c("a.b","a","a"),b=c("c","b.c","b.c"))
stopifnot(ladder_support(d2,v,ids=list(pairs=c("a","b")))$n_pairs==2)
for (p in list(plot(z), plot(a), plot(ladder_changes(0,1,"log")),
               plot(s), plot(s,counts=c("n_rows","n_units")),plot(ladder_support(1:10)))) {
  stopifnot(inherits(p,"ggplot"))
  invisible(ggplot2::ggplotGrob(p))
}
stopifnot(fails(plot(s, counts="bad")),fails(plot(z,ncol=0)))
data(trade_example)
tt <- ladder_support(trade_example,target_gdp_billions,breaks=830,
                     ids=list(targets="target", periods=c("target","period")))
stopifnot(sum(tt$n_rows)==1200, sum(tt$n_periods)==150, all(tt$n_rows==8*tt$n_periods))
