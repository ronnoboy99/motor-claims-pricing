# Run this once in RStudio before opening the .qmd
install.packages(c(
  "dplyr", "tidyr", "ggplot2",
  "xgboost", "broom", "knitr",
  "rmarkdown", "quarto", "jsonlite",
  "Matrix", "foreign",   # used by the data-loading / xgboost steps
  "shiny"                # needed to run app.R after rendering
))
