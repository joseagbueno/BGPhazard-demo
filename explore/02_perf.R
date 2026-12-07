suppressMessages({devtools::load_all("../../BGPhazard", quiet=TRUE); library(survival)})
x <- rotterdam; x <- x[x$rtime > 0,]; times <- x$rtime/365.25; delta <- x$recur
for (it in c(100, 400)) {
  set.seed(1); tm <- system.time(fit <- suppressWarnings(GaMRes(times, delta, type.t = 3, K = 20, type.c = 1, iterations = it)))
  cat(sprintf("Gamma K=20 iter=%d n=%d: %.1fs  (%s MB)\n", it, length(times), tm[3], round(as.numeric(object.size(fit))/1e6,1)))
}
