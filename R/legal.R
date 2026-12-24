# Legal and data-use text shown in the app.
# DRAFT – have this reviewed by a lawyer (e.g. your employer's or university's
# legal counsel) before the app is made public. Items in [square brackets]
# must be filled in.

app_owner      <- "Stephen Symes"
governing_law  <- "the Province of Alberta, Canada"

# The contact email is never written out whole, in this file or in the page the
# browser receives, so address-harvesting bots can't pick it up. The page shows a
# "Show email address" link; clicking it assembles the address in the browser.
.email_parts <- c(user = "ssymes", domain = "outlook.com")

contact_link <- function(label = "Show email address") {
  codes <- paste(rev(utf8ToInt(paste0(.email_parts[["user"]], "@", .email_parts[["domain"]]))), collapse = ",")
  tags$a(href = "#", label,
    onclick = sprintf(paste0("var e=String.fromCharCode.apply(null,[%s].reverse());",
                             "this.href='mailto:'+e;this.textContent=e;this.onclick=null;return false;"), codes))
}
terms_version  <- "Draft 3 – 2026-12-24"

region_caveat    <- "Developed only for the Cariboo Region of British Columbia, Canada. Use elsewhere is not advised."
screening_caveat_main <- "Screening tool only: do not treat as a definitive classification unless supported by other evidence"
screening_caveat_eg   <- "(e.g. telemetry, remote camera, seasonal occupancy)."
screening_caveat      <- paste(screening_caveat_main, screening_caveat_eg)   # one-line version, used in results and CSVs

disclaimer_ui <- function() tagList(
  h4("Disclaimer and limitation of liability"),
  p(strong("Use at your own risk.")),
  tags$ol(
    tags$li("This tool is provided \"as is\" and \"as available\" for information and research purposes only, without any warranty of any kind, express or implied, including any warranty of accuracy, completeness, reliability, fitness for a particular purpose or non-infringement."),
    tags$li("Results are statistical estimates from a model with known limitations (see About). They are a screening aid only and are not a definitive classification of any burrow. They must not be relied on as the sole basis for any decision, including decisions about land use, development, permitting, habitat protection, disturbance or compliance with any law, regulation or permit."),
    tags$li(paste("The model was developed using data from the Cariboo Region of British Columbia, Canada, collected 2009–2011. It has not been validated elsewhere and use outside that region is not advised.")),
    tags$li("Users are solely responsible for how they collect data, use the tool and interpret or act on its results, and for complying with all applicable laws (including wildlife and species-at-risk legislation), permits and professional obligations. The tool does not replace advice from a qualified professional or the relevant regulatory authority."),
    tags$li("To the fullest extent permitted by law, the authors, developers, their employers, institutions and affiliates (together, \"the Authors\") are not liable for any loss, damage, claim, cost or penalty of any kind – direct, indirect, incidental, consequential, special or punitive – arising from or related to use of, inability to use, or reliance on this tool or its results, even if advised of the possibility of such loss."),
    tags$li("You agree to indemnify and hold harmless the Authors from any claim, loss or expense (including legal fees) arising from your use of the tool, your data, or your breach of these terms."),
    tags$li("Publication of the underlying research and provision of this tool do not create any professional, advisory or fiduciary relationship between you and the Authors."),
    tags$li("The tool may be changed, suspended or withdrawn at any time without notice.")
  )
)

terms_ui <- function() tagList(
  h4("Terms of use"),
  p(em(paste("Version:", terms_version))),
  p("By using this tool you agree to the Disclaimer above and to the following terms."),
  tags$ol(
    tags$li(strong("Data contribution (optional). "),
      "Contributing data is voluntary and is not required to use this tool. You are encouraged to submit, through the 'Contribute data' tab, the measurements and location of burrows you assess, together with the burrow's confirmed type where you have it. Contributed data will be used to test and improve the model and to support badger conservation."),
    tags$li(strong("Your right to share. "),
      "If you contribute data, you confirm you have the right and any necessary permission (for example from your employer, client, landowner or a data-sharing agreement) to submit the data. Do not submit data you are not permitted to share."),
    tags$li(strong("Licence to use contributed data. "),
      "You grant ", app_owner, " a non-exclusive, royalty-free, perpetual, worldwide licence to store, analyse and use contributed data for research, model improvement and conservation, and to publish results in aggregated or generalised form. Contributors who opt in will be named in the app's Acknowledgements, and may be acknowledged in resulting publications; you can withdraw this at any time."),
    tags$li(strong("Accuracy of contributions. "), "Submit data honestly and as accurately as you can, measured using the Field protocol."),
    tags$li(strong("Acceptable use. "), "Do not use the tool or contributed data to harm, harass or disturb badgers or their burrows, or to locate burrows for any unlawful purpose."),
    tags$li(strong("Governing law. "), "These terms are governed by the laws of ", governing_law, " and the federal laws of Canada applicable there."),
    tags$li(strong("Changes. "), "These terms may be updated; continued use means you accept the current version.")
  )
)

privacy_ui <- function() tagList(
  h4("Privacy and sensitive location data"),
  tags$ul(
    tags$li("The burrow classifier does not store the measurements or files you enter on the 'Classify' or 'Batch' tabs."),
    tags$li("Data submitted on the 'Contribute data' tab is stored privately and is accessible only to the research team. Your name and email are stored separately from burrow locations."),
    tags$li("Badger burrow locations are sensitive for a species at risk. Precise locations will never be published or shared publicly; any published results will use aggregated or generalised locations."),
    tags$li("Your contact details are used only to follow up on your submission and are never sold or shared. Your name (or organisation) is shown in the Acknowledgements only if you choose that when submitting."),
    tags$li("To ask about, correct or remove your submitted data, contact ", app_owner, " (", contact_link(), ").")
  )
)

# Modal shown at the start of every session; the app stays blocked until accepted
terms_modal <- function() modalDialog(
  title = "Before you use the Badger Burrow Classifier",
  size = "l", easyClose = FALSE, footer = actionButton("accept_terms", "I agree", class = "btn-primary"),
  div(class = "alert alert-warning",
      p(strong(screening_caveat_main), br(), strong(screening_caveat_eg)), p(strong(region_caveat))),
  div(style = "max-height: 45vh; overflow-y: auto; border: 1px solid #ddd; padding: 12px; border-radius: 6px;",
      disclaimer_ui(), terms_ui(), privacy_ui()),
  checkboxInput("terms_check",
    "I have read and agree to the Disclaimer, Terms of use and Privacy notice. I accept that I use this tool at my own risk.",
    width = "100%")
)
