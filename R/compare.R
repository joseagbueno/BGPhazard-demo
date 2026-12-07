# Helpers for the BGPhazard demo: fit the Markov gamma process model and compare it
# against Weibull (parametric) and Kaplan-Meier (nonparametric survival) baselines.
suppressMessages({library(ggplot2); library(survival); library(dplyr)})

fit_bgp <- function(times, delta, K = 20, iterations = 3000, seed = 1, type.t = 3) {
  set.seed(seed)
  fit <- suppressWarnings(suppressMessages(utils::capture.output(
    f <- GaMRes(times, delta, type.t = type.t, K = K, type.c = 1, iterations = iterations, printtime = FALSE))))
  s <- tibble::deframe(suppressWarnings(BGPhazard:::LambdaSumm(f, 0.95)))
  tao <- BGPhazard:::extract(f, "tao")
  list(fit = f, tao = tao,
       haz = data.frame(x0 = tao[-length(tao)], x1 = tao[-1], mean = s$SUM.h$mean,
                        lower = s$SUM.h$lower, upper = s$SUM.h$upper),
       surv = data.frame(t = s$SUM.S$t, S = s$SUM.S$`S^(t)`, lower = s$SUM.S$lower, upper = s$SUM.S$upper))
}

weibull_curves <- function(times, delta, grid) {
  w <- survreg(Surv(times, delta) ~ 1, dist = "weibull")
  sc <- exp(coef(w)); k <- 1 / w$scale
  grid <- grid[grid > 0]
  list(haz = data.frame(t = grid, h = (k / sc) * (grid / sc)^(k - 1)),
       surv = data.frame(t = grid, S = exp(-(grid / sc)^k)), shape = k)
}

plot_compare <- function(times, delta, K = 20, iterations = 3000, xlab = "Time", type.t = 3, trunc = Inf) {
  # Administrative truncation: follow-up beyond `trunc` is treated as censored at `trunc`
  # (the far tail has too few subjects at risk to estimate reliably).
  delta <- ifelse(times > trunc, 0, delta); times <- pmin(times, trunc)
  b <- fit_bgp(times, delta, K, iterations, type.t = type.t)
  grid <- seq(0, max(times), length.out = 300)
  w <- weibull_curves(times, delta, grid)
  km <- survfit(Surv(times, delta) ~ 1)
  kmd <- data.frame(t = c(0, km$time), S = c(1, km$surv), lo = c(1, km$lower), hi = c(1, km$upper))
  cols <- c("BGPhazard (Markov gamma)" = "#1f4e79", "Weibull" = "#c0392b", "Kaplan-Meier" = "grey30")
  th <- theme_minimal(base_size = 12) + theme(legend.position = "bottom", legend.title = element_blank(),
                                             panel.grid.minor = element_blank())
  ph <- ggplot() +
    geom_rect(data = b$haz, aes(xmin = x0, xmax = x1, ymin = lower, ymax = upper), fill = "#1f4e79", alpha = .18) +
    geom_segment(data = b$haz, aes(x = x0, xend = x1, y = mean, yend = mean, colour = "BGPhazard (Markov gamma)"), linewidth = 1) +
    geom_line(data = w$haz, aes(t, h, colour = "Weibull"), linewidth = 1) +
    scale_colour_manual(values = cols) + labs(x = xlab, y = "Hazard rate", title = "Hazard rate") + th + theme(legend.position = "none")
  ps <- ggplot() +
    geom_ribbon(data = b$surv, aes(t, ymin = lower, ymax = upper), fill = "#1f4e79", alpha = .18) +
    geom_line(data = b$surv, aes(t, S, colour = "BGPhazard (Markov gamma)"), linewidth = 1) +
    geom_step(data = kmd, aes(t, S, colour = "Kaplan-Meier")) +
    geom_line(data = w$surv, aes(t, S, colour = "Weibull"), linewidth = 1) +
    scale_colour_manual(values = cols) + scale_y_continuous(limits = c(0, 1)) +
    labs(x = xlab, y = "Survival probability", title = "Survival function") + th
  list(hazard = ph, survival = ps, bgp = b, weibull = w)
}
