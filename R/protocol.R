# Field protocol, based on the methods of Symes et al. (2019).
# Keep this text in step with www/field_protocol.pdf (built by tools/make_field_pdfs.py).

protocol_steps <- list(
  list("Before you start",
       "Do not disturb burrows. Badgers are an endangered species and their burrows are legally protected (see Badger protections); follow all applicable laws, permits and safety procedures. The study measured burrows in late June to July, when they were unoccupied. Bring a GPS, a measuring tape (at least 5 m) and the field data sheet."),
  list("1. Find the main entrance",
       "The main entrance is the one with the largest soil fan (the mound of excavated soil). It should be intact (not caved in or filled with soil), free of debris, and may show badger tracks."),
  list("2. Record the location",
       "Record latitude and longitude at the main entrance in decimal degrees (WGS84), with the GPS accuracy. Treat this location as sensitive."),
  list("3. Count the entrances",
       "Count every entrance belonging to the same burrow, including the main entrance (minimum 1)."),
  list("4. Measure the soil fan length",
       "Measure the maximum length of the soil fan at the main entrance, in centimetres, along its longest axis. Enter 0 if there is no fan."),
  list("5. Lay out the 2 m plot",
       "All cover estimates use a circular plot of 2 m radius centred on the main entrance."),
  list("6. Estimate cover (nearest 5%)",
       "Visually estimate the percentage of the plot covered by each of: grass; coarse woody debris (pieces >10 cm diameter); litter; tree canopy (overhead); and shrubs. Estimate each one separately: layers overlap, so the five values do not need to add up to 100%."),
  list("7. Record the confirmed type, if known",
       "If you know how the burrow is used, record it (natal, summer or winter) and the evidence: e.g. telemetry, remote camera, kits seen, or repeated occupancy over winter. Burrows with confirmed types are the most valuable contributions."),
  list("8. Classify and contribute",
       "Enter the measurements on the 'Classify a burrow' or 'Batch' tab, then submit them with the location on the 'Contribute data' tab.")
)

protocol_ui <- function() tagList(
  div(class = "alert alert-warning small", strong(region_caveat), " ", screening_caveat),
  p("Measure burrows the same way they were measured in the study, so the classifier's results are meaningful."),
  lapply(protocol_steps, function(s) tagList(h5(s[[1]]), p(s[[2]]))),
  more_info_box(),
  tags$hr(),
  h5("Printable sheets"),
  p(
    a(class = "btn btn-outline-primary me-2", href = "field_protocol.pdf", download = NA, target = "_blank",
      bsicons::bs_icon("file-earmark-text"), " Field protocol (PDF)"),
    a(class = "btn btn-outline-primary", href = "field_data_sheet.pdf", download = NA, target = "_blank",
      bsicons::bs_icon("clipboard"), " Field data sheet (PDF)")
  )
)
