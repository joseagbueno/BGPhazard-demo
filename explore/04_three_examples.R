suppressMessages({devtools::load_all("../../BGPhazard", quiet=TRUE); library(patchwork)})
source("../R/compare.R")
data(gehan); data(BMTKleinbook)
ex <- list(
  gehan    = list(t = gehan$time[gehan$treat=="6-MP"], d = gehan$cens[gehan$treat=="6-MP"], K = 4,  x = "Weeks"),
  bmt      = list(t = BMTKleinbook$times, d = BMTKleinbook$delta, K = 20, x = "Days"),
  rotterdam= list(t = rotterdam$rtime[rotterdam$rtime>0]/365.25, d = rotterdam$recur[rotterdam$rtime>0], K = 12, x = "Years since surgery", trunc = 12))
for (n in names(ex)) { e <- ex[[n]]
  tm <- system.time(p <- plot_compare(e$t, e$d, e$K, 3000, e$x, trunc = if (is.null(e$trunc)) Inf else e$trunc))[3]
  cat(n, "fit+plot:", round(tm,1), "s; Weibull shape", round(p$weibull$shape,2), "\n")
  ggplot2::ggsave(sprintf("../figures/%s.png", n), p$hazard + p$survival, width = 11, height = 4.6, dpi = 130)
}
