# Chargement des bibliothèques nécessaires
library(shiny)
library(shinydashboard)
library(DT)
library(ggplot2)
library(patchwork)
library(scales)
library(reshape2)
library(corrplot)
library(shinyjs)
library(plotly)
library(dplyr)
library(tidyr)
library(broom)
library(car)

# Vérification des packages manquants
required_packages <- c("shiny", "shinydashboard", "DT", "ggplot2", "patchwork", 
                      "scales", "reshape2", "corrplot", "shinyjs", "plotly", 
                      "dplyr", "tidyr", "broom", "car")

missing_packages <- required_packages[!required_packages %in% installed.packages()[,"Package"]]
if(length(missing_packages) > 0) {
  stop("Packages manquants : ", paste(missing_packages, collapse=", "), 
       "\nVeuillez installer ces packages avec install.packages()")
}

ui <- dashboardPage(
  skin = "purple",
  
  dashboardHeader(title = "📊 DashScope"),
  
  dashboardSidebar(
    sidebarMenu(
      menuItem("🏠 Accueil", tabName = "accueil", icon = icon("home")),
      menuItem("📂 Importation", tabName = "import", icon = icon("upload")),
      menuItem("🧹 Nettoyage", tabName = "nettoyage", icon = icon("broom")),
      menuItem("📈 Visualisation", tabName = "visualisation", icon = icon("chart-bar")),
      menuItem("🔍 Exploration", tabName = "exploration", icon = icon("search")),
      menuItem("🧪 Tests Statistiques", tabName = "tests", icon = icon("flask"))
    )
  ),
  
  dashboardBody(
    useShinyjs(),
    tags$head(
      tags$style(HTML("
        /* Thème sophistiqué avec couleurs claires */
        .skin-purple .main-header .logo {
          background-color: #8E44AD;
        }
        .skin-purple .main-header .navbar {
          background-color: #9B59B6;
        }
        .skin-purple .main-sidebar {
          background-color: #F8F9F9;
        }
        .skin-purple .sidebar a {
          color: #5B2C6F;
        }
        .skin-purple .sidebar-menu>li.active>a {
          background-color: #9B59B6;
          color: white;
        }
        .box {
          border-radius: 8px;
          box-shadow: 0 1px 3px rgba(0,0,0,0.12), 0 1px 2px rgba(0,0,0,0.24);
          transition: all 0.3s ease;
        }
        .box:hover {
          box-shadow: 0 3px 6px rgba(0,0,0,0.16), 0 3px 6px rgba(0,0,0,0.23);
        }
        .box-header {
          border-top-left-radius: 8px;
          border-top-right-radius: 8px;
        }
        .box-primary>.box-header {
          background-color: #9B59B6;
          color: white;
        }
        .box-info>.box-header {
          background-color: #5499C7;
          color: white;
        }
        .recommendation-card {
          margin-bottom: 10px;
          padding: 15px;
          border-radius: 8px;
          box-shadow: 0 2px 4px rgba(0,0,0,0.1);
          background-color: white;
          border-left: 5px solid #9B59B6;
          transition: all 0.3s ease;
        }
        .recommendation-card:hover {
          transform: translateY(-2px);
          box-shadow: 0 4px 8px rgba(0,0,0,0.15);
        }
        .btn-primary {
          background-color: #9B59B6;
          border-color: #8E44AD;
        }
        .btn-primary:hover {
          background-color: #8E44AD;
        }
        table.dataTable thead th {
          background-color: #F4ECF7;
          color: #4A235A;
        }
        .well {
          background-color: #F8F9F9;
          border-color: #E5E7E9;
          border-radius: 8px;
        }
      "))
    ),
    tabItems(
      # ACCUEIL
      tabItem(tabName = "accueil",
              fluidRow(
                box(
                  title = "Bienvenue !", width = 12, status = "primary", solidHeader = TRUE,
                  align = "center",
                  tags$h4("Eya Bouhmida"),
                  tags$p("Étudiante en cycle ingénieur à l'ESSAI, Tunisie."),
                  tags$p("Cette application facilite l'importation, le nettoyage, l'exploration et la visualisation des données."),
                  tags$div(
                    style = "margin-top: 30px; text-align: center;",
                    icon("chart-line", "fa-4x", style = "color: #9B59B6;"),
                    icon("table", "fa-4x", style = "color: #2ECC71; margin-left: 30px;"),
                    icon("search", "fa-4x", style = "color: #2ECC71; margin-left: 30px;")
                  ),
                  tags$div(
                    style = "margin-top: 20px; color: #666; font-style: italic;",
                    "Analyse • Visualisation • Exploration"
                  )
                )
              )
      ),
      
      # IMPORTATION
      tabItem(tabName = "import",
              fluidRow(
                box(title = "Charger un fichier", width = 4, status = "primary", solidHeader = TRUE,
                    fileInput("file", "Choisir un fichier", accept = c(".csv")),
                    actionButton("load_data", "Charger les données", icon = icon("play"), 
                               class = "btn-primary", style = "width: 100%;")
                ),
                box(title = "Aperçu des données", width = 8, status = "info", solidHeader = TRUE,
                    DTOutput("data_summary")
                )
              )
      ),
      
      # NETTOYAGE
      tabItem(tabName = "nettoyage",
              fluidRow(
                box(title = "Données manquantes", width = 12, status = "primary", solidHeader = TRUE,
                    style = "background-color: #f8f9fa;",
                    uiOutput("missing_table"),
                    htmlOutput("cleaning_recommendation")
                ),
                box(title = "Options de nettoyage", width = 4, status = "primary", solidHeader = TRUE,
                    style = "background-color: #f8f9fa;",
                    selectInput("clean_col", "Choisir une colonne", choices = NULL),
                    radioButtons("clean_method", "Méthode de nettoyage",
                                 choices = c("Suppression" = "drop",
                                             "Remplacement par la médiane" = "median",
                                             "Remplacement par la moyenne" = "mean",
                                             "Remplacement par le mode" = "mode")),
                    actionButton("apply_cleaning", "Appliquer", icon = icon("broom"), 
                                class = "btn-primary", style = "width: 100%;")
                ),
                box(title = "Données nettoyées", width = 8, status = "info", solidHeader = TRUE,
                    DTOutput("cleaned_data")
                )
              )
      ),
      
      # VISUALISATION
      tabItem(tabName = "visualisation",
              fluidRow(
                box(title = "Sélection des variables", width = 4, status = "primary", solidHeader = TRUE,
                    selectInput("var_x", "Variable X", choices = NULL),
                    selectInput("var_y", "Variable Y (optionnelle)", choices = NULL, selected = NULL),
                    uiOutput("variable_types_info"),
                    
                    sliderInput("max_categories", "Nombre max de catégories à afficher:",
                                min = 5, max = 50, value = 15),
                    
                    conditionalPanel(
                      condition = "output.show_hist_controls === true",
                      sliderInput("bin_width", "Largeur des barres (histogrammes):",
                                  min = 1, max = 20, value = 10)
                    ),
                    conditionalPanel(
                      condition = "output.show_bar_controls === true",
                      checkboxInput("show_counts", "Afficher les comptes sur les barres", value = TRUE),
                      checkboxInput("order_by_freq", "Trier par fréquence", value = TRUE)
                    ),
                    conditionalPanel(
                      condition = "output.show_scatter_controls === true",
                      sliderInput("point_size", "Taille des points:",
                                  min = 1, max = 10, value = 3),
                      sliderInput("point_alpha", "Transparence des points:",
                                  min = 0.1, max = 1, value = 0.6)
                    ),
                    selectInput("plot_theme", "Thème du graphique:",
                                choices = c("Classique" = "classic",
                                            "Minimal" = "minimal",
                                            "Sombre" = "dark",
                                            "Ligne bleue" = "blue"))
                ),
                box(title = "Visualisations", width = 8, status = "primary", solidHeader = TRUE,
                    uiOutput("plots_explanation"),
                    
                    conditionalPanel(
                      condition = "output.show_qual_plots === true",
                      box(title = "Graphiques qualitatifs", width = 12, status = "info",
                          plotOutput("bar_plot", height = "400px"),
                          plotOutput("pie_plot", height = "400px")
                      )
                    ),
                    
                    conditionalPanel(
                      condition = "output.show_quant_plots === true",
                      box(title = "Graphiques quantitatifs", width = 12, status = "info",
                          plotOutput("hist_plot", height = "400px"),
                          plotOutput("box_plot", height = "400px"),
                          plotOutput("density_plot", height = "400px")
                      )
                    ),
                    
                    conditionalPanel(
                      condition = "input.var_y && input.var_y !== ''",
                      box(title = "Graphiques combinés", width = 12, status = "info",
                          plotOutput("scatter_plot", height = "400px"),
                          plotOutput("violin_plot", height = "400px")
                      )
                    )
                )
              )
      ),
      
      # EXPLORATION
      tabItem(tabName = "exploration",
              fluidRow(
                box(title = "Statistiques Résumées", width = 12, status = "info", solidHeader = TRUE,
                    div(style = "overflow-x: auto;",
                        tableOutput("summary_table")
                    ),
                    br(),
                    HTML("<div class='recommendation-card'>
                         <h4>📊 Guide de lecture des statistiques</h4>
                         <ul>
                           <li><strong>Min :</strong> La plus petite valeur observée</li>
                           <li><strong>1er Qu. :</strong> 25% des données sont inférieures à cette valeur</li>
                           <li><strong>Médiane :</strong> La valeur qui sépare les données en deux groupes égaux</li>
                           <li><strong>Moyenne :</strong> La moyenne arithmétique des valeurs</li>
                           <li><strong>3ème Qu. :</strong> 75% des données sont inférieures à cette valeur</li>
                           <li><strong>Max :</strong> La plus grande valeur observée</li>
                         </ul>
                         </div>")
                ),
                box(title = "Corrélations entre variables", width = 12, status = "info", solidHeader = TRUE,
                    plotlyOutput("correlation_plot", height = "500px"),
                    br(),
                    HTML("<div class='recommendation-card'>
                         <h4>🎯 Comment interpréter ce graphique ?</h4>
                         <ul>
                           <li><strong>Points :</strong> Chaque point représente une paire de variables</li>
                           <li><strong>Taille :</strong> Plus le cercle est grand, plus la corrélation est forte</li>
                           <li><strong>Couleur :</strong> Bleu = corrélation positive, Rouge = corrélation négative</li>
                         </ul>
                         <p><em>👉 Survolez les points pour voir les détails !</em></p>
                         </div>")
                ),
                box(title = "Régression Linéaire", width = 12, status = "info", solidHeader = TRUE,
                    fluidRow(
                      column(4,
                            selectInput("reg_y", "Variable à prédire (Y)", choices = NULL),
                            selectInput("reg_x", "Variable explicative (X)", choices = NULL),
                            actionButton("run_regression", "Analyser la régression", 
                                       icon = icon("calculator"), 
                                       class = "btn-primary", 
                                       style = "width: 100%;")
                      ),
                      column(8,
                            plotlyOutput("regression_plot", height = "400px")
                      )
                    ),
                    br(),
                    htmlOutput("regression_results"),
                    HTML("<div class='recommendation-card'>
                         <h4>📈 Guide d'interprétation</h4>
                         <ul>
                           <li><strong>Points :</strong> Données observées</li>
                           <li><strong>Ligne bleue :</strong> Droite de régression</li>
                           <li><strong>Zone grise :</strong> Intervalle de confiance</li>
                           <li><strong>R² :</strong> Qualité de l'ajustement (0 à 1)</li>
                           <li><strong>Équation :</strong> Y = a + bX (où b est la pente)</li>
                         </ul>
                         </div>")
                )
              )
      ),
      
      # TESTS STATISTIQUES
      tabItem(tabName = "tests",
              fluidRow(
                box(title = "Paramètres du test", width = 4, status = "primary", solidHeader = TRUE,
                    selectInput("test_type", "Type de test",
                                choices = c("Test t (comparaison de moyennes)" = "t.test",
                                            "Test du chi² (indépendance)" = "chi2",
                                            "ANOVA" = "anova",
                                            "Test de Wilcoxon" = "wilcox")),
                    
                    uiOutput("test_var_ui"),
                    
                    conditionalPanel(
                      condition = "input.test_type === 't.test' || input.test_type === 'wilcox'",
                      checkboxInput("paired_test", "Test apparié", value = FALSE)
                    ),
                    
                    conditionalPanel(
                      condition = "input.test_type === 't.test'",
                      radioButtons("var_equal", "Variance:",
                                   choices = c("Égales" = "TRUE",
                                               "Inégales" = "FALSE"),
                                   selected = "FALSE")
                    ),
                    
                    actionButton("run_test", "Effectuer le test", icon = icon("check"),
                               class = "btn-primary", style = "width: 100%; margin-top: 10px;")
                ),
                
                box(title = "Résultat du test", width = 8, status = "info", solidHeader = TRUE,
                    verbatimTextOutput("test_result"),
                    htmlOutput("test_interpretation")
                )
              )
      )
    )
  )
)

server <- function(input, output, session) {
  data <- reactiveVal()
  cleaned <- reactiveVal()
  
  # Déplacer ici toutes les définitions d'output
  output$correlation_interpretation <- renderUI({
    req(cleaned())
    df <- cleaned()
    
    num_cols <- sapply(df, is.numeric)
    if(sum(num_cols) < 2) {
      return(HTML("<div class='alert alert-info'>Pas assez de variables numériques pour l'analyse.</div>"))
    }
    
    num_data <- df[, num_cols]
    corr <- cor(num_data, use = "pairwise.complete.obs")
    
    # Créer un vecteur de toutes les corrélations (sauf diagonale)
    cors <- c()
    var1_names <- c()
    var2_names <- c()
    
    for(i in 1:(ncol(num_data)-1)) {
      for(j in (i+1):ncol(num_data)) {
        cors <- c(cors, corr[i,j])
        var1_names <- c(var1_names, colnames(num_data)[i])
        var2_names <- c(var2_names, colnames(num_data)[j])
      }
    }
    
    # Trier par valeur absolue
    ord <- order(abs(cors), decreasing = TRUE)
    cors <- cors[ord]
    var1_names <- var1_names[ord]
    var2_names <- var2_names[ord]
    
    # Créer le HTML
    html <- "<div class='recommendation-card'><h4>Principales corrélations :</h4>"
    
    for(i in 1:min(5, length(cors))) {
      force <- if(abs(cors[i]) > 0.7) "forte"
               else if(abs(cors[i]) > 0.5) "modérée"
               else if(abs(cors[i]) > 0.3) "faible"
               else "très faible"
      
      direction <- if(cors[i] > 0) "positive" else "négative"
      
      html <- paste0(html,
        sprintf("<div style='margin: 5px; padding: 5px; border-left: 3px solid %s'>",
                if(abs(cors[i]) > 0.5) "green" else "orange"),
        sprintf("<strong>%s</strong> et <strong>%s</strong>: ", 
                var1_names[i], var2_names[i]),
        sprintf("corrélation %s %s (%.2f)</div>",
                direction, force, cors[i])
      )
    }
    
    html <- paste0(html, "</div>")
    HTML(html)
  })
  
  output$correlation_plot <- renderPlotly({
    req(cleaned())
    df <- cleaned()
    
    # Sélectionner uniquement les variables numériques
    num_data <- df[, sapply(df, is.numeric), drop = FALSE]
    
    if (ncol(num_data) < 2) {
      return(plot_ly() %>% 
        add_annotations(
          text = "Pas assez de variables numériques",
          showarrow = FALSE
        ))
    }
    
    # Calculer la matrice de corrélation
    cor_mat <- cor(num_data, use = "pairwise.complete.obs")
    melted_cor <- reshape2::melt(cor_mat)
    
    # Créer le graphique interactif
    plot_ly() %>%
      add_trace(
        type = "heatmap",
        x = melted_cor$Var1,
        y = melted_cor$Var2,
        z = melted_cor$value,
        colorscale = list(
          c(0, "red"),
          c(0.5, "white"),
          c(1, "blue")
        ),
        text = ~sprintf(
          "Variables: %s et %s<br>Corrélation: %.2f",
          melted_cor$Var1, melted_cor$Var2, melted_cor$value
        ),
        hoverinfo = "text"
      ) %>%
      layout(
        title = "Matrice de Corrélation",
        xaxis = list(title = "", tickangle = 45),
        yaxis = list(title = ""),
        width = 800,
        height = 600
      ) %>%
      config(displayModeBar = FALSE)
  })
  
  # Effet de chargement
  observeEvent(input$load_data, {
    req(input$file)
    
    # Animation de chargement
    shinyjs::html("data_summary", "<div style='text-align:center; padding:30px;'><i class='fa fa-spinner fa-spin' style='font-size:48px;color:#3c8dbc'></i><p>Chargement des données...</p></div>")
    
    tryCatch({
      df <- read.csv(input$file$datapath, stringsAsFactors = FALSE)
      data(df)
      cleaned(df)
      
      updateSelectInput(session, "clean_col", choices = names(df))
      updateSelectInput(session, "var_x", choices = names(df))
      updateSelectInput(session, "var_y", choices = c("", names(df)))
      updateSelectInput(session, "test_var1", choices = names(df))
      updateSelectInput(session, "test_var2", choices = names(df))
      
      # Mise à jour des sélecteurs de régression
      numeric_cols <- names(df)[sapply(df, is.numeric)]
      updateSelectInput(session, "reg_y", choices = numeric_cols)
      updateSelectInput(session, "reg_x", choices = numeric_cols)
      
      shinyjs::runjs("$('#data_summary').hide().fadeIn(500);")
      showNotification("Données chargées avec succès !", type = "message")
    }, error = function(e) {
      showNotification(paste("Erreur lors du chargement des données :", e$message), type = "error")
    })
  })
  
  output$data_summary <- DT::renderDT({
    req(data())
    DT::datatable(
      head(data(), 10),
      options = list(
        scrollX = TRUE,
        autoWidth = TRUE,
        columnDefs = list(list(width = "100px", targets = "_all")),
        dom = 'Bfrtip',
        buttons = c('copy', 'csv', 'excel')
      ),
      rownames = FALSE
    )
  })
  
  output$missing_table <- renderUI({
    req(data())
    df <- data()
    missing_counts <- colSums(is.na(df))
    total_rows <- nrow(df)
    missing_percent <- round(missing_counts / total_rows * 100, 1)
    
    # Filtrer pour n'inclure que les colonnes avec valeurs manquantes
    missing_cols <- names(missing_counts[missing_counts > 0])
    
    if(length(missing_cols) == 0) {
      return(HTML("<div class='alert alert-success' style='margin-top: 15px;'><i class='fa fa-check'></i> Aucune valeur manquante détectée dans les données !</div>"))
    }
    
    missing_data <- data.frame(
      Colonne = missing_cols,
      Valeurs_manquantes = missing_counts[missing_cols],
      Pourcentage = paste0(missing_percent[missing_cols], "%"),
      stringsAsFactors = FALSE
    )
    
    # Créer le tableau HTML avec une mise en forme moderne
    HTML(paste0(
      "<div style='margin: 15px 0; overflow-x: auto;'>",
      "<table class='table table-striped table-bordered' style='width:100%; background-color:white; border-radius:4px;'>",
      "<thead style='background-color:#3c8dbc; color:white;'>",
      "<tr>",
      "<th style='text-align:left; padding:10px;'>Colonne</th>",
      "<th style='text-align:center; padding:10px;'>Valeurs manquantes</th>",
      "<th style='text-align:center; padding:10px;'>Pourcentage</th>",
      "</tr>",
      "</thead>",
      "<tbody>",
      paste(sapply(1:nrow(missing_data), function(i) {
        row <- missing_data[i,]
        level_class <- if(missing_percent[row$Colonne] > 30) {
          "danger" 
        } else if(missing_percent[row$Colonne] > 10) {
          "warning"
        } else {
          "default"
        }
        
        percent_style <- if(missing_percent[row$Colonne] > 30) {
          "color:red;font-weight:bold" 
        } else if(missing_percent[row$Colonne] > 10) {
          "color:#3498db"
        } else {
          "color:#3c8dbc"
        }
        
        paste0(
          "<tr class='", level_class, "'>",
          "<td style='text-align:left; padding:10px;'><strong>", row$Colonne, "</strong></td>",
          "<td style='text-align:center; padding:10px;'>", row$Valeurs_manquantes, "</td>",
          "<td style='text-align:center; padding:10px; ", percent_style, "'>", row$Pourcentage, "</td>",
          "</tr>"
        )
      }), collapse = ""),
      "</tbody>",
      "</table>",
      "</div>"
    ))
  })
  
  output$cleaning_recommendation <- renderUI({
    req(data())
    df <- data()
    missing_counts <- colSums(is.na(df))
    total_rows <- nrow(df)
    
    recommendations <- lapply(names(df), function(col) {
      na_count <- missing_counts[col]
      if (na_count == 0) return(NULL)
      
      col_data <- df[[col]]
      na_percent <- round(na_count / total_rows * 100, 1)
      
      icon <- if (na_percent > 30) {
        "<i class='fa fa-exclamation-triangle' style='color:red'></i>"
      } else if (is.numeric(col_data)) {
        if (all(is.na(col_data))) {
          "<i class='fa fa-exclamation-circle' style='color:#3498db'></i>"
        } else {
          skew <- abs(mean(col_data, na.rm = TRUE) - median(col_data, na.rm = TRUE))
          sd_val <- sd(col_data, na.rm = TRUE)
          if (is.na(sd_val) || sd_val == 0) {
            "<i class='fa fa-chart-bar' style='color:#3c8dbc'></i>"
          } else if (skew > 2 * sd_val) {
            "<i class='fa fa-chart-bar' style='color:#3c8dbc'></i>"
          } else {
            "<i class='fa fa-chart-line' style='color:#3c8dbc'></i>"
          }
        }
      } else {
        if (all(is.na(col_data))) {
          "<i class='fa fa-exclamation-circle' style='color:#3498db'></i>"
        } else {
          "<i class='fa fa-tag' style='color:#3c8dbc'></i>"
        }
      }
      
      recommendation <- if (na_percent > 30) {
        paste0("<strong>", col, "</strong>: ", na_count, " NA (", na_percent, "%) - <span style='color:#e74c3c'>Supprimer la colonne</span>")
      } else if (is.numeric(col_data)) {
        if (all(is.na(col_data))) {
          paste0("<strong>", col, "</strong>: Toutes les valeurs sont NA - <span style='color:#e74c3c'>Supprimer la colonne</span>")
        } else {
          skew <- abs(mean(col_data, na.rm = TRUE) - median(col_data, na.rm = TRUE))
          sd_val <- sd(col_data, na.rm = TRUE)
          if (is.na(sd_val) || sd_val == 0) {
            paste0("<strong>", col, "</strong>: ", na_count, " NA - <span style='color:#3498db'>Remplacer par la médiane (", 
                   sprintf("%.2f", median(col_data, na.rm = TRUE)), ")</span>")
          } else if (skew > 2 * sd_val) {
            paste0("<strong>", col, "</strong>: ", na_count, " NA - <span style='color:#3498db'>Remplacer par la médiane (", 
                   sprintf("%.2f", median(col_data, na.rm = TRUE)), ")</span>")
          } else {
            paste0("<strong>", col, "</strong>: ", na_count, " NA - <span style='color:#2ecc71'>Remplacer par la moyenne (", 
                   sprintf("%.2f", mean(col_data, na.rm = TRUE)), ")</span>")
          }
        }
      } else {
        if (all(is.na(col_data))) {
          paste0("<strong>", col, "</strong>: Toutes les valeurs sont NA - <span style='color:#e74c3c'>Supprimer la colonne</span>")
        } else {
          mode_val <- names(sort(table(col_data), decreasing = TRUE))[1]
          paste0("<strong>", col, "</strong>: ", na_count, " NA - <span style='color:#3498db'>Remplacer par le mode ('", mode_val, "')</span>")
        }
      }
      
      HTML(paste0(
        "<div class='recommendation-card'>",
        "<div style='display: flex; align-items: center;'>",
        "<div style='margin-right: 15px; font-size: 24px;'>", icon, "</div>",
        "<div>", recommendation, "</div>",
        "</div>",
        "</div>"
      ))
    })
    
    if(length(Filter(Negate(is.null), recommendations)) == 0) {
      return(HTML("<div class='alert alert-success' style='margin-top: 15px;'><i class='fa fa-check'></i> Aucune recommandation nécessaire, les données sont complètes!</div>"))
    }
    
    HTML(paste0(
      "<h4 style='margin-top: 20px; color: #3c8dbc;'><i class='fa fa-lightbulb'></i> Recommandations pour le nettoyage</h4>",
      do.call(paste, Filter(Negate(is.null), recommendations))
    ))
  })
  
  # Animation lors du nettoyage
  observeEvent(input$apply_cleaning, {
    req(data(), input$clean_col, input$clean_method)
    df <- cleaned()
    col <- input$clean_col
    col_data <- df[[col]]
    
    # Animation de chargement
    shinyjs::html("cleaned_data", "<div style='text-align:center; padding:30px;'><i class='fa fa-spinner fa-spin' style='font-size:48px;color:#3c8dbc'></i><p>Nettoyage en cours...</p></div>")
    
    tryCatch({
      if (input$clean_method == "drop") {
        df <- df[!is.na(col_data), ]
      } else if (input$clean_method == "median") {
        if (!is.numeric(col_data)) stop("La colonne doit être numérique pour la médiane.")
        if (all(is.na(col_data))) stop("Toutes les valeurs sont NA.")
        df[[col]][is.na(col_data)] <- median(col_data, na.rm = TRUE)
      } else if (input$clean_method == "mean") {
        if (!is.numeric(col_data)) stop("La colonne doit être numérique pour la moyenne.")
        if (all(is.na(col_data))) stop("Toutes les valeurs sont NA.")
        df[[col]][is.na(col_data)] <- mean(col_data, na.rm = TRUE)
      } else if (input$clean_method == "mode") {
        if (all(is.na(col_data))) stop("Toutes les valeurs sont NA.")
        mode_val <- names(sort(table(col_data), decreasing = TRUE))[1]
        df[[col]][is.na(col_data)] <- mode_val
      }
      
      cleaned(df)
      shinyjs::runjs("$('#cleaned_data').hide().fadeIn(500);")
      showNotification("Nettoyage appliqué avec succès !", type = "message")
    }, error = function(e) {
      showNotification(paste("Erreur lors du nettoyage :", e$message), type = "error")
    })
  })
  
  output$cleaned_data <- DT::renderDT({
    req(cleaned())
    df <- cleaned()
    numeric_cols <- sapply(df, is.numeric)
    df[numeric_cols] <- lapply(df[numeric_cols], function(x) if (is.numeric(x)) round(x, 2) else x)
    
    DT::datatable(
      df,
      options = list(
        scrollX = TRUE,
        pageLength = 10,
        dom = 'Bfrtip',
        buttons = c('copy', 'csv', 'excel')
      ),
      rownames = FALSE
    )
  })
  
  apply_theme <- function(plot) {
    theme <- switch(input$plot_theme,
                    "classic" = theme_classic(),
                    "minimal" = theme_minimal(),
                    "dark" = theme_dark(),
                    "blue" = theme_bw() + 
                      theme(panel.grid.major = element_line(color = "lightblue"),
                            panel.grid.minor = element_line(color = "lightblue")),
                    theme_classic())
    
    plot + theme
  }
  
  too_many_categories <- function(var) {
    req(cleaned(), var)
    df <- cleaned()
    length(unique(na.omit(df[[var]]))) > input$max_categories
  }
  
  output$show_hist_controls <- reactive({
    req(cleaned(), input$var_x)
    df <- cleaned()
    is.numeric(df[[input$var_x]]) || 
      (!is.null(input$var_y) && input$var_y != "" && is.numeric(df[[input$var_y]]))
  })
  
  output$show_bar_controls <- reactive({
    req(cleaned(), input$var_x)
    df <- cleaned()
    !is.numeric(df[[input$var_x]]) || 
      (!is.null(input$var_y) && input$var_y != "" && !is.numeric(df[[input$var_y]]))
  })
  
  output$show_scatter_controls <- reactive({
    req(cleaned(), input$var_x, input$var_y)
    df <- cleaned()
    input$var_y != "" && is.numeric(df[[input$var_x]]) && is.numeric(df[[input$var_y]])
  })
  
  output$show_qual_plots <- reactive({
    req(cleaned(), input$var_x)
    df <- cleaned()
    !is.numeric(df[[input$var_x]]) || 
      (!is.null(input$var_y) && input$var_y != "" && !is.numeric(df[[input$var_y]]))
  })
  
  output$show_quant_plots <- reactive({
    req(cleaned(), input$var_x)
    df <- cleaned()
    is.numeric(df[[input$var_x]]) || 
      (!is.null(input$var_y) && input$var_y != "" && is.numeric(df[[input$var_y]]))
  })
  
  outputOptions(output, "show_hist_controls", suspendWhenHidden = FALSE)
  outputOptions(output, "show_bar_controls", suspendWhenHidden = FALSE)
  outputOptions(output, "show_scatter_controls", suspendWhenHidden = FALSE)
  outputOptions(output, "show_qual_plots", suspendWhenHidden = FALSE)
  outputOptions(output, "show_quant_plots", suspendWhenHidden = FALSE)
  
  output$variable_types_info <- renderUI({
    req(cleaned(), input$var_x)
    df <- cleaned()
    x_type <- ifelse(is.numeric(df[[input$var_x]]), "quantitative", "qualitative")
    
    # Déterminer le type de y s'il existe
    y_type <- NULL
    if (!is.null(input$var_y) && input$var_y != "") {
      y_type <- ifelse(is.numeric(df[[input$var_y]]), "quantitative", "qualitative")
    }
    
    # Créer les informations sur X
    x_info <- paste0("- <strong>", input$var_x, "</strong>: ", x_type)
    if (is.numeric(df[[input$var_x]])) {
      is_continuous <- length(unique(na.omit(df[[input$var_x]]))) > 10
      x_info <- paste0(x_info, ifelse(is_continuous, " continue", " discrète"))
    }
    
    # Créer les informations sur Y si nécessaire
    y_info <- ""
    if (!is.null(y_type)) {
      y_info <- paste0("<br>- <strong>", input$var_y, "</strong>: ", y_type)
      if (is.numeric(df[[input$var_y]])) {
        is_continuous <- length(unique(na.omit(df[[input$var_y]]))) > 10
        y_info <- paste0(y_info, ifelse(is_continuous, " continue", " discrète"))
      }
    }
    
    # Assembler le HTML
    html_content <- paste0(
      "<div style='margin-top:20px; padding:10px; background-color:#f8f9fa; border-radius:5px;'>",
      "<strong>Types des variables:</strong><br>",
      x_info,
      y_info,
      "</div>"
    )
    
    HTML(html_content)
  })
  
  output$plots_explanation <- renderUI({
    req(cleaned(), input$var_x)
    df <- cleaned()
    x_num <- is.numeric(df[[input$var_x]])
    y_num <- if (!is.null(input$var_y) && input$var_y != "") is.numeric(df[[input$var_y]]) else NULL
    
    if (is.null(y_num)) {
      if (x_num) {
        HTML(paste(
          "<h4>Variable quantitative:</h4>",
          "<ul>",
          "<li><strong>Histogramme:</strong> Montre la distribution des valeurs.</li>",
          "<li><strong>Boxplot:</strong> Résume les statistiques (médiane, quartiles, outliers).</li>",
          "<li><strong>Densité:</strong> Représente une distribution lissée.</li>",
          "</ul>"
        ))
      } else {
        HTML(paste(
          "<h4>Variable qualitative:</h4>",
          "<ul>",
          "<li><strong>Diagramme en barres:</strong> Affiche l'effectif par catégorie.</li>",
          "<li><strong>Diagramme en secteurs:</strong> Montre les proportions (si peu de catégories).</li>",
          "</ul>"
        ))
      }
    } else {
      if (x_num && y_num) {
        HTML(paste(
          "<h4>Deux variables quantitatives:</h4>",
          "<ul>",
          "<li><strong>Nuage de points:</strong> Visualise la relation entre les variables.</li>",
          "<li><strong>Ligne de régression:</strong> Montre la tendance linéaire.</li>",
          "</ul>"
        ))
      } else if (x_num || y_num) {
        qual_var <- ifelse(x_num, input$var_y, input$var_x)
        quant_var <- ifelse(x_num, input$var_x, input$var_y)
        
        HTML(paste(
          "<h4>Variable quantitative et qualitative:</h4>",
          "<ul>",
          "<li><strong>Violin plot:</strong> Montre la distribution de ", quant_var, " par catégorie de ", qual_var, ".</li>",
          "<li><strong>Boxplot:</strong> Compare les distributions par catégorie.</li>",
          "</ul>"
        ))
      } else {
        HTML(paste(
          "<h4>Deux variables qualitatives:</h4>",
          "<ul>",
          "<li><strong>Diagramme en barres groupées:</strong> Compare les effectifs des catégories.</li>",
          "</ul>"
        ))
      }
    }
  })
  
  output$bar_plot <- renderPlot({
    req(cleaned(), input$var_x)
    df <- cleaned()
    
    var <- if (!is.numeric(df[[input$var_x]])) {
      input$var_x
    } else if (!is.null(input$var_y) && input$var_y != "" && !is.numeric(df[[input$var_y]])) {
      input$var_y
    } else {
      return(NULL)
    }
    
    plot_data <- as.data.frame(table(na.omit(df[[var]])))
    if (nrow(plot_data) == 0) return(NULL)
    colnames(plot_data) <- c("category", "count")
    
    if (input$order_by_freq) {
      plot_data <- plot_data[order(-plot_data$count), ]
    }
    
    if (nrow(plot_data) > input$max_categories) {
      plot_data <- plot_data[1:input$max_categories, ]
    }
    
    p <- ggplot(plot_data, aes(x = if (input$order_by_freq) reorder(category, -count) else category, 
                               y = count)) +
      geom_bar(stat = "identity", fill = "#3498DB") +
      labs(title = paste("Diagramme en barres de", var),
           x = var, y = "Effectif")
    
    if (input$show_counts) {
      p <- p + geom_text(aes(label = count), vjust = -0.5)
    }
    
    if (too_many_categories(var)) {
      p <- p + theme(axis.text.x = element_text(angle = 45, hjust = 1))
    }
    
    apply_theme(p)
  })
  
  output$pie_plot <- renderPlot({
    req(cleaned(), input$var_x)
    df <- cleaned()
    
    var <- if (!is.numeric(df[[input$var_x]])) {
      input$var_x
    } else if (!is.null(input$var_y) && input$var_y != "" && !is.numeric(df[[input$var_y]])) {
      input$var_y
    } else {
      return(NULL)
    }
    
    if (too_many_categories(var)) {
      return(ggplot() + 
               annotate("text", x = 0.5, y = 0.5, 
                        label = "Trop de catégories pour un diagramme en secteurs",
                        size = 6) + 
               theme_void())
    }
    
    plot_data <- as.data.frame(table(na.omit(df[[var]])))
    if (nrow(plot_data) == 0) return(NULL)
    colnames(plot_data) <- c("category", "count")
    
    if (input$order_by_freq) {
      plot_data <- plot_data[order(-plot_data$count), ]
    }
    
    if (nrow(plot_data) > input$max_categories) {
      plot_data <- plot_data[1:input$max_categories, ]
    }
    
    p <- ggplot(plot_data, aes(x = "", y = count, fill = category)) +
      geom_bar(stat = "identity", width = 1) +
      coord_polar(theta = "y") +
      labs(title = paste("Diagramme en secteurs de", var),
           fill = var) +
      theme_void() +
      theme(legend.position = "right")
    
    apply_theme(p)
  })
  
  output$hist_plot <- renderPlot({
    req(cleaned(), input$var_x)
    df <- cleaned()
    
    var <- if (is.numeric(df[[input$var_x]])) {
      input$var_x
    } else if (!is.null(input$var_y) && input$var_y != "" && is.numeric(df[[input$var_y]])) {
      input$var_y
    } else {
      return(NULL)
    }
    
    p <- ggplot(na.omit(df), aes_string(x = var)) +
      geom_histogram(binwidth = input$bin_width, fill = "#3498DB", color = "white") +
      labs(title = paste("Histogramme de", var),
           x = var, y = "Fréquence")
    
    apply_theme(p)
  })
  
  output$box_plot <- renderPlot({
    req(cleaned(), input$var_x)
    df <- cleaned()
    
    var <- if (is.numeric(df[[input$var_x]])) {
      input$var_x
    } else if (!is.null(input$var_y) && input$var_y != "" && is.numeric(df[[input$var_y]])) {
      input$var_y
    } else {
      return(NULL)
    }
    
    p <- ggplot(na.omit(df), aes_string(y = var)) +
      geom_boxplot(fill = "#3498DB") +
      labs(title = paste("Boxplot de", var),
           y = var)
    
    apply_theme(p)
  })
  
  output$density_plot <- renderPlot({
    req(cleaned(), input$var_x)
    df <- cleaned()
    
    var <- if (is.numeric(df[[input$var_x]])) {
      input$var_x
    } else if (!is.null(input$var_y) && input$var_y != "" && is.numeric(df[[input$var_y]])) {
      input$var_y
    } else {
      return(NULL)
    }
    
    p <- ggplot(na.omit(df), aes_string(x = var)) +
      geom_density(fill = "#3498DB", alpha = 0.6) +
      labs(title = paste("Densité de", var),
           x = var, y = "Densité")
    
    apply_theme(p)
  })
  
  output$scatter_plot <- renderPlot({
    req(cleaned(), input$var_x, input$var_y)
    df <- cleaned()
    
    if (input$var_y == "" || !is.numeric(df[[input$var_x]]) || !is.numeric(df[[input$var_y]])) {
      return(NULL)
    }
    
    p <- ggplot(na.omit(df), aes_string(x = input$var_x, y = input$var_y)) +
      geom_point(size = input$point_size, alpha = input$point_alpha, color = "#3498DB") +
      geom_smooth(method = "lm", color = "#3498DB") +
      labs(title = paste("Relation entre", input$var_x, "et", input$var_y))
    
    apply_theme(p)
  })
  
  output$violin_plot <- renderPlot({
    req(cleaned(), input$var_x, input$var_y)
    df <- cleaned()
    
    if (input$var_y == "") return(NULL)
    
    if ((is.numeric(df[[input$var_x]]) && !is.numeric(df[[input$var_y]])) || 
        (!is.numeric(df[[input$var_x]]) && is.numeric(df[[input$var_y]]))) {
      qual_var <- ifelse(is.numeric(df[[input$var_x]]), input$var_y, input$var_x)
      quant_var <- ifelse(is.numeric(df[[input$var_x]]), input$var_x, input$var_y)
      
      plot_data <- na.omit(df)
      categories <- unique(plot_data[[qual_var]])
      if (length(categories) > input$max_categories) {
        keep_categories <- names(sort(table(plot_data[[qual_var]]), decreasing = TRUE))[1:input$max_categories]
        plot_data <- plot_data[plot_data[[qual_var]] %in% keep_categories, ]
      }
      
      p <- ggplot(plot_data, aes_string(x = qual_var, y = quant_var)) +
        geom_violin(fill = "#3498DB", alpha = 0.6) +
        labs(title = paste("Distribution de", quant_var, "par", qual_var))
      
      if (length(categories) > 5) {
        p <- p + theme(axis.text.x = element_text(angle = 45, hjust = 1))
      }
      
      apply_theme(p)
    }
  })
  
  output$summary_table <- renderTable({
    req(cleaned())
    df <- cleaned()
    # Créer un résumé statistique pour chaque variable numérique
    num_vars <- sapply(df, is.numeric)
    if(sum(num_vars) > 0) {
      num_summary <- do.call(cbind, lapply(df[num_vars], function(x) {
        c(Minimum = min(x, na.rm = TRUE),
          "1er Quartile" = quantile(x, 0.25, na.rm = TRUE),
          Médiane = median(x, na.rm = TRUE),
          Moyenne = mean(x, na.rm = TRUE),
          "3ème Quartile" = quantile(x, 0.75, na.rm = TRUE),
          Maximum = max(x, na.rm = TRUE))
      }))
      # Arrondir les valeurs numériques à 2 décimales
      num_summary <- round(num_summary, 2)
      # Ajouter les noms de lignes comme première colonne
      num_summary <- cbind(Statistiques = rownames(num_summary), num_summary)
      num_summary
    } else {
      data.frame(Message = "Aucune variable numérique trouvée dans les données")
    }
  }, rownames = FALSE, align = 'c', bordered = TRUE, hover = TRUE)
  
  output$regression_plot <- renderPlotly({
    req(cleaned(), input$reg_x, input$reg_y)
    df <- cleaned()
    
    if (input$reg_y == "" || input$reg_x == "") {
      return(plot_ly() %>% 
               add_annotations(
                 text = "Sélectionnez les variables X et Y",
                 showarrow = FALSE
               ))
    }
    
    # Créer le modèle de régression
    model <- lm(as.formula(paste(input$reg_y, "~", input$reg_x)), data = df)
    
    # Créer les données pour la ligne de régression
    new_x <- seq(min(df[[input$reg_x]], na.rm = TRUE), 
                 max(df[[input$reg_x]], na.rm = TRUE), 
                 length.out = 100)
    new_data <- data.frame(x = new_x)
    names(new_data) <- input$reg_x
    pred <- predict(model, newdata = new_data)
    
    # Créer le graphique
    plot_ly() %>%
      # Points de données
      add_trace(
        data = df,
        x = as.formula(paste0("~", input$reg_x)),
        y = as.formula(paste0("~", input$reg_y)),
        type = "scatter",
        mode = "markers",
        name = "Données",
        marker = list(
          color = "#2C3E50",
          size = 8
        )
      ) %>%
      # Ligne de régression
      add_trace(
        x = new_x,
        y = pred,
        type = "scatter",
        mode = "lines",
        name = "Régression",
        line = list(
          color = "#3498DB",
          width = 2
        )
      ) %>%
      layout(
        title = "Régression linéaire",
        xaxis = list(title = input$reg_x),
        yaxis = list(title = input$reg_y),
        showlegend = TRUE
      )
  })
  
  output$regression_results <- renderUI({
    req(cleaned(), input$reg_x, input$reg_y)
    df <- cleaned()
    
    if (input$reg_y == "" || input$reg_x == "") {
      return(NULL)
    }
    
    model <- lm(as.formula(paste(input$reg_y, "~", input$reg_x)), data = df)
    summary_model <- summary(model)
    
    # Extraire les coefficients
    intercept <- round(coef(model)[1], 3)
    slope <- round(coef(model)[2], 3)
    r_squared <- round(summary_model$r.squared, 3)
    
    # Créer l'explication simple
    relation_force <- if(r_squared < 0.3) {
      "faible"
    } else if(r_squared < 0.7) {
      "modérée"
    } else {
      "forte"
    }
    
    relation_type <- if(slope > 0) {
      "positive"
    } else {
      "négative"
    }
    
    HTML(paste(
      "<div class='well'>",
      "<h4>Explication simple</h4>",
      sprintf("<p>Il existe une relation %s %s entre %s et %s.</p>", 
              relation_type, relation_force, input$reg_x, input$reg_y),
      sprintf("<p>Quand %s augmente de 1 unité, %s %s de %.2f unités en moyenne.</p>",
              input$reg_x, input$reg_y, 
              ifelse(slope > 0, "augmente", "diminue"), 
              abs(slope)),
      sprintf("<p>Ce modèle explique %.1f%% des variations observées.</p>",
              r_squared * 100),
      "</div>"
    ))
  })
  
  output$test_var_ui <- renderUI({
    req(cleaned())
    df <- cleaned()
    
    test_type <- input$test_type
    if (is.null(test_type)) test_type <- "t.test"
    
    var_choices <- names(df)
    quant_vars <- var_choices[sapply(df, is.numeric)]
    qual_vars <- var_choices[!sapply(df, is.numeric)]
    
    if (test_type %in% c("t.test", "wilcox")) {
      if (length(quant_vars) < 2) {
        return(HTML("<div class='alert alert-info'>Sélectionnez au moins deux variables numériques.</div>"))
      }
      tagList(
        selectInput("test_var1", "Variable 1", choices = quant_vars),
        selectInput("test_var2", "Variable 2", choices = quant_vars)
      )
    } else if (test_type == "chi2") {
      if (length(qual_vars) < 2) {
        return(HTML("<div class='alert alert-info'>Sélectionnez au moins deux variables catégorielles.</div>"))
      }
      tagList(
        selectInput("test_var1", "Variable 1", choices = qual_vars),
        selectInput("test_var2", "Variable 2", choices = qual_vars)
      )
    } else if (test_type == "anova") {
      if (length(quant_vars) < 1 || length(qual_vars) < 1) {
        return(HTML("<div class='alert alert-info'>Sélectionnez une variable numérique et une catégorielle.</div>"))
      }
      tagList(
        selectInput("test_var1", "Variable quantitative", choices = quant_vars),
        selectInput("test_var2", "Variable qualitative", choices = qual_vars)
      )
    }
  })
  
  observeEvent(input$run_test, {
    req(cleaned(), input$test_var1, input$test_var2, input$test_type)
    df <- cleaned()
    
    # Vérifier si les variables existent dans les données nettoyées
    if (!(input$test_var1 %in% names(df)) || !(input$test_var2 %in% names(df))) {
      output$test_result <- renderPrint({
        return("Une ou plusieurs variables sélectionnées n'existent pas dans les données nettoyées.")
      })
      return()
    }
    
    var1 <- df[[input$test_var1]]
    var2 <- df[[input$test_var2]]
    
    output$test_result <- renderPrint({
      if (input$test_var1 == input$test_var2) {
        return("Veuillez sélectionner deux variables différentes.")
      }
      
      tryCatch({
        if (input$test_type == "t.test") {
          t.test(var1, var2, 
                 paired = input$paired_test,
                 var.equal = as.logical(input$var_equal))
        } else if (input$test_type == "chi2") {
          tab <- table(var1, var2)
          if (any(tab < 5)) {
            return("Attention: Certaines cellules ont moins de 5 observations, le test peut ne pas être fiable.")
          }
          chisq.test(tab)
        } else if (input$test_type == "anova") {
          anova(lm(var1 ~ as.factor(var2)))
        } else if (input$test_type == "wilcox") {
          wilcox.test(var1, var2, paired = input$paired_test)
        }
      }, error = function(e) {
        return(paste("Erreur lors du test:", e$message))
      })
    })
  })
  
  output$test_interpretation <- renderUI({
    req(input$test_type, input$test_var1, input$test_var2)
    
    interpretation <- switch(input$test_type,
      "t.test" = sprintf("Ce test compare les moyennes de %s et %s.<br>Si p < 0.05, il y a une différence significative entre les moyennes.", 
                        input$test_var1, input$test_var2),
      "chi2" = sprintf("Ce test vérifie si %s et %s sont liées.<br>Si p < 0.05, il existe une relation entre ces variables.", 
                      input$test_var1, input$test_var2),
      "anova" = sprintf("Ce test compare les moyennes de %s selon les groupes de %s.<br>Si p < 0.05, il y a des différences entre les groupes.", 
                       input$test_var1, input$test_var2),
      "wilcox" = sprintf("Ce test compare la distribution de %s et %s sans supposer une distribution normale.<br>Si p < 0.05, il y a une différence significative.", 
                        input$test_var1, input$test_var2)
    )
    
    HTML(paste0(
      "<div class='recommendation-card'>",
      "<h4>Explication simple</h4>",
      "<p>", interpretation, "</p>",
      "</div>"
    ))
  })
}

shinyApp(ui, server)