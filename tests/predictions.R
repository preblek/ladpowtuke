library(ladpowtuke)
eq <- function(x,y) isTRUE(all.equal(x,y,tolerance=1e-10,check.attributes=FALSE))
reject <- function(x) inherits(try(force(x),silent=TRUE),"try-error")
d <- data.frame(value=c(10,20,10,20), type=c("a","a","b","b"),
                p=c(.3,.5,.7,.5))
d$lo <- d$p-.05
d$hi <- d$p+.05
e <- d[4:1,]
e$value <- 30-e$value
p <- ladder_compare(list(A=d,B=e), "value","type","p","lo","hi",
                    scale="probability",observed=c(10,10,12,21),
                    sample_ids=list(B=3:1,A=1:3))
t <- ladder_contrasts(p,10,20)
stopifnot(p$same_sample,p$same_grid,nrow(as.data.frame(p))==8L,
          all(t$direction_changed),all(t$n_draws==0),all(is.na(t$lower)),
          all(is.na(t$upper)),all(is.na(t$prob_positive)),eq(t$change,c(20,-20,-20,20)),
          all(t$n_observed==3),!any(t$outside_range),
          eq(ladder_contrasts(p,20,10)$change,-t$change),
          eq(ladder_contrasts(p,10,20,c("a","b"))$change,c(40,-40)))
invisible(capture.output(print(p)))
# A different grid or sample must be disclosed. Never interpolate silently.
u <- suppressWarnings(ladder_compare(list(A=d,B=transform(e,value=value+1)),
                        "value","type","p",sample_ids=list(A=1:3,B=1:2)))
stopifnot(!u$same_sample,!u$same_grid,reject(ladder_contrasts(u,10,20)))
single <- ladder_compare(data.frame(x=0,y=2),"x",estimate="y")
stopifnot(is.na(ladder_contrasts(single,0,0)$direction_changed))
# Pair by ID rather than row position, even when two outcomes are contrasted.
v <- expand.grid(id=c("C","B","A"), x=c(0,1), y=c("a","b"),stringsAsFactors=FALSE)
v$p <- c(10,20,30,11,24,38,90,80,70,89,76,62)
v <- v[c(1,6,11,5,10,2,9,3,7,4,12,8),]
b <- ladder_compare(v,"x","y","p",draw="id",scale="percent",level=.8)
z <- ladder_contrasts(b,0,1)
gap <- ladder_contrasts(b,0,1,c("a","b"))
delta <- c(1,4,8)
stopifnot(eq(z$change,c(mean(delta),-mean(delta))),all(z$n_draws==3),
          eq(c(z$lower[1],z$upper[1]),quantile(delta,c(.1,.9))),
          eq(z$prob_positive,c(1,0)),eq(gap$change,2*mean(delta)),
          eq(gap$lower,2*quantile(delta,.1)),eq(gap$upper,2*quantile(delta,.9)))
# IDs never pair across separate fits. Different draw counts are valid.
two <- ladder_compare(list(one=v,two=subset(v,id!="A")),"x","y","p",draw="id")
stopifnot(eq(ladder_contrasts(two,0,1)$n_draws,c(3,3,2,2)))
stopifnot(reject(ladder_compare(v,"x","y","p")),reject(ladder_compare(v[-1,],"x","y","p",draw="id")),
          reject(ladder_compare(rbind(v,v[1,]),"x","y","p",draw="id")),
          reject(ladder_compare(d,"value","type","p",lower="lo")),
          reject(ladder_compare(d,"value","type","p","hi","lo")),
          reject(ladder_compare(d,"value","type","p","lo","hi",draw="type")),
          reject(ladder_compare(v,"x","y","p",draw="id",scale="probability")),
          reject(ladder_compare(list(d),"value","type","p")),
          reject(ladder_compare(d,"value","type","p",level=1)),
          reject(ladder_compare(d,"value","type","p",sample_ids=list(Model=c(1,1)))),
          reject(ladder_compare(list(A=d,B=e[1:2,]),"value","type","p")),
          reject(ladder_compare(transform(d,p=Inf),"value","type","p")),
          reject(ladder_contrasts(b,0,2)),reject(ladder_contrasts(b,1,0,c("a","a"))),
          reject(ladder_contrasts(b,0,1,c("a","missing"))))
for (g in list(plot(single),plot(p),plot(t),plot(z),plot(b,points=FALSE),
               plot(gap),plot(two))) {
  stopifnot(inherits(g,"ggplot"))
  invisible(ggplot2::ggplotGrob(g))
}
