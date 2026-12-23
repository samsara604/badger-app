# Acknowledgements shown in the app.
#
# DATA CONTRIBUTORS: add names here by hand, from submissions where
# acknowledge = TRUE, using the `acknowledge_as` text exactly as given.
# Put each name in quotes and separate them with commas (no comma after the last).
# This list is kept by hand on purpose, so nothing is published automatically
# and you can check each entry first.
data_contributors <- c(
  # "Jane Smith (Example Consulting)", "Ministry of Example"
)

# From the published paper (Symes et al. 2019, Acknowledgements, Funding and Permits)
study_acknowledgements <- list(
  people  = "Jonquil Crosby, Cara Lamont, Michael Packham, Hamish Nicolson, Kayla Straume and Cristen Symes assisted with winter field work. Nicole Heim contributed to early examination of seasonal burrows. Melvin Louis and the Canoe Creek First Nation provided support through the field season.",
  funding = "The British Columbia Ministry of Transportation and Infrastructure, the British Columbia Ministry of Environment, the Natural Sciences and Engineering Research Council of Canada and the Habitat Conservation Trust Fund provided funding and support.",
  permits = "Field work was conducted under British Columbia Ministry of Environment permit WL10-65208. Protocols for capturing, handling and researching badgers were approved by the Thompson Rivers University Animal Ethics Committee (AUP 2009-30R)."
)

ai_disclosure <- "The model, field data and research are the work of Symes et al. (2019); AI had no role in them. This app and its supporting documents were developed with the assistance of Claude, an AI model made by Anthropic. Claude helped write the app code and draft the text, and verified the app against the original research: it reproduced the published model from the study data and checked every prediction against the paper's results. Stephen Symes reviewed the work and is responsible for the app and its content."
ai_citation <- "Anthropic. 2026. Claude (Opus 5.5) [Large language model]. https://www.anthropic.com/claude"

acknowledgements_ui <- function() tagList(
  h4("Acknowledgements"),
  h5("Original study"),
  p("Stephen A. Symes, Richard Klafki, Roger Packham and Karl W. Larsen (Symes et al. 2019)."),
  p(study_acknowledgements$people),
  p(strong("Funding. "), study_acknowledgements$funding),
  p(strong("Permits and ethics. "), study_acknowledgements$permits),
  h5("Data contributors"),
  if (length(data_contributors))
    tagList(p("Thank you to everyone who has contributed burrow data to test and improve this tool:"),
            tags$ul(lapply(data_contributors, tags$li)))
  else p("No contributions have been acknowledged yet. Submit burrow data on the 'Contribute data' tab and choose to be acknowledged."),
  h5("Use of AI"),
  p(ai_disclosure),
  p(class = "small", strong("Cite as: "), ai_citation)
)
