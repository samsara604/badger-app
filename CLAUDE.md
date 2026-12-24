# Badger Burrow Classifier – Shiny App Spec

## Purpose
A Shiny app that lets field biologists and land managers enter measurements from a burrow and get a classification from the LDA in Symes et al. (2019) *Wildlife Biology* wlb.00528 (doi:10.2981/wlb.00528).

## Source of truth (verified 2026-12-03)
- Paper: `Proof Edits/WLB-W00528.pdf` (published version)
- Script: `Script/DenAnalysis_March2019-final-v3.R`, lines 1752–2015 (final LDA section)
- Data: `Script/Den2019Final.txt` → copied as `data/burrows_training.csv`
  - NOT `Den2019.txt`, which the script names: it has burrow id 82 entered twice (once SB, once WB) and gives SB n = 88 instead of the published 87.
  - Rows with missing values in any of the 10 candidate variables (incl. fanwidth, tree, X1mb) are dropped, as `na.omit()` did → n = 133 (NB 12, SB 87, WB 34), matching Table 4. The paper's "139 burrows" is the count before this step.

## The model
- Method: linear discriminant analysis, `MASS::lda()`
- Formula: `type ~ pergrass2 + entrance2 + fanlength2 + percwd2 + tlit2 + tcan + tshrub` (7 variables, matching Table 3; the script comment listing 6 is out of date)
- Saved as `model.rds` by `fit_model.R` (loaded once; never refit in the app)
- Groups: NB = natal, SB = summer, WB = winter
- Priors: proportional to training data (MASS default) → 0.09 / 0.65 / 0.26
- Preprocessing (in `R/prep.R`, shared by fitting, app and tests):

| Model term | Raw input | Transform |
|---|---|---|
| pergrass2 | % grass cover | x / 100 |
| entrance2 | no. of entrances | x / 10 |
| fanlength2 | max soil fan length (cm) | x / 1000 |
| percwd2 | % coarse woody debris | x / 100 |
| tlit2 | % litter cover | log(x + 1) / 10 |
| tcan | % canopy cover | asin(sqrt(x / 100)) |
| tshrub | % shrub cover | asin(sqrt(x / 100)) |

## Inputs
| Variable | Label | Units | Study min | Study max | How measured |
|---|---|---|---|---|---|
| pergrass | Grass cover | % | 0 | 98 | Visual ±5%, within 2 m |
| entrance | Number of entrances | count | 1 | 8 | Count all entrances |
| fanlength | Max. soil fan length | cm | 0 | 332 | Longest dimension of soil fan at main entrance |
| percwd | Coarse woody debris | % | 0 | 100 | Visual ±5%, debris >10 cm diameter, within 2 m |
| perlit | Litter cover | % | 0 | 75 | Visual ±5%, within 2 m |
| percan | Canopy cover | % | 0 | 90 | Visual ±5%, within 2 m |
| pershrub | Shrub cover | % | 0 | 65 | Visual ±5%, within 2 m |

Main entrance = the one with the largest soil fan. All cover variables were estimated in the same 2 m plot (confirmed by author).

## Outputs
1. Predicted class
2. Posterior probability for each class, bar chart
3. LD1/LD2 scores plotted over the 133 study burrows, coloured by ACTUAL type, no ellipses (author's decision: ellipses and the predicted-type view confused users)
4. Confidence note: "Low confidence" when the top posterior is below 60%
5. Plain-language interpretation with every result (single and batch):
   - Natal/winter → "Likely a long-term residence; prioritise" (27 of 37 such LOOCV calls correct)
   - Summer → "Probably transient, but NOT ruled out; not clearance to disturb" (19 of 96 summer calls were really residences)
6. Banner on the classify page: screening tool, not a definitive classification

Note: the paper's Figure 4 colours points by PREDICTED class (counts 12/96/25 = Table 4 predictions), which is why its groups look cleaner than the app's plot.

## Published performance (reproduced exactly by `fit_model.R`)
- Resubstitution 77% (NB 7/12, SB 78/87, WB 17/34); LOOCV 74% (NB 7, SB 77, WB 15)
- Cohen's kappa 0.51 (resub), 0.46 (LOOCV)
- Proportion of trace LD1 67%, LD2 33%

## Features
- Agree-before-use popup every session (disclaimer, terms, privacy; data contribution is optional); app blocked until accepted
- Single-burrow form with validation (errors for blanks/impossible values, warnings outside study range) and a one-click result CSV (inputs, prediction, probabilities, interpretation, caveats, citation); 'nothing stored' note on Classify and Batch tabs
- Batch mode: CSV upload/download, template download; every classified row's notes carry the screening-only and Cariboo-only caveats
- Field protocol tab + printable PDFs (`www/`, built by `tools/make_field_pdfs.py`): 2 m radius plot centred on main entrance, cover to nearest 5%
- Contribute data tab: one burrow or CSV; contributor details, date, lat/long (WGS84), measurements, confirmed type + evidence, permission checkbox; model prediction stored with each submission; contact details stored apart from burrow records (two tabs or sheets linked by batch_id); private Google Sheets (or local CSVs)
- About tab: method, study area, sample size, accuracy, how to use, limitations, citation
- Badger protections tab (`R/protections.R`): SARA (Endangered, Schedule 1; no residence description, so treat all burrows as protected and consult CWS/ECCC), BC Wildlife Act, FRPA wildlife habitat features (Kootenay Boundary order, 2018) and Identified Wildlife; sources linked; re-check before each release
- Terms & disclaimer tab; footer reminder on every page
- Acknowledgements (About tab): original study, opt-in data contributors (list kept by hand in `R/acknowledgements.R`), AI-use disclosure and citation of Claude (Anthropic). No AI credit in the footer (author's decision); disclosure states the model and research are the authors' own

## Required caveats (author's decision; must appear wherever results are shown)
- Screening tool only: not a definitive classification unless supported by other evidence
- Developed only for the Cariboo Region, BC; use elsewhere not advised
- Provided as is; use at own risk; authors not liable

## Validation (must pass before deploying)
- `Rscript fit_model.R` – stops unless Table 4 counts and accuracies reproduce
- `Rscript tests/validate.R` – app predictions match independently computed predictions for all 133 burrows

## Decisions
- Legal text in `R/legal.R` is a DRAFT (owner Stephen Symes, Alberta law); must be reviewed by a lawyer before public release. Contact email is never written whole anywhere (anti-spam); use `contact_link()`.
- Burrow locations are sensitive (species at risk): stored privately, never published at precise resolution, excluded from Git.
- Method: LDA only (author's decision). QDA is not used.
- Caveats are required everywhere a result is shown (author's decision). Performance numbers in the app are computed from the saved LOOCV table, not typed in.
- Priors: proportional to the study's burrow types (MASS default; the original script set no `prior` argument). Kept so the app reproduces the published results.

## Tech
- `app.R` + `R/prep.R`; `bslib`, `bsicons`, `ggplot2`, `MASS`
- `renv` to lock package versions
- Deploy to Posit Connect Cloud or shinyapps.io from GitHub
- Companion Quarto page in `site/`, on GitHub Pages

## Style
- Simple, mobile-friendly layout; plain-language labels; units next to every input

## Review log (2026-12-21, external AI review)
- Kept by decision: terms popup every session (liability); exact Table 4 checks in fit_model.R; no coordinate fuzzing (precision needed for validation; protected by access instead).
- Contribution dates: accept YYYY-MM-DD, YYYY/MM/DD, 15-Jul-2026, Jul 15 2026; reject day/month-ambiguous forms and implausible years.
- 2026-12-21: data contribution made OPTIONAL (author's decision, following review); terms version Draft 3.

## Maintainer notes (moved from README, 2026-12-23)
- Hosting: Posit Connect Cloud (free plan, public GitHub repo, auto-publish on push). Secrets: BADGER_GSHEET_ID, BADGER_CONTACTS_GSHEET_ID, BADGER_GSA_JSON (full key text). Locally use .Renviron (git-ignored).
- Google Sheets: tabs named exactly `burrows` and `contributors`; header rows = `burrow_cols` and `contributor_cols` in R/storage.R; share with the service account as Editor.
- Acknowledging contributors: copy `acknowledge_as` from contributor rows where acknowledge = TRUE into `data_contributors` in R/acknowledgements.R, then commit and push.
- Re-run rsconnect::writeManifest() after adding packages. 
