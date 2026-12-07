# BGPhazard demo: plan

Status: DRAFT v1 (2026-12-07). Edit decisions in place and log changes at the bottom.

## Goal
A public, CV-ready page showing why BGPhazard is useful. The central claim:

> A Bayesian nonparametric hazard-rate model that makes no Weibull or proportional-hazards assumption, and returns uncertainty bands for free.

Audience: industry data-science hiring managers and recruiters. The 60-second test: a visitor understands what it is, why it matters, and so what.

## Decisions so far
- No interactivity. Static figures only (decided 2026-12-07).
- Tool: a single Quarto document (`index.qmd`) with R chunks, rendered to one self-contained HTML (`embed-resources: true`).
- Lead with the result, then the theory. The theory is one short section below the hero plot.
- Every example includes a baseline (Kaplan-Meier, Cox or Weibull) next to the BGPhazard fit.
- Credit coauthors and link to https://github.com/EAMI91/BGPhazard (GPL >= 2). The demo does not modify the package.
- The demo lives in its own folder, separate from the clone, and will become its own repo later.

## Page structure
1. Hero: one plot plus a one-sentence claim.
2. Why it matters: where parametric or Cox assumptions fail.
3. Example 1: Gehan 6-MP (classic, small, bundled). Hazard with bands vs Kaplan-Meier.
4. Example 2: non-monotone hazard (candidate: BMT, bundled). Weibull fit visibly fails.
5. Example 3 (optional): sensitivity to K and the prior, as small-multiples instead of sliders.
6. Short theory: Markov Beta and Gamma processes in about 5 lines, with references.
7. Credits, license, repo link.

## Data (all public)
Bundled in the package: `gehan`, `BMTKleinbook`, `KIDNEY`, `leukemiaFZ`, `psych`, `crm3`.
Optional extras from the R `survival` package: `rotterdam` (breast cancer, hazard peaks then declines), `veteran`.

Exploration result (2026-12-07, `explore/01_hazard_shapes.R` -> `explore/hazard_shapes.png`): life-table hazard vs best Weibull.

| Dataset | n / events | Shape | Weibull fit |
|---|---|---|---|
| `rotterdam` recurrence (survival pkg) | 2982 / 1518 | rises to a peak near year 1, then declines | monotone: misses the peak. **Best hero** (large, real, clean story) |
| `BMTKleinbook` | 43 / 26 | sharp early peak (~day 60), then low | monotone: misses the peak. Strong, but small n |
| `leukemiaFZ` | 33 / 30 | spike early, then flat | misses the spike |
| `gehan` 6-MP | 21 / 9 | roughly flat/noisy | fits fine. Classic and small: good as the "sanity" example, not the "why" |
| `veteran`, `lung` | 137, 228 | decreasing / increasing | Weibull fits fine: not useful for the "why" |
| `KIDNEY`, `psych`, `gehan` control | small | noisy | not compelling |

Proposed: hero = `rotterdam`; Example 2 = BMT; Example 1 (intro/baseline) = `gehan`.
Risk to check in step 2: BGPhazard MCMC speed and memory at n = 2982 (it is untested at that size).

## Milestones
1. Explore the datasets and pick the 2-3 with the clearest story. Check hazard shape against KM or Weibull.
2. Thin vertical slice: Example 1 end to end (fit, baseline, plot), rendered locally.
3. Add Example 2 (and 3), then the hero and theory text.
4. Polish and write the one-line "so what" for each example.
5. Deploy (decide last; default is GitHub Pages).

## Open questions
- Hero dataset: proposed `rotterdam` (see Data). Confirm after checking MCMC runtime at n = 2982.
- Hosting: GitHub Pages vs Cloudflare Pages vs Netlify. Custom domain?
- Licensing note on the page: GPL for the package. Which license for the demo code?

## Change log
- 2026-12-07: v1 drafted after dropping interactivity.
- 2026-12-07: dataset exploration done; hero proposed. R is now 4.6.2 (user library at `%LOCALAPPDATA%/R/win-library/4.6`).
- 2026-12-07: MCMC speed OK (n=2982, 3000 it ~2 s). Helper `R/compare.R` and first figures done. Context doc: `STORY.md`. For the author: `as_tibble.matrix` name-repair warning in LambdaSumm.
- 2026-12-07: fixed as_tibble.matrix warning in LambdaSumm.R (uncommitted, EXPERIMENT comment).
- 2026-12-07: first full draft `index.qmd` rendered to `index.html`. Rotterdam truncated at 12y, K=12; gehan K=4.
- 2026-12-07: added business-case section (telco churn, modeldata::wa_churn) to index.qmd; see STORY.md 8a.
