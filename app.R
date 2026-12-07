# Rating-table dashboard. Render claims_pricing.qmd first (it writes outputs/*.csv), then in R:  shiny::runApp("app.R")
library(shiny)

rel    <- read.csv("outputs/relativities.csv", stringsAsFactors = FALSE)
base   <- read.csv("outputs/base_premium.csv")$base_premium
lift   <- read.csv("outputs/lift_chart.csv")
models <- read.csv("outputs/model_comparison.csv")
factors <- sort(unique(rel$factor))

ui <- fluidPage(
  titlePanel("Motor Insurance Claims Pricing"),
  p("Frequency (Poisson GLM) x Severity (Gamma GLM) on the freMTPL2 dataset"),
  tabsetPanel(
    tabPanel("Premium calculator",
      br(),
      fluidRow(lapply(factors, function(f) {
        d <- rel[rel$factor == f, ]
        column(3, selectInput(f, f, choices = d$level, selected = d$level[which.min(abs(d$combined_rel - 1))]))
      })),
      hr(),
      h3(textOutput("premium")),
      textOutput("vs_base"),
      br(),
      tableOutput("breakdown")
    ),
    tabPanel("Risk factors",
      br(),
      selectInput("factor", "Rating factor", factors),
      plotOutput("rel_plot")
    ),
    tabPanel("Model performance",
      br(),
      tableOutput("models"),
      plotOutput("lift_plot")
    )
  )
)

server <- function(input, output, session) {
  chosen <- reactive({
    do.call(rbind, lapply(factors, function(f) {
      d <- rel[rel$factor == f & rel$level == input[[f]], ]
      data.frame(Factor = f, Choice = input[[f]], Relativity = round(d$combined_rel, 3))
    }))
  })
  prem <- reactive(base * prod(chosen()$Relativity))

  output$premium  <- renderText(paste0("Expected cost per policy-year: ", format(round(prem()), big.mark = ",")))
  output$vs_base  <- renderText(paste0(round(prem() / base, 2), "x the baseline policy"))
  output$breakdown <- renderTable(chosen())

  output$rel_plot <- renderPlot({
    d <- rel[rel$factor == input$factor, ]
    m <- t(as.matrix(d[, c("freq_rel", "sev_rel", "combined_rel")]))
    barplot(m, beside = TRUE, names.arg = d$level, las = 2, col = c("#3b6ea5", "#e07a1f", "#555555"),
            legend.text = c("Frequency", "Severity", "Combined"), args.legend = list(x = "topright"),
            main = paste("Relativities by", input$factor, "(1 = baseline)"))
    abline(h = 1, lty = 2)
  })

  output$models <- renderTable(models)
  output$lift_plot <- renderPlot({
    m <- t(as.matrix(lift[, c("actual_cost_per_year", "glm_predicted", "xgb_predicted")]))
    barplot(m, beside = TRUE, names.arg = lift$decile, col = c("#999999", "#3b6ea5", "#e07a1f"),
            legend.text = c("Actual", "GLM", "XGBoost"), args.legend = list(x = "topleft"),
            xlab = "Risk decile (1 = safest)", ylab = "Cost per policy-year",
            main = "Lift chart: actual vs predicted")
  })
}

shinyApp(ui, server)
