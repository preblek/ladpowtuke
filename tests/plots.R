library(ladpowtuke)
library(ggplot2)
x <- c(0,0,1:16,NA)
tr <- c("identity","log","asinh")
p <- ladder_hist(x,transformations=tr,bins=9)
q <- ladder_qq(x,transformations=tr,max_points=6)
stopifnot(inherits(p,"ggplot"),inherits(q,"ggplot"),
          identical(p$labels$title,"Transformations of x"))
b <- ggplot_build(p)
stopifnot(nrow(b$layout$layout)==3,nrow(b$data[[1]])==27,
          all(abs(tapply(b$data[[1]]$ymax,b$data[[1]]$PANEL,sum)-1)<1e-10))
z <- ggplot_build(q)$data[[1]]
stopifnot(nrow(z)<=18,min(z$y)==0,max(z$y)==16)
q2 <- ggplot_build(ladder_qq(x,transformations="identity",max_points=Inf))$data[[1]]
stopifnot(isTRUE(all.equal(q2$x, qnorm(ppoints(18)))), all(q2$y==x[1:18]))
stopifnot(nrow(ggplot_build(ladder_qq(x,transformations=tr,sample="common"))$data[[1]])==48)
for(v in list(0, -3:0, rep(1,10), c(NA_real_,NaN,Inf), c(-1,1,0))) {
  for (f in list(ladder_hist,ladder_qq)) {
    plot <- f(v)
    stopifnot(nrow(ggplot_build(plot)$layout$layout)==9)
    invisible(ggplotGrob(plot))
  }
}
stopifnot(length(ggplot_build(ladder_hist(mtcars, mpg, normal=FALSE))$data)==1)
