# Badger Burrow Classifier

A screening tool that estimates whether a North American badger (*Taxidea taxus jeffersonii*) burrow is a **natal**, **summer** or **winter** burrow from seven field measurements. It applies the linear discriminant analysis published in:

> Symes, S. A., Klafki, R., Packham, R. and Larsen, K. W. 2019. Discriminating different-purpose burrows of the North American badger *Taxidea taxus*. *Wildlife Biology* 2019: wlb.00528. https://doi.org/10.2981/wlb.00528

**Use the app:** [https://connect.posit.cloud/samsara604/content/01a2a3d4-8b95-95b8-d36c-de7480c0c34c]

> **Screening tool only.** Do not treat a result as a definitive classification unless it is supported by other evidence (e.g. telemetry, remote camera, seasonal occupancy).
> **Developed only for the Cariboo Region of British Columbia, Canada.** Use elsewhere is not advised.
> Badgers and their burrows are legally protected. Treat every badger burrow as protected and consult the Canadian Wildlife Service (ECCC) and the Province of B.C. before any activity near one.

## What it does
- **Classify a burrow:** enter grass, coarse woody debris, litter, canopy and shrub cover, number of entrances and maximum soil fan length; get the most likely burrow type, the probability of each type, and where the burrow sits among the study burrows.
- **Batch:** upload a CSV of many burrows and download the results.
- **Field protocol:** how to take the measurements, with a printable protocol and field data sheet.
- **Badger protections:** a plain-language summary of federal and provincial protections.
- **Contribute data (optional):** submit measurements and locations, ideally from burrows of confirmed type, to help test and improve the model. Submissions are stored privately; locations are never published.

Nothing entered on the Classify or Batch tabs is stored.

## The model
- Linear discriminant analysis (`MASS::lda`) on 133 burrows (natal 12, summer 87, winter 34) used by 16 radio-collared badgers in the Cariboo Region, 2009–2011.
- Priors proportional to the study's mix of burrow types, so results lean toward "summer".
- Leave-one-out cross-validation: 74% correct overall; Cohen's kappa 0.46 (moderate agreement). Summer 89%, natal 58%, winter 44%.
- The app reproduces the published results exactly: `fit_model.R` stops unless the paper's Table 4 counts and accuracies are matched, and `tests/validate.R` checks the app's prediction for every study burrow.

See the app's **About** tab for full accuracy figures and limitations.

## Run it yourself
Requires R (a current release) and these packages:
```r
install.packages(c("shiny", "bslib", "bsicons", "ggplot2", "MASS", "googlesheets4"))
source("fit_model.R")        # fits the model and prints "OK: model reproduces ..."
source("tests/validate.R")   # prints "OK: app predictions reproduce ..."
shiny::runApp()
```
Run locally without Google settings, contributions are saved to a `submissions/` folder on your computer (excluded from Git).

## Project files
| File | Purpose |
|---|---|
| `app.R` | The Shiny app |
| `R/prep.R` | Input variables, transformations and input checks |
| `R/legal.R` | Disclaimer, terms of use and privacy notice |
| `R/protections.R` | Badger protections tab |
| `R/protocol.R` | Field protocol tab |
| `R/acknowledgements.R` | Acknowledgements and use of AI |
| `R/storage.R` | Where optional contributions are stored |
| `fit_model.R` | Fits the published model and saves `model.rds` |
| `data/burrows_training.csv` | Measurements for the 133 study burrows (no locations) |
| `tests/` | Expected prediction for every study burrow, and the check |
| `www/` | Printable field protocol and data sheet |
| `site/index.qmd` | Companion web page |

## Disclaimer
Provided "as is", for information and research purposes only, without warranty of any kind. Results are a screening aid and must not be the sole basis for any decision. Users are solely responsible for how they use the tool and its results. See the app's **Terms & disclaimer** tab for the full terms.

## Acknowledgements
Field work was supported by Jonquil Crosby, Cara Lamont, Michael Packham, Hamish Nicolson, Kayla Straume, Cristen Symes, Nicole Heim, Melvin Louis and the Canoe Creek First Nation. Funding and support came from the B.C. Ministry of Transportation and Infrastructure, the B.C. Ministry of Environment, the Natural Sciences and Engineering Research Council of Canada and the Habitat Conservation Trust Fund.

## Use of AI
The model, field data and research are the work of Symes et al. (2019); AI had no role in them. This app and its supporting documents were developed with the assistance of Claude, an AI model made by Anthropic. Claude helped write the app code and draft the text, and verified the app against the original research: it reproduced the published model from the study data and checked every prediction against the paper's results. Stephen Symes reviewed the work and is responsible for the app and its content.

Anthropic. 2026. Claude (Opus 5.5) [Large language model]. https://www.anthropic.com/claude

## Contact
Stephen Symes. Use the contact link on the app's **Terms & disclaimer** tab.

For more on badgers in British Columbia, visit [badgers.bc.ca](https://badgers.bc.ca).
