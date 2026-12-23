# Badger Burrow Classifier

Shiny app that screens North American badger burrows as natal, summer or winter using the LDA from Symes et al. (2019) *Wildlife Biology* wlb.00528. Developed for the Cariboo Region of British Columbia only.

## Files
| File | Purpose |
|---|---|
| `app.R` | The Shiny app |
| `R/prep.R` | Variable definitions, transformations and input checks |
| `R/legal.R` | **DRAFT** disclaimer, terms of use, privacy notice, and the agree-before-use popup |
| `R/protocol.R` | Field protocol tab text |
| `R/acknowledgements.R` | Acknowledgements, data-contributor list (edit by hand) and AI-use disclosure |
| `R/storage.R` | Where contributed data is saved (private Google Sheet, or a local file for testing) |
| `www/field_protocol.pdf`, `www/field_data_sheet.pdf` | Printable sheets (rebuild with `python tools/make_field_pdfs.py`) |
| `fit_model.R` | Fits the published LDA, checks it against the paper, saves `model.rds` |
| `data/burrows_training.csv` | The 133 study burrows (from `Den2019Final.txt`) |
| `tests/` | Expected prediction for every study burrow, and the check |
| `sheet_header_burrows.csv`, `sheet_header_contributors.csv` | Column names for the two Google Sheet tabs that store contributions |
| `site/index.qmd` | Companion web page |
| `CLAUDE.md` | Project spec |

## Before going public
1. **Check the details** at the top of `R/legal.R` (owner, contact email, governing law) and the study acknowledgements in `R/acknowledgements.R`. The contact email is stored in two parts and only assembled in the visitor's browser when clicked, to keep it away from spam bots.
2. **Have `R/legal.R` reviewed by a lawyer** (e.g. your employer's or university's legal counsel). It is a draft, not legal advice.
3. **Set up private storage for contributions** (below). On a hosted server, files the app writes are wiped on restart, so without this contributions are lost.

## Run it locally
```r
install.packages(c("shiny", "bslib", "bsicons", "ggplot2", "MASS", "renv", "googlesheets4"))
source("fit_model.R")        # must print "OK: model reproduces ..."
source("tests/validate.R")   # must print "OK: app predictions reproduce ..."
shiny::runApp()
```
Locally, contributions are saved to `submissions/burrows.csv` and `submissions/contributors.csv` (excluded from Git by `.gitignore`, because they contain locations and contact details).

## Store contributions in private Google Sheets
Contact details and burrow locations are stored apart, linked only by `batch_id`.
1. Create a private Google Sheet for burrow records. Rename its first tab to **burrows** and paste the line from `sheet_header_burrows.csv` into row 1.
2. Recommended: create a second private Sheet for contact details, with a tab named **contributors**, and paste the line from `sheet_header_contributors.csv` into row 1. (Or add a **contributors** tab to the first sheet.)
3. In Google Cloud Console: create a project, enable the **Google Sheets API**, create a **service account**, and download its JSON key.
4. Share each sheet with the service account's email address as **Editor**.
5. On the hosting service, add these secret environment variables:
   - `BADGER_GSHEET_ID` – the long ID in the burrows sheet's URL
   - `BADGER_CONTACTS_GSHEET_ID` – the contacts sheet's ID (leave unset if you used a tab in the first sheet)
   - `BADGER_GSA_JSON` – the entire contents of the JSON key (pasting the text is fine)
6. Never commit the JSON key to GitHub. Keep it outside the project folder, or name it `service-account-key.json` (excluded by `.gitignore`).
7. If saving fails on the live site, the reason is written to the app's **Logs** as `save_submissions failed: ...`.

## Acknowledging contributors
Contributors can opt in on the submission form. Periodically, copy the `acknowledge_as` text from rows in the **contributors** tab where `acknowledge` is TRUE into `data_contributors` in `R/acknowledgements.R`, then redeploy. Nothing is published automatically.


## Use of AI
Built with the assistance of Claude (Anthropic). Cite as: Anthropic. 2026. Claude (Opus 5.5) [Large language model]. https://www.anthropic.com/claude

## Deploy
1. `renv::init()` then `renv::snapshot()`.
2. Push the folder to a **private** GitHub repository (include `model.rds`).
3. Posit Connect Cloud → New content → Shiny → pick the repo and `app.R`; add the two secrets.
4. Render `site/index.qmd` with Quarto, paste the app URL into it, and publish on GitHub Pages.
