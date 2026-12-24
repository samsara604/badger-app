# Badger Burrow Classifier
# Classifies a North American badger burrow as natal, summer or winter using the
# linear discriminant analysis from Symes et al. (2019) Wildlife Biology wlb.00528.

library(shiny)
library(bslib)
library(MASS)
library(ggplot2)

source("R/prep.R")
source("R/legal.R")
source("R/protocol.R")
source("R/storage.R")
source("R/acknowledgements.R")
source("R/protections.R")
if (!file.exists("model.rds"))
  stop("model.rds not found. Run source(\"fit_model.R\") in this folder first, then start the app again.")
fit <- readRDS("model.rds")   # created by fit_model.R; never refit in the app

# ---- Performance figures used in the caveats (leave-one-out cross-validation) ----
cv <- fit$accuracy$tab_cv                          # rows = actual, cols = predicted
res_types   <- c("NB", "WB")                         # long-term residences
perf <- list(
  overall    = 100 * sum(diag(cv)) / sum(cv),
  naive      = 100 * sum(cv["SB", ]) / sum(cv),      # always guessing "summer"
  by_class   = 100 * diag(cv) / rowSums(cv),
  res_calls  = sum(cv[, res_types]),                 # burrows called natal or winter
  res_right  = sum(cv[res_types, res_types]),        # ...that really were residences
  res_total  = sum(cv[res_types, ]),                 # all actual residences
  sb_calls   = sum(cv[, "SB"]),                      # burrows called summer
  sb_wrong   = sum(cv[res_types, "SB"])              # ...that were really residences
)

# Ratios used in the plain-language wording; NA (not Inf/NaN) if a denominator is 0
safe_ratio <- function(a, b) if (b > 0) a / b else NA_real_
res_in_10  <- round(10 * safe_ratio(perf$res_right, perf$res_calls))   # natal/winter calls correct, out of 10
sb_one_in  <- round(safe_ratio(perf$sb_calls, perf$sb_wrong))           # 1 in N 'summer' calls really a residence
cv_basis   <- sprintf("cross-validation on the %d Cariboo study burrows", sum(cv))

interpretation <- function(cls) {
  ifelse(cls %in% res_types,
    if (is.na(res_in_10))
      "Likely a long-term residence. Prioritise for protection or a field check."
    else
      sprintf("Likely a long-term residence. Prioritise for protection or a field check. In %s, about %d in 10 natal/winter calls were correct.",
              cv_basis, res_in_10),
    if (is.na(sb_one_in))
      "Probably transient, but NOT ruled out. Do not treat as safe to disturb."
    else
      sprintf("Probably transient, but NOT ruled out. In %s, about 1 in %d burrows called 'summer' was actually a natal or winter burrow. Do not treat as safe to disturb.",
              cv_basis, sb_one_in))
}

# Parses dates in unambiguous formats only. Day/month order can't be told apart
# in e.g. 03/07/2026, so those are rejected with a clear message, not guessed.
parse_date_strict <- function(x) {
  x <- trimws(as.character(x))
  out <- as.Date(rep(NA_character_, length(x)))
  for (f in c("%Y-%m-%d", "%Y/%m/%d", "%Y.%m.%d", "%d-%b-%Y", "%d %b %Y",
              "%b %d %Y", "%b %d, %Y", "%B %d %Y", "%B %d, %Y", "%d %B %Y")) {
    todo <- is.na(out) & nzchar(x)
    if (!any(todo)) break
    out[todo] <- suppressWarnings(as.Date(x[todo], format = f))
  }
  # as.Date() quietly reads "03-07-2026" as the year 3, so reject implausible years
  yr <- as.integer(format(out, "%Y"))
  out[!is.na(yr) & (yr < 1990 | yr > as.integer(format(Sys.Date(), "%Y")))] <- NA
  out
}

type_cols <- c(NB = "#D62728", SB = "#2CA02C", WB = "#1F77B4")   # natal red, summer green, winter blue (as in the paper)
low_conf  <- 0.60             # top posterior below this = low confidence

classify <- function(raw_df) {
  p <- predict(fit$model, newdata = prep_inputs(raw_df))
  list(class = as.character(p$class), posterior = p$posterior, x = p$x)
}

num_input <- function(i, prefix = "") {
  v <- raw_vars[i, ]
  numericInput(paste0(prefix, v$name),
               label = tags$span(sprintf("%s (%s)", v$label, v$units),
                                 tooltip(bsicons::bs_icon("info-circle"), v$help)),
               value = NA, min = v$hard_min,
               max = if (is.finite(v$hard_max)) v$hard_max else NA,
               step = if (v$name == "entrance") 1 else 5)
}

caveat_banner <- function() div(class = "alert alert-warning small",
  strong("Screening tool only. "),
  "Do not treat a result as a definitive classification unless it is supported by other evidence (e.g. remote camera, seasonal occupancy, telemetry). ",
  strong("Developed only for the Cariboo Region of British Columbia; use elsewhere is not advised. "),
  "Badgers and their burrows are legally protected: see Badger protections. ",
  "Use at your own risk; see Terms & disclaimer.")

contrib_types <- c("Not known" = "unknown", "Natal (NB)" = "NB", "Summer (SB)" = "SB", "Winter (WB)" = "WB")
contrib_csv_cols <- c("burrow_id", "date_measured", "latitude", "longitude", "gps_accuracy_m",
                      raw_vars$name, "confirmed_type", "evidence", "notes")

ui <- page_navbar(
  title = "Badger Burrow Classifier",
  theme = bs_theme(version = 5, bootswatch = "flatly", primary = "#5B4636"),
  fillable = FALSE,
  footer = div(class = "text-center text-muted small py-3",
               "Screening tool only • Cariboo Region, BC • Provided as is, use at your own risk • See Terms & disclaimer"),

  nav_panel("Classify a burrow",
    layout_sidebar(
      sidebar = sidebar(width = 320, open = "always",
        p(class = "text-muted small",
          "Enter measurements taken at the burrow's main entrance (the one with the largest soil fan), following the Field protocol."),
        lapply(seq_len(nrow(raw_vars)), num_input),
        actionButton("go", "Classify", class = "btn-primary w-100"),
        actionLink("example", "Fill in an example burrow"),
        p(class = "small text-muted mt-2", "Nothing you enter on this tab is stored.")
      ),
      caveat_banner(),
      uiOutput("messages"),
      uiOutput("result_card"),
      uiOutput("single_download"),
      layout_columns(col_widths = c(6, 6),
        card(card_header("Probability of each burrow type"), plotOutput("post_plot", height = 260)),
        card(card_header("Where this burrow sits among the study burrows"), plotOutput("ld_plot", height = 320),
             card_footer(class = "small text-muted",
               "Study burrows are coloured by their actual type. Where colours mix, the types are difficult to differentiate."))
      )
    )
  ),

  nav_panel("Batch (CSV)",
    caveat_banner(),
    layout_columns(col_widths = c(4, 8),
      card(
        card_header("Classify many burrows"),
        p("Upload a CSV with one row per burrow and these columns:"),
        tags$code(paste(raw_vars$name, collapse = ", ")),
        p(class = "small text-muted mt-2", "An optional 'id' column is kept in the results. Uploaded files are not stored."),
        downloadButton("template", "Download template"),
        tags$hr(),
        fileInput("csv", "Upload CSV", accept = ".csv"),
        downloadButton("download_results", "Download results")
      ),
      card(card_header("Results"), uiOutput("batch_msgs"), tableOutput("batch_table"))
    )
  ),

  nav_panel("Field protocol",
    card(card_body(protocol_ui()))
  ),

  nav_panel("Badger protections",
    card(card_body(protections_ui()))
  ),

  nav_panel("Contribute data",
    div(class = "alert alert-info",
        strong("Contributing is optional, and very welcome. "),
        "If you can, submit the measurements and location of burrows you assess. Burrows with a confirmed type (from telemetry, remote camera, kits seen, or winter occupancy) are the most valuable: they let us test and improve the model. ",
        "Locations are stored privately and never published (see Privacy)."),
    navset_card_tab(
      nav_panel("One burrow",
        layout_columns(col_widths = c(4, 4, 4),
          div(
            h5("You"),
            textInput("c_name", "Name *"),
            textInput("c_email", "Email *"),
            textInput("c_org", "Organisation"),
            h5("Burrow", class = "mt-3"),
            textInput("c_burrow_id", "Your burrow ID"),
            dateInput("c_date", "Date measured *", max = Sys.Date()),
            numericInput("c_lat", "Latitude (decimal degrees, WGS84) *", value = NA, step = 0.00001),
            numericInput("c_lon", "Longitude (decimal degrees, WGS84) *", value = NA, step = 0.00001),
            numericInput("c_acc", "GPS accuracy (m)", value = NA, min = 0)
          ),
          div(
            h5("Measurements"),
            actionLink("c_copy", "Copy from the 'Classify a burrow' tab"),
            lapply(seq_len(nrow(raw_vars)), num_input, prefix = "c_")
          ),
          div(
            h5("Confirmed burrow type"),
            selectInput("c_type", "Type, if confirmed", choices = contrib_types),
            textAreaInput("c_evidence", "Evidence for the type (e.g. telemetry, camera, kits seen)", rows = 3),
            textAreaInput("c_notes", "Other notes", rows = 3),
            checkboxInput("c_ack", "Acknowledge me as a data contributor in the app"),
            textInput("c_ack_as", "Name to show, if acknowledged", placeholder = "e.g. Jane Smith (Example Consulting)"),
            checkboxInput("c_permission", "I confirm I have the right and any necessary permission to share this data, and I agree to the Terms of use. *"),
            actionButton("c_submit", "Submit burrow", class = "btn-primary w-100"),
            uiOutput("c_result", class = "mt-3")
          )
        )
      ),
      nav_panel("Many burrows (CSV)",
        layout_columns(col_widths = c(5, 7),
          div(
            p("Fill in your details, then upload a CSV with one row per burrow and these columns:"),
            tags$code(paste(contrib_csv_cols, collapse = ", ")),
            p(class = "small text-muted mt-2",
              "Dates as YYYY-MM-DD (2026/07/15 and 15-Jul-2026 also work). confirmed_type: NB, SB, WB or unknown. Coordinates in decimal degrees (WGS84)."),
            downloadButton("c_template", "Download contribution template"),
            tags$hr(),
            textInput("cb_name", "Name *"),
            textInput("cb_email", "Email *"),
            textInput("cb_org", "Organisation"),
            fileInput("cb_csv", "Upload CSV", accept = ".csv"),
            checkboxInput("cb_ack", "Acknowledge me as a data contributor in the app"),
            textInput("cb_ack_as", "Name to show, if acknowledged", placeholder = "e.g. Jane Smith (Example Consulting)"),
            checkboxInput("cb_permission", "I confirm I have the right and any necessary permission to share this data, and I agree to the Terms of use. *"),
            actionButton("cb_submit", "Submit all valid rows", class = "btn-primary")
          ),
          div(uiOutput("cb_msgs"), tableOutput("cb_table"))
        )
      )
    )
  ),

  nav_panel("About",
    caveat_banner(),
    card(card_body(
      h4("What this tool does"),
      p("It applies the linear discriminant analysis (LDA) from Symes et al. (2019) to classify a badger burrow as",
        strong("natal (NB)"), ",", strong("summer (SB)"), "or", strong("winter (WB)"),
        "from seven field measurements. It is a screening tool to help decide which burrows to prioritise or check in the field."),
      more_info_box(),
      h4("Study data"),
      p(sprintf("%d burrows (NB %d, SB %d, WB %d) used by 16 radio-collared badgers in the Cariboo Region of British Columbia, Canada, 2009–2011.",
                sum(fit$n), fit$n[["NB"]], fit$n[["SB"]], fit$n[["WB"]])),
      h4("How accurate is it?"),
      p("Figures below are from leave-one-out cross-validation on the study burrows (each burrow classified by a model that never saw it)."),
      tags$ul(
        tags$li(sprintf("Overall %.0f%% correct, compared with %.0f%% from simply calling every burrow 'summer'. Agreement beyond chance is moderate (Cohen's kappa 0.46).",
                        perf$overall, perf$naive)),
        tags$li(sprintf("Summer burrows: %.0f%% correctly identified. Natal: %.0f%% (from only %d burrows). Winter: %.0f%%.",
                        perf$by_class[["SB"]], perf$by_class[["NB"]], fit$n[["NB"]], perf$by_class[["WB"]])),
        tags$li(sprintf("When the model called a burrow natal or winter, it really was one of those long-term residences %d times out of %d.",
                        perf$res_right, perf$res_calls)),
        tags$li(sprintf("It missed %d of %d residences, labelling them 'summer'. About 1 in %d 'summer' calls was really a natal or winter burrow.",
                        perf$res_total - perf$res_right, perf$res_total, sb_one_in))
      ),
      h4("How to use the results"),
      tags$ul(
        tags$li(strong("Natal or winter: "), "likely a long-term residence. Prioritise it for protection or a follow-up field check."),
        tags$li(strong("Summer: "), "probably transient, but not ruled out. Do not treat a 'summer' result as clearance to disturb a burrow."),
        tags$li(strong("Low probability or values outside the study data: "), "treat the result as uncertain."),
        tags$li(strong("Never on its own: "), "a result should not be treated as a definitive classification unless supported by other evidence such as telemetry, remote camera photos, sign or seasonal occupancy.")
      ),
      h4("Limitations"),
      tags$ul(
        tags$li(strong("Cariboo Region only. "), "The model was built on burrows from the Cariboo Region of British Columbia and has not been tested elsewhere. Use outside that region is not advised."),
        tags$li("Small, female-biased sample of 16 badgers; no independent validation."),
        tags$li("Natal burrows are represented by only 12 cases, so results for them are less certain."),
        tags$li("Variables were chosen by stepwise selection on the same data, so the accuracy figures are probably somewhat optimistic."),
        tags$li("Covariance matrices differed among burrow types, so the authors treated the LDA as descriptive and exploratory."),
        tags$li("Prior probabilities reflect the study's mix of burrow types (65% summer), so the tool leans toward 'summer'.")
      ),
      h4("Citation"),
      p("Symes, S. A., Klafki, R., Packham, R. and Larsen, K. W. 2019. Discriminating different-purpose burrows of the North American badger",
        em("Taxidea taxus."), "Wildlife Biology 2019: wlb.00528.",
        a("doi:10.2981/wlb.00528", href = "https://doi.org/10.2981/wlb.00528", target = "_blank")),
      tags$hr(),
      acknowledgements_ui()
    ))
  ),

  nav_spacer(),
  nav_item(a(href = more_info_url, target = "_blank", bsicons::bs_icon("box-arrow-up-right"), " badgers.bc.ca")),

  nav_panel("Terms & disclaimer",
    card(card_body(disclaimer_ui(), tags$hr(), terms_ui(), tags$hr(), privacy_ui()))
  )
)

server <- function(input, output, session) {

  # ---- Terms gate: nothing works until the user agrees ----
  accepted <- reactiveVal(FALSE)
  showModal(terms_modal())
  observeEvent(input$accept_terms, {
    if (isTRUE(input$terms_check)) { accepted(TRUE); removeModal() }
    else showNotification("Please tick the box to confirm you agree.", type = "warning")
  })

  # ---- Classify one burrow ----
  observeEvent(input$example, {
    ex <- list(pergrass = 25, entrance = 5, fanlength = 210, percwd = 10,
               perlit = 15, percan = 20, pershrub = 10)
    for (v in names(ex)) updateNumericInput(session, v, value = ex[[v]])
  })

  single <- eventReactive(input$go, {
    req(accepted())
    row <- lapply(setNames(raw_vars$name, raw_vars$name), function(v) input[[v]])
    chk <- check_inputs(row, fit$train_ranges)
    res <- if (length(chk$errors) == 0) classify(as.data.frame(row)) else NULL
    list(chk = chk, res = res, row = row)
  })

  output$messages <- renderUI({
    s <- single(); out <- list()
    if (length(s$chk$errors))
      out <- c(out, list(div(class = "alert alert-danger", strong("Please fix: "),
                             tags$ul(lapply(s$chk$errors, tags$li)))))
    if (length(s$chk$warnings))
      out <- c(out, list(div(class = "alert alert-warning", strong("Outside the study data: "),
                             tags$ul(lapply(s$chk$warnings, tags$li)))))
    tagList(out)
  })

  output$result_card <- renderUI({
    r <- single()$res; req(r)
    top <- max(r$posterior[1, ])
    conf <- if (top < low_conf) " Low confidence: this burrow is close to more than one type." else ""
    value_box(
      title = "Model's best guess (screening only)",
      value = class_labels[[r$class]],
      p(strong(interpretation(r$class))),
      p(sprintf("Model probability %.0f%%.%s", 100 * top, conf)),
      p(class = "small", screening_caveat, " ", region_caveat),
      theme = value_box_theme(bg = type_cols[[r$class]], fg = "white")
    )
  })

  output$single_download <- renderUI({
    req(single()$res)
    div(class = "mb-3", downloadButton("download_single", "Download this result (CSV)"))
  })

  output$download_single <- downloadHandler(
    filename = function() paste0("burrow_result_", format(Sys.Date()), ".csv"),
    content = function(file) {
      s <- single(); r <- s$res; req(r)
      row <- s$row        # the values that were classified, even if the form has changed since
      top <- max(r$posterior[1, ])
      out <- data.frame(
        date_classified   = format(Sys.Date()),
        as.data.frame(row),
        predicted_type    = class_labels[[r$class]],
        prob_NB = round(r$posterior[1, "NB"], 3), prob_SB = round(r$posterior[1, "SB"], 3), prob_WB = round(r$posterior[1, "WB"], 3),
        low_confidence    = top < low_conf,
        interpretation    = interpretation(r$class),
        input_warnings    = paste(s$chk$warnings, collapse = " "),
        screening_caveat  = screening_caveat,
        region_caveat     = region_caveat,
        model             = "LDA, Symes et al. 2019, Wildlife Biology wlb.00528, doi:10.2981/wlb.00528",
        stringsAsFactors  = FALSE, check.names = FALSE
      )
      write.csv(out, file, row.names = FALSE)
    }
  )

  output$post_plot <- renderPlot({
    r <- single()$res; req(r)
    d <- data.frame(type = colnames(r$posterior), p = r$posterior[1, ])
    ggplot(d, aes(x = factor(class_labels[type], levels = class_labels), y = p, fill = type)) +
      geom_col(width = 0.6) +
      geom_text(aes(label = sprintf("%.0f%%", 100 * p)), vjust = -0.4, size = 4.5) +
      scale_fill_manual(values = type_cols, guide = "none") +
      scale_y_continuous(limits = c(0, 1.08), labels = scales::percent) +
      labs(x = NULL, y = NULL) + theme_minimal(base_size = 13)
  })

  output$ld_plot <- renderPlot({
    r <- single()$res; req(r)
    ts <- fit$train_scores
    ggplot(ts, aes(LD1, LD2, colour = type)) +
      geom_point(alpha = 0.6, size = 2) +
      annotate("point", x = r$x[1, "LD1"], y = r$x[1, "LD2"], shape = 21, size = 6,
               stroke = 1.6, fill = "white", colour = "black") +
      annotate("text", x = r$x[1, "LD1"], y = r$x[1, "LD2"], label = "This burrow",
               vjust = -1.6, fontface = "bold") +
      scale_colour_manual(values = type_cols, labels = class_labels, name = NULL) +
      coord_cartesian(clip = "off") +
      theme_minimal(base_size = 13) +
      theme(legend.position = "bottom", plot.margin = margin(20, 20, 5, 5))
  })

  # ---- Batch ----
  output$template <- downloadHandler(
    filename = "burrow_template.csv",
    content = function(file) {
      tmpl <- data.frame(id = c("burrow_1", "burrow_2"),
                         pergrass = c(25, 70), entrance = c(5, 1), fanlength = c(210, 90),
                         percwd = c(10, 0), perlit = c(15, 5), percan = c(20, 0), pershrub = c(10, 2))
      write.csv(tmpl, file, row.names = FALSE)
    }
  )

  batch <- reactive({
    req(accepted(), input$csv)
    df <- tryCatch(read.csv(input$csv$datapath, stringsAsFactors = FALSE), error = function(e) NULL)
    if (is.null(df)) return(list(msg = "Could not read that file as a CSV.", out = NULL))
    missing <- setdiff(raw_vars$name, names(df))
    if (length(missing)) return(list(msg = paste("Missing columns:", paste(missing, collapse = ", ")), out = NULL))
    for (v in raw_vars$name) df[[v]] <- suppressWarnings(as.numeric(df[[v]]))

    notes <- character(nrow(df)); ok <- logical(nrow(df))
    for (i in seq_len(nrow(df))) {
      chk <- check_inputs(as.list(df[i, raw_vars$name]), fit$train_ranges)
      ok[i] <- length(chk$errors) == 0
      notes[i] <- paste(c(chk$errors,
                          if (ok[i]) chk$warnings,
                          if (ok[i]) c(screening_caveat, region_caveat)),
                        collapse = " ")
    }
    out <- df
    out$predicted_type <- NA_character_
    out$interpretation <- NA_character_
    for (g in c("NB", "SB", "WB")) out[[paste0("prob_", g)]] <- NA_real_
    if (any(ok)) {
      r <- classify(df[ok, raw_vars$name, drop = FALSE])
      out$predicted_type[ok] <- class_labels[r$class]
      out$interpretation[ok] <- interpretation(r$class)
      for (g in c("NB", "SB", "WB")) out[[paste0("prob_", g)]][ok] <- round(r$posterior[, g], 3)
    }
    out$notes <- notes
    list(msg = sprintf("%d of %d rows classified. If you can share them, please consider submitting these burrows on the 'Contribute data' tab.", sum(ok), nrow(df)),
         out = out)
  })

  output$batch_msgs  <- renderUI(p(strong(batch()$msg)))
  output$batch_table <- renderTable(batch()$out)
  output$download_results <- downloadHandler(
    filename = "burrow_classifications.csv",
    content = function(file) { req(batch()$out); write.csv(batch()$out, file, row.names = FALSE) }
  )

  # ---- Contribute data ----
  valid_email <- function(x) grepl("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", x, perl = TRUE)

  # Checks one contribution row (a list); returns character vector of problems
  check_contribution <- function(row) {
    probs <- check_inputs(row[raw_vars$name], fit$train_ranges)$errors
    if (is.na(row$date_measured)) probs <- c(probs, "Date measured is missing or unclear. Use YYYY-MM-DD (e.g. 2026-07-15); day/month orders like 03/07/2026 can't be told apart.")
    else if (row$date_measured > Sys.Date()) probs <- c(probs, "Date measured is in the future.")
    if (is.na(row$latitude)  || abs(row$latitude)  > 90)  probs <- c(probs, "Latitude is missing or invalid.")
    if (is.na(row$longitude) || abs(row$longitude) > 180) probs <- c(probs, "Longitude is missing or invalid.")
    if (!row$confirmed_type %in% contrib_types) probs <- c(probs, "confirmed_type must be NB, SB, WB or unknown.")
    probs
  }

  # Returns list(burrows = one row per burrow, no contact details;
  #              contributor = one row, no locations), linked by batch_id
  build_submission <- function(rows, who) {
    r <- classify(rows[, raw_vars$name, drop = FALSE])
    n <- nrow(rows)
    rand <- function() paste(sample(c(letters, 0:9), 6, TRUE), collapse = "")
    batch_id <- paste0(format(Sys.time(), "%Y%m%d%H%M%S"), "-", rand())
    now_utc  <- format(Sys.time(), "%Y-%m-%d %H:%M:%S", tz = "UTC")
    burrows <- data.frame(
      submission_id    = paste0(batch_id, "-", seq_len(n)),
      batch_id         = batch_id,
      submitted_utc    = now_utc,
      burrow_id = rows$burrow_id, date_measured = format(rows$date_measured),
      latitude = rows$latitude, longitude = rows$longitude, gps_accuracy_m = rows$gps_accuracy_m,
      rows[, raw_vars$name, drop = FALSE],
      confirmed_type = rows$confirmed_type, evidence = rows$evidence, notes = rows$notes,
      model_prediction = r$class,
      prob_NB = round(r$posterior[, "NB"], 3), prob_SB = round(r$posterior[, "SB"], 3), prob_WB = round(r$posterior[, "WB"], 3),
      stringsAsFactors = FALSE
    )
    contributor <- data.frame(
      batch_id         = batch_id,
      submitted_utc    = now_utc,
      terms_version    = terms_version,
      contributor_name = who$name, contributor_email = who$email, organisation = who$org,
      n_burrows        = n,
      permission_confirmed = TRUE,
      acknowledge      = who$ack,
      acknowledge_as   = if (who$ack) (if (nzchar(who$ack_as)) who$ack_as else who$name) else "",
      stringsAsFactors = FALSE
    )
    list(burrows = burrows, contributor = contributor)
  }

  check_contributor <- function(name, email, permission) {
    c(if (!nzchar(trimws(name))) "Name is required.",
      if (!valid_email(trimws(email))) "A valid email is required.",
      if (!isTRUE(permission)) "Please confirm you have permission to share the data and agree to the Terms.")
  }

  observeEvent(input$c_copy, {
    for (v in raw_vars$name) updateNumericInput(session, paste0("c_", v), value = input[[v]])
  })

  c_status <- reactiveVal(NULL)
  output$c_result <- renderUI(c_status())

  observeEvent(input$c_submit, {
    req(accepted())
    row <- c(
      lapply(setNames(raw_vars$name, raw_vars$name), function(v) input[[paste0("c_", v)]]),
      list(burrow_id = input$c_burrow_id,
           date_measured = if (length(input$c_date)) as.Date(input$c_date) else as.Date(NA),
           latitude = input$c_lat, longitude = input$c_lon, gps_accuracy_m = input$c_acc,
           confirmed_type = input$c_type, evidence = input$c_evidence, notes = input$c_notes))
    probs <- c(check_contributor(input$c_name, input$c_email, input$c_permission), check_contribution(row))
    if (length(probs)) {
      c_status(div(class = "alert alert-danger", strong("Please fix: "), tags$ul(lapply(probs, tags$li))))
      return()
    }
    sub <- build_submission(as.data.frame(row, stringsAsFactors = FALSE),
                            list(name = trimws(input$c_name), email = trimws(input$c_email), org = input$c_org,
                                 ack = isTRUE(input$c_ack), ack_as = trimws(input$c_ack_as)))
    res <- save_submissions(sub$burrows, sub$contributor)
    c_status(
      if (res$ok) div(class = "alert alert-success", strong("Thank you. "), "Your burrow was submitted.")
      else div(class = "alert alert-danger", "Sorry, the submission could not be saved. Please try again later or contact ",
               contact_link(), "."))
    if (res$ok) for (id in c("c_burrow_id", "c_evidence", "c_notes")) updateTextInput(session, id, value = "")
  })

  output$c_template <- downloadHandler(
    filename = "burrow_contribution_template.csv",
    content = function(file) {
      write.csv(data.frame(burrow_id = "B001", date_measured = "2026-07-15", latitude = 51.64321, longitude = -121.29876,
                           gps_accuracy_m = 4, pergrass = 25, entrance = 5, fanlength = 210, percwd = 10, perlit = 15,
                           percan = 20, pershrub = 10, confirmed_type = "NB", evidence = "Telemetry; kits seen",
                           notes = ""), file, row.names = FALSE)
    }
  )

  cb_data <- reactive({
    req(accepted(), input$cb_csv)
    df <- tryCatch(read.csv(input$cb_csv$datapath, stringsAsFactors = FALSE, colClasses = "character"),
                   error = function(e) NULL)
    if (is.null(df)) return(list(msg = "Could not read that file as a CSV.", df = NULL))
    missing <- setdiff(contrib_csv_cols, names(df))
    if (length(missing)) return(list(msg = paste("Missing columns:", paste(missing, collapse = ", ")), df = NULL))
    for (v in c(raw_vars$name, "latitude", "longitude", "gps_accuracy_m"))
      df[[v]] <- suppressWarnings(as.numeric(df[[v]]))
    df$date_measured <- parse_date_strict(df$date_measured)
    df$confirmed_type <- ifelse(is.na(df$confirmed_type) | !nzchar(trimws(df$confirmed_type)), "unknown", trimws(df$confirmed_type))
    for (v in c("burrow_id", "evidence", "notes")) df[[v]][is.na(df[[v]])] <- ""
    df$problems <- vapply(seq_len(nrow(df)), function(i) paste(check_contribution(as.list(df[i, ])), collapse = " "), "")
    list(msg = sprintf("%d of %d rows are valid and ready to submit.", sum(!nzchar(df$problems)), nrow(df)), df = df)
  })

  cb_status <- reactiveVal(NULL)
  observeEvent(input$cb_csv, cb_status(NULL))

  output$cb_msgs <- renderUI(tagList(p(strong(cb_data()$msg)), cb_status()))
  output$cb_table <- renderTable({
    d <- cb_data()$df; req(d)
    d$date_measured <- format(d$date_measured)
    d[, c("burrow_id", "date_measured", "confirmed_type", "problems")]
  })

  observeEvent(input$cb_submit, {
    req(accepted())
    d <- cb_data()$df
    probs <- check_contributor(input$cb_name, input$cb_email, input$cb_permission)
    if (is.null(d)) probs <- c(probs, "Upload a valid CSV first.")
    if (length(probs)) { cb_status(div(class = "alert alert-danger", tags$ul(lapply(probs, tags$li)))); return() }
    good <- d[!nzchar(d$problems), , drop = FALSE]
    if (!nrow(good)) { cb_status(div(class = "alert alert-danger", "No valid rows to submit.")); return() }
    sub <- build_submission(good, list(name = trimws(input$cb_name), email = trimws(input$cb_email), org = input$cb_org,
                                 ack = isTRUE(input$cb_ack), ack_as = trimws(input$cb_ack_as)))
    res <- save_submissions(sub$burrows, sub$contributor)
    cb_status(if (res$ok) div(class = "alert alert-success", sprintf("Thank you. %d burrows submitted.", nrow(sub$burrows)))
              else div(class = "alert alert-danger", "Sorry, the submission could not be saved. Please try again later or contact ", contact_link(), "."))
  })
}

shinyApp(ui, server)
