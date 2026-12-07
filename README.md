# Motor Insurance Claims Pricing Model

A frequency-severity pricing model built on the freMTPL2 dataset (~678k French policies), written in **R + Quarto**. Renders to a self-contained HTML report with charts, tables, and a full write-up.

![Lift chart](images/lift_chart.png)

## What it does
1. **Cleans** the data, caps outliers, bands numeric variables into rating factors
2. **Frequency model** — Poisson GLM: how often does this driver claim?
3. **Severity model** — Gamma GLM: when they claim, how much does it cost?
4. **Pure premium** = frequency × severity
5. **XGBoost challenger** — does a flexible ML model beat the GLMs?
6. **Evaluates** on a held-out 20% test set (Poisson deviance + Gini)
7. **Exports** relativities, lift chart and predictions for Power BI / Shiny

## Results
| Model | Frequency deviance | Premium Gini |
|---|---|---|
| Poisson × Gamma GLM | 0.2389 | 0.3334 |
| XGBoost | 0.2362 | 0.3342 |

**Key findings**
- Riskiest group: drivers aged 18–20 at 3.27× baseline; BonusMalus is the biggest factor, with the 126–150 band at 9.46×
- Safest group: drivers aged 26–30 at 0.82× baseline (cheapest region, Midi-Pyrénées, at 0.56×)
- XGBoost barely beat the GLM (Gini 0.334 vs 0.333), and the GLM was more accurate on the riskiest drivers (decile 10: $432 predicted vs $427 actual; XGBoost predicted $346)

![Relativities](images/relativities.png)

## How to run

**Option 1 — RStudio (recommended)**
```r
source("requirements.R")        # once
# Open claims_pricing.qmd → click Render
```

**Option 2 — Posit Cloud (browser, no install)**
1. Go to posit.cloud → New Project → Upload zip
2. Run `source("requirements.R")` in Console
3. Open `claims_pricing.qmd` → click Render

**Option 3 — if data download fails**
1. Download CSVs from openml.org/d/41214 and openml.org/d/41215
2. In the Load section, uncomment the two `read.csv` lines and comment out `raw <- load_data()`

**On Posit Cloud free tier (1 GB RAM limit)**  
Uncomment this line in Section 3 to use a 150k-row sample:
```r
# df <- slice_sample(df, n = 150000)
```

## Project structure
```
claims_pricing.qmd   full analysis (open this in RStudio)
requirements.R       one-time package installer
app.R                Shiny rating calculator (run after rendering)
outputs/             CSVs for Power BI
images/              charts used in this README
```
