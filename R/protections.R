# "Badger protections" tab.
# Summary of legal protections, checked against government sources on 2026-12-03.
# Laws and orders change: re-check the sources below before each release.

protections_reviewed <- "December 2026"

more_info_url   <- "https://badgers.bc.ca"
report_info_url <- "https://badgers.bc.ca/report-a-badger/"

more_info_box <- function() div(class = "alert alert-info",
  strong("More information: "),
  a("Badgers in BC (badgers.bc.ca)", href = more_info_url, target = "_blank"),
  " has information on badgers, their burrows and their conservation in British Columbia, from the work of the jeffersonii Badger Recovery Team. You can also ",
  a("report a badger sighting", href = report_info_url, target = "_blank"), " there.")

protections_ui <- function() tagList(
  div(class = "alert alert-danger",
      h5("Treat every badger burrow as protected"),
      p(class = "mb-0",
        "No residence description has been published for this species under the federal ",
        em("Species at Risk Act"), ". Until one is, every badger burrow should be treated as a potential residence: ",
        strong("avoid disturbing it, and discuss any proposed activity near a burrow with the Canadian Wildlife Service "),
        strong("(Environment and Climate Change Canada) and the Province of British Columbia before you start."),
        " A result from this tool, including 'summer burrow', is never clearance to disturb a burrow.")),

  more_info_box(),

  h4("Status"),
  p("The ", em("jeffersonii"), " subspecies of American badger (", em("Taxidea taxus jeffersonii"), ") is listed as ",
    strong("Endangered"), " in Canada. Its Western and Eastern populations are listed separately on Schedule 1 of the ",
    em("Species at Risk Act"), " (2018)."),

  h4("Species at Risk Act (federal)"),
  tags$ul(
    tags$li("It is an offence to kill, harm, harass, capture or take an individual of a listed endangered species, or to damage or destroy its residence. These prohibitions apply directly on federal lands, and can be extended to other lands by federal order."),
    tags$li("The 2023 federal recovery strategy identifies critical habitat for the badger, and lists ", strong("active dens, wherever they occur"),
            ", as a feature of core critical habitat. Identified critical habitat must be protected under the Act."),
    tags$li("No residence description has been published, so there is no federal guidance yet on which burrows count as residences. Consult the Canadian Wildlife Service / ECCC.")
  ),

  h4("Wildlife Act (British Columbia)"),
  tags$ul(
    tags$li("Badgers are protected from capture and killing. Hunting and trapping are not permitted in British Columbia."),
    tags$li("'harass' includes worry, exhaust, fatigue, annoy, plague, pester, tease or torment"),
     tags$li("'Hunt' is defined broadly: chasing, pursuing, following, stalking or lying in wait for wildlife. Because there is no open season for badgers, doing so is an offence."),
    tags$li("It is an offence to herd or harass wildlife using a motor vehicle, aircraft, boat or other mechanical device (s. 27). Under the Act, 'harass' includes to worry, exhaust, fatigue, annoy, plague, pester, tease or torment.")
  ),
  p(strong("Do not chase, pursue, follow, harass or otherwise disturb badgers or their burrows."),
    " Disturbing or harassing a badger, or damaging its burrow, can also be an offence under the federal ",
    em("Species at Risk Act"), " (above)."),
  

  h4("Forest and Range Practices Act (British Columbia)"),
  tags$ul(
    tags$li(strong("Kootenay Boundary Region: "), "American badger burrows are designated ", strong("wildlife habitat features"),
            " under the Kootenay Boundary Wildlife Habitat Features Order (Government Actions Regulation, effective July 1, 2018). Forest and range practices must not damage or render ineffective a badger burrow that shows evidence of use."),
    tags$li(strong("Across its B.C. range: "), "the badger is Identified Wildlife under the Identified Wildlife Management Strategy, and Wildlife Habitat Areas may be established to protect its habitat from forest and range activities.")
  ),

  h4("Sources"),
  tags$ul(
    tags$li(a("Recovery Strategy for the American Badger, jeffersonii subspecies, Western and Eastern populations (ECCC, 2023)",
              href = "https://www.canada.ca/en/environment-climate-change/services/species-risk-public-registry/recovery-strategies/american-badger-west-east-2023.html", target = "_blank")),
    tags$li(a("Kootenay Boundary Wildlife Habitat Features Order (Government of B.C.)",
              href = "https://www2.gov.bc.ca/Kootenay-Boundary-Wildlife-Habitat-Features-Order", target = "_blank")),
    tags$li(a("Wildlife Habitat Features Field Guide, Kootenay Boundary (Government of B.C., 2019)",
              href = "https://www2.gov.bc.ca/assets/gov/environment/natural-resource-policy-legislation/legislation-regulation/frpa-pac/wildlife-habitat-features/whf_field_guide_kootenay_boundary_intro.pdf", target = "_blank")),
    tags$li(a("Identified Wildlife Management Strategy account: Badger (Government of B.C.)",
              href = "https://www.env.gov.bc.ca/wld/frpa/iwms/documents/Mammals/m_badger.pdf", target = "_blank"))
  ),

  p(class = "small text-muted mt-3",
    "This is a plain-language summary for information only, last reviewed ", protections_reviewed,
    ". It is not legal advice and may not reflect later changes to laws, orders or species status. ",
    "Check the current legislation and contact the relevant authorities before any activity that could affect a badger or its burrow.")
)
