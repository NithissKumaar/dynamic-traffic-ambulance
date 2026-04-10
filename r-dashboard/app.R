library(shiny)
library(jsonlite)

file_path <- "../python/detections.json"

ui <- fluidPage(
  
  # 🎨 Custom CSS for traffic lights
  tags$head(
    tags$style(HTML("
      .light {
        width: 100px;
        height: 100px;
        border-radius: 50%;
        margin: 10px auto;
        background-color: grey;
      }
      .red { background-color: red !important; }
      .green { background-color: green !important; }
      .container {
        text-align: center;
        padding: 20px;
      }
      .status-text {
        font-size: 24px;
        font-weight: bold;
      }
    "))
  ),
  
  titlePanel("🚦 Smart Ambulance Traffic System"),
  
  div(class="container",
      
      h2("Traffic Signal"),
      
      div(id="red_light", class="light"),
      div(id="green_light", class="light"),
      
      br(),
      div(class="status-text", textOutput("status")),
      
      br(),
      plotOutput("plot")
  )
)

server <- function(input, output, session) {
  
  data <- reactive({
    invalidateLater(2000)
    
    if (!file.exists(file_path)) return(NULL)
    
    lines <- readLines(file_path)
    if (length(lines) == 0) return(NULL)
    
    df <- do.call(rbind, lapply(lines, fromJSON))
    return(df)
  })
  
  # 🚦 STATUS + LIGHT CONTROL
  output$status <- renderText({
    df <- data()
    
    if (is.null(df) || nrow(df) == 0) {
      return("No Data Available")
    }
    
    last <- df[nrow(df), ]
    
    if (last$signal == "GREEN") {
      session$sendCustomMessage("updateLights", "green")
      return("🚨 Ambulance Detected - GREEN SIGNAL")
    } else {
      session$sendCustomMessage("updateLights", "red")
      return("Normal Traffic - RED SIGNAL")
    }
  })
  
  # 📊 GRAPH
  output$plot <- renderPlot({
    df <- data()
    
    if (is.null(df) || nrow(df) == 0) {
      plot.new()
      title("No Data Available")
      return()
    }
    
    counts <- table(df$signal)
    
    barplot(counts,
            col = c("green", "red"),
            main = "Signal Distribution",
            xlab = "Signal",
            ylab = "Count")
  })
  
  # 🔥 JavaScript handler
  session$onSessionEnded(function() {
    stopApp()
  })
}

# 🚀 JS to control lights
jsCode <- "
Shiny.addCustomMessageHandler('updateLights', function(color) {
  document.getElementById('red_light').classList.remove('red');
  document.getElementById('green_light').classList.remove('green');

  if(color === 'green'){
    document.getElementById('green_light').classList.add('green');
  } else {
    document.getElementById('red_light').classList.add('red');
  }
});
"

ui <- tagList(ui, tags$script(HTML(jsCode)))

shinyApp(ui = ui, server = server)