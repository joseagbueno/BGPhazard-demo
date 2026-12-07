# Compare nonparametric (life-table) hazard vs best Weibull for candidate datasets.
suppressMessages({library(survival)})
load("../../BGPhazard/data/gehan.rda"); load("../../BGPhazard/data/BMTKleinbook.rda")
load("../../BGPhazard/data/leukemiaFZ.rda"); load("../../BGPhazard/data/psych.rda")
load("../../BGPhazard/data/KIDNEY.rda")

cand <- list(
  "gehan 6-MP"    = with(subset(gehan, treat == "6-MP"),   data.frame(t = time, d = cens)),
  "gehan control" = with(subset(gehan, treat == "control"), data.frame(t = time, d = cens)),
  "BMT (Klein)"   = data.frame(t = BMTKleinbook$times, d = BMTKleinbook$delta),
  "leukemiaFZ"    = data.frame(t = leukemiaFZ$time, d = leukemiaFZ$delta),
  "psych"         = data.frame(t = psych$time, d = psych$death),
  "KIDNEY t1"     = data.frame(t = KIDNEY$t1, d = KIDNEY$delta1),
  "rotterdam rec" = with(rotterdam, data.frame(t = rtime / 365.25, d = recur)),
  "veteran"       = with(veteran, data.frame(t = time, d = status)),
  "lung"          = with(lung, data.frame(t = time, d = status - 1))
)

lt_hazard <- function(t, d, k = 8) {
  br <- unique(quantile(t[d == 1], probs = seq(0, 1, length.out = k + 1)))
  br[1] <- 0; br[length(br)] <- max(t) + 1e-9
  mid <- numeric(); h <- numeric()
  for (i in seq_len(length(br) - 1)) {
    atrisk <- sum(t > br[i]); ev <- sum(t > br[i] & t <= br[i + 1] & d == 1)
    expo <- sum(pmin(pmax(t - br[i], 0), br[i + 1] - br[i]))
    mid <- c(mid, (br[i] + br[i + 1]) / 2); h <- c(h, ev / expo)
  }
  data.frame(mid, h)
}

png("hazard_shapes.png", 1500, 1200, res = 130); par(mfrow = c(3, 3), mar = c(4, 4, 3, 1))
res <- list()
for (nm in names(cand)) {
  x <- cand[[nm]]; x <- x[x$t > 0 & !is.na(x$t), ]
  w <- survreg(Surv(t, d) ~ 1, x, dist = "weibull"); shape <- 1 / w$scale
  lh <- lt_hazard(x$t, x$d)
  tt <- seq(min(lh$mid) * 0.5, max(x$t), length.out = 100)
  wh <- (shape / exp(coef(w))) * (tt / exp(coef(w)))^(shape - 1)
  plot(lh$mid, lh$h, type = "b", pch = 16, ylim = c(0, max(lh$h, wh) * 1.1), xlab = "time", ylab = "hazard",
       main = sprintf("%s (n=%d, ev=%d)", nm, nrow(x), sum(x$d)), cex.main = .9)
  lines(tt, wh, col = "red", lwd = 2)
  # crude non-monotonicity: sign changes in the life-table hazard after ranking peak position
  pk <- which.max(lh$h); res[[nm]] <- data.frame(dataset = nm, n = nrow(x), events = sum(x$d),
    weibull_shape = round(shape, 2), peak_pos = sprintf("%d/%d", pk, nrow(lh)),
    peak_over_end = round(max(lh$h) / lh$h[nrow(lh)], 1))
}
dev.off(); print(do.call(rbind, res), row.names = FALSE)
