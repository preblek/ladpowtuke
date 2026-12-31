library(ladpowtuke)
library(ggplot2)
km <- data.frame(distance = c(0, 0, 20, 90, 450, 900, 3000, NA))
tr <- c("identity", "log", "asinh")
h <- ladder_hist(km, distance, tr, separate = TRUE)
q <- ladder_qq(km, "distance", tr, sample = "common", separate = TRUE)
stopifnot(identical(names(h), tr), identical(names(q), tr),
          all(vapply(h, inherits, logical(1), "ggplot")),
          nrow(ggplot_build(q$identity)$data[[1]]) == 5L,
          nrow(ggplot_build(q$asinh)$data[[1]]) == 5L,
          identical(ggplot_build(h$log)$data[[1]],
                    ggplot_build(ladder_hist(km, distance, "log"))$data[[1]]))
h$log <- h$log + labs(title = "Log distance") + theme_classic()
stopifnot(identical(h$log$labels$title, "Log distance"))
folder <- tempfile("ladder-")
f <- file.path(folder, "fig")
fmts <- if (capabilities("cairo") && capabilities("png")) c("pdf","png") else "pdf"
files <- ladder_save(h, f, formats = fmts, dpi = 72)
stopifnot(identical(files, paste0(f, "_", rep(tr,each=length(fmts)), ".", fmts)),
          all(file.size(files)>0), all(file.exists(files)))
single <- ladder_save(q$log, file.path(folder,"custom.pdf"))
stopifnot(identical(single,file.path(folder,"custom.pdf")),file.size(single)>0)
bad <- function(x) inherits(try(x, silent = TRUE),"try-error")
stopifnot(bad(ladder_hist(1:3, separate = 1)),
          bad(ladder_save(h, f, formats = "pdf")),
          bad(ladder_save(h, f, formats = c("pdf","unknown"))),
          bad(ladder_save(h, f, formats = c("png","PNG"))),
          bad(ladder_save(list("../other" = h$log), single)),
          bad(ladder_save(unname(h), single)),
          bad(ladder_save(h, single, formats = "pdf")),
          bad(ladder_save(h, f)), bad(ladder_save(1, single)))
ladder_save(h$log, single, overwrite = TRUE)
