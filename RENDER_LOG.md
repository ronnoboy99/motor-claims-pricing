# Render log — claims_pricing.qmd (local R + Quarto)

Rendered **6 December 2026** on this VM (Ubuntu 24.04, root).

## Toolchain

- R **4.3.3** ("Angel Food Cake"), installed via `apt-get install r-base r-base-dev`
- Quarto CLI **1.11.9** (quarto-1.11.9-linux-amd64.deb from GitHub releases)
- Render time: **151 seconds** (`quarto render claims_pricing.qmd`, exit 0)
- Output: `claims_pricing.html`, **2,714,921 bytes**, standalone with `embed-resources: true`

## R packages (CRAN, cloud.r-project.org)

| Package | Version |
|---|---|
| dplyr | 1.2.1 |
| tidyr | 1.3.2 |
| ggplot2 | 4.0.5 |
| xgboost | 3.2.1.1 |
| broom | 1.0.13 |
| knitr | 1.52 |
| rmarkdown | 2.32 |
| quarto (R pkg) | 1.5.1 |
| jsonlite | 2.0.0 |
| Matrix | 1.6.5 (bundled with R — CRAN 1.7-6 needs R ≥ 4.4) |
| foreign | 0.8.92 |
| shiny | 1.15.0 |

## Source files used

The **fixed** version Aaron sent on 6 Dec 2026 (`motor-claims-pricing-quarto-fixed_0_pm9u.zip`):
- `DensityBand` via `factor(ntile(Density, 5))` instead of quantile cut
- `sparse.model.matrix(..., na.action = na.pass)`
- YAML `embed-resources: true`
- requirements.R adds Matrix, foreign, shiny

Pre-fixed .qmd kept as `claims_pricing.qmd.pre-fixed.bak`.

## Data

Local CSVs in this folder — no network downloads. The `.qmd`'s `load_data()`
(OpenML → CASdatasets) is defined but **never called**; `raw` is built from
`read.csv("freMTPL2freq.csv")` / `read.csv("freMTPL2sev.csv")`.

## Outputs produced

| File | Size |
|---|---|
| `claims_pricing.html` | 2,714,921 bytes |
| `outputs/relativities.csv` | 4,576 bytes (67 rows) |
| `outputs/lift_chart.csv` | 590 bytes (10 deciles) |
| `outputs/model_comparison.csv` | 113 bytes |
| `outputs/base_premium.csv` | 32 bytes |
| `outputs/test_predictions_sample.csv` | 5,228,680 bytes (50,000 rows) |
| `images/eda_frequency.png` | 93,449 bytes |
| `images/lorenz_curve.png` | 94,527 bytes |
| `images/relativities.png` | 60,395 bytes |
| `images/lift_chart.png` | 50,600 bytes |

## Key numbers (rendered, test set)

- Policies: **678,013** | Claim rows: **26,639** | Train **542,410** / Test **135,603**
  (random 80/20 split — the .qmd sets no seed, so these vary slightly per run)
- Model comparison (test): GLM (Poisson × Gamma) frequency deviance **0.2389**,
  premium Gini **0.3334**; XGBoost frequency deviance **0.2362**, premium Gini
  **0.3342** — XGBoost slightly ahead on both, a much smaller gap than the
  Python run's frequency result.
- Base premium: **$54.16/year** at the baseline (most-common) level of each
  factor. (Python run: $112.19 — different baseline definition: R uses the
  most-common level per banded factor; Python used reference levels + median
  numerics.)
- Riskiest single relativity: DrivAgeBand 18–20, combined **3.27×** baseline
  (freq 1.83 × sev 1.79).
- Lift chart: decile 10 actual cost **$426.62**/policy-year vs GLM $432.28,
  XGBoost $345.58; decile 1 actual $64.63 vs GLM $56.51, XGBoost $67.88.

The only `[X]` placeholders left in the HTML are the intentional fill-ins in
sections 14–15 (Findings bullets, resume bullet Gini values, LinkedIn draft) —
all computed tables and charts contain real values.

## app.R test

`source("app.R")` builds a `shiny.appobj` cleanly without launching a server.
It reads all four outputs CSVs; base premium $54.16; 8 rating factors
(BonusMalusBand, DensityBand, DrivAgeBand, Region, VehAgeBand, VehBrand,
VehGas, VehPowerBand). No server was launched.

## Issues hit during setup

1. **`/tmp` is a 512 MB tmpfs** — xgboost's compile failed with
   "No space left on device" writing a compiler temp file. Fix: deleted the
   140 MB Quarto .deb from /tmp and set `TMPDIR=/root/build-tmp` (overlay disk,
   6.7 GB free) for all R work.
2. **`fs` needs libuv headers** — configure failed on missing `uv.h`, which
   cascaded to sass → bslib → rmarkdown/shiny/quarto. Fix: `apt-get install
   libuv1-dev`, then the remaining six packages installed cleanly.
3. **Matrix on CRAN needs R ≥ 4.4** — R 4.3.3 here, so the bundled Matrix 1.6.5
   is used instead. Works fine for this project.
4. **Merge mangling (6 Dec)** — merging the fixed .qmd left the load-data
   section duplicated, with an active `raw <- load_data()` that would have
   overwritten the local-CSV assignment. Rewrote that section cleanly;
   `load_data()` is now defined but never called.

## Reinstall + re-render (6 Dec 2026, ~23:50 UTC)

VM was reset since the first install, so R and Quarto were gone. Reinstalled
from scratch: `apt-get install r-base r-base-dev build-essential cmake
libcurl4-openssl-dev libssl-dev libxml2-dev libuv1-dev`, then Quarto CLI 1.11.9
(latest stable, same as before) from the GitHub releases .deb, then the
requirements.R packages (dplyr, tidyr, ggplot2, xgboost, broom, knitr,
rmarkdown, quarto, jsonlite, foreign, shiny) — all verified loadable.
- R 4.3.3 ("Angel Food Cake"), Quarto 1.11.9.
- Same gotchas as the first install, same fixes: TMPDIR=/root/build-tmp
  (overlay disk) so xgboost compiles off the 512 MB /tmp tmpfs; libuv1-dev
  installed so fs/sass/bslib build; bundled Matrix 1.6.5 used (CRAN needs
  R >= 4.4). Quarto .deb was downloaded to /root/build-tmp and deleted after
  install. Package install took ~28 min (mostly xgboost + tidyverse compile).
- Re-render: `quarto render claims_pricing.qmd` — exit 0 in ~86 s.
  claims_pricing.html regenerated (2,715,727 bytes, 23:52 UTC). Sections 14–15
  verified filled in the HTML: "Riskiest group" ×2, "9.46" ×10, "Gini 0.333"
  ×2, and zero "[X]" placeholders anywhere in the HTML. The .qmd was not
  edited; local freMTPL2 CSVs used, load_data() still not called.
- app.R serve test: `shiny::runApp("app.R", port=3838)` — curl returned
  HTTP 200 (10,591 bytes, Shiny content confirmed), then the R process was
  killed and port 3838 confirmed closed.
