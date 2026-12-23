# Where contributed data is stored.
#
# Contact details and burrow records are kept apart: burrow rows (with
# locations) hold no name or email, and contributor rows hold no locations.
# The two are linked only by `batch_id`.
#
# Hosted (Posit Connect Cloud / shinyapps.io): files written by the app are
# wiped on every restart, so contributions go to PRIVATE Google Sheets.
#   Secrets (environment variables) on the host:
#     BADGER_GSHEET_ID           – sheet for burrow records; needs a tab named "burrows"
#     BADGER_CONTACTS_GSHEET_ID  – (optional, recommended) a SEPARATE sheet for contact
#                                  details, with a tab named "contributors". If unset,
#                                  a "contributors" tab in the burrows sheet is used.
#     BADGER_GSA_JSON            – the Google service account's JSON key. Either the
#                                  full JSON text or a path to the key file works:
#                                  googlesheets4::gs4_auth(path =) accepts both.
#   Share each sheet with the service account's email as an Editor.
#   Row 1 of each tab must hold the column names below (copy them from
#   sheet_header_burrows.csv and sheet_header_contributors.csv).
#
# Local testing: with those variables unset, rows go to
# submissions/burrows.csv and submissions/contributors.csv.

burrow_cols <- c(
  "submission_id", "batch_id", "submitted_utc",
  "burrow_id", "date_measured", "latitude", "longitude", "gps_accuracy_m",
  "pergrass", "entrance", "fanlength", "percwd", "perlit", "percan", "pershrub",
  "confirmed_type", "evidence", "notes",
  "model_prediction", "prob_NB", "prob_SB", "prob_WB"
)

contributor_cols <- c(
  "batch_id", "submitted_utc", "terms_version",
  "contributor_name", "contributor_email", "organisation", "n_burrows",
  "permission_confirmed", "acknowledge", "acknowledge_as"
)

storage_mode <- function() {
  if (nzchar(Sys.getenv("BADGER_GSHEET_ID")) && nzchar(Sys.getenv("BADGER_GSA_JSON"))) "gsheet" else "local"
}

# Checked once at startup so a misconfigured server is obvious in the logs
if (storage_mode() == "gsheet" && !requireNamespace("googlesheets4", quietly = TRUE))
  warning("BADGER_GSHEET_ID is set but the googlesheets4 package is not installed; ",
          "contributions cannot be saved. Install it and re-run rsconnect::writeManifest().")

.append_local <- function(df, name) {
  dir.create("submissions", showWarnings = FALSE)
  f <- file.path("submissions", paste0(name, ".csv"))
  write.table(df, f, sep = ",", row.names = FALSE, qmethod = "double",
              col.names = !file.exists(f), append = file.exists(f))
}

.gs4_ready <- function() {
  if (!requireNamespace("googlesheets4", quietly = TRUE))
    stop("googlesheets4 is not installed on the server.")
  if (!googlesheets4::gs4_has_token())
    googlesheets4::gs4_auth(path = Sys.getenv("BADGER_GSA_JSON"))
  invisible(TRUE)
}

# Saves one submission: `burrows` (one row per burrow) and `contributor` (one row)
save_submissions <- function(burrows, contributor) {
  burrows     <- burrows[, burrow_cols]
  contributor <- contributor[, contributor_cols]
  tryCatch({
    if (storage_mode() == "gsheet") {
      .gs4_ready()
      burrow_sheet  <- Sys.getenv("BADGER_GSHEET_ID")
      contact_sheet <- Sys.getenv("BADGER_CONTACTS_GSHEET_ID", unset = burrow_sheet)
      if (!nzchar(contact_sheet)) contact_sheet <- burrow_sheet
      googlesheets4::sheet_append(burrow_sheet,  burrows,     sheet = "burrows")
      googlesheets4::sheet_append(contact_sheet, contributor, sheet = "contributors")
    } else {
      .append_local(burrows, "burrows")
      .append_local(contributor, "contributors")
    }
    list(ok = TRUE)
  }, error = function(e) {
    message("save_submissions failed: ", conditionMessage(e))   # appears in the host's logs
    list(ok = FALSE, msg = conditionMessage(e))
  })
}
