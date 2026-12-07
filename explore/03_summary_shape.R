suppressMessages({devtools::load_all("../../BGPhazard", quiet=TRUE)})
data(gehan); t <- gehan$time[gehan$treat=="6-MP"]; d <- gehan$cens[gehan$treat=="6-MP"]
set.seed(1); fit <- suppressWarnings(GaMRes(t, d, type.t=3, K=8, type.c=1, iterations=3000, printtime=FALSE))
s <- tibble::deframe(LambdaSumm(fit, 0.95)); print(names(s)); print(head(s$SUM.h,3)); print(head(s$SUM.S,3)); print(nrow(s$SUM.S))
