# BGPhazard demo

A short, static demo page for [BGPhazard](https://github.com/EAMI91/BGPhazard), an R package for Bayesian nonparametric hazard-rate models (Markov beta and gamma processes), showing on public data where it beats a parametric (Weibull) assumption, including a business example on customer churn.

**Page:** `index.html` (rendered from `index.qmd`; self-contained, open it in any browser).

## Context docs
- `STORY.md`: why these datasets, what is plotted, why it works.
- `PLAN.md`: plan, decisions and change log.
- `explore/`: dataset exploration scripts and figures.

## Render it yourself
1. Install R (4.5 or later) and [Quarto](https://quarto.org).
2. Install packages: `install.packages(c("remotes", "survival", "patchwork", "ggplot2", "dplyr", "tidyr", "scales", "modeldata", "knitr", "rmarkdown"))`
3. `quarto render index.qmd`

The first render installs BGPhazard from GitHub, pinned to commit `38b5da4` (official release 2.1.1), so the output does not depend on later changes to the package. The page was rendered against this unmodified release.

## Credits and license
BGPhazard is by its authors (GPL >= 2). Method: Nieto-Barajas & Walker (2002), *Scandinavian Journal of Statistics* 29: 413-424. Datasets: `rotterdam` (R `survival`), `wa_churn` (R `modeldata`, IBM sample data), `BMTKleinbook` and `gehan` (bundled with BGPhazard). The code in this repository is MIT licensed (see `LICENSE`).
