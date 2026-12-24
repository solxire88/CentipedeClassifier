<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="app/frontend/public/brand/centipede-C-segments-sharp-white-horizontal.svg">
    <img src="app/frontend/public/brand/centipede-C-segments-sharp-black-horizontal.svg" alt="CentipedeClassifier" width="440">
  </picture>
</p>

<h3 align="center">Read a drug's class from its broken pieces.</h3>

<p align="center">
  Semi-supervised classification of drugs from DART-MS spectra,<br>
  with a confidence score and the option to abstain.
</p>

<p align="center">
  <img alt="Python" src="https://img.shields.io/badge/python-3.10-3776AB?logo=python&logoColor=white">
  <img alt="scikit-learn" src="https://img.shields.io/badge/scikit--learn-1.5-F7931E?logo=scikitlearn&logoColor=white">
  <img alt="FastAPI" src="https://img.shields.io/badge/FastAPI-backend-009688?logo=fastapi&logoColor=white">
  <img alt="Next.js" src="https://img.shields.io/badge/Next.js-16-000000?logo=nextdotjs&logoColor=white">
</p>

<p align="center">
  <a href="https://centipedeclassifier.vercel.app"><b>Live demo</b></a> ·
  <a href="#using-the-app">Use it</a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#results">Results</a> ·
  <a href="#run-it">Run it</a> ·
  <a href="report/CentipedeClassifier_Report.pdf">Report</a> ·
  <a href="report/CentipedeClassifier_Slides.pdf">Slides</a>
</p>

<p align="center">
  <a href="https://centipedeclassifier.vercel.app"><img src="assets/landing.png" alt="The CentipedeClassifier landing page" width="900"></a>
</p>

## What it does

A mass spectrum is a fingerprint of the pieces a molecule breaks into. CentipedeClassifier takes the spectra of an unknown compound, measured at three fragmentation levels, and suggests its **chemical family** (19) and **drug class** (7: stimulant, depressant, opioid, cannabinoid, psychedelic, dissociative, other). Every prediction comes with a confidence, and below a threshold the model **abstains** instead of guessing.

Only a minority of the library could be labeled, so the model learns from both labeled and unlabeled spectra with **self-training**, a semi-supervised method.

## Using the app

Open **[centipedeclassifier.vercel.app](https://centipedeclassifier.vercel.app)** and go to **Classify**. The model may take up to a minute to wake up on the first visit.

1. **Pick a model.** The recommended one (self-training) is selected.
2. **Give it a compound.** Either press **Load from library**, or type the precursor m/z ([M+H]⁺, from 50 to below 650) and paste the LOW, MID and HIGH peak lists, one `m/z intensity` pair per line.
3. **Press Classify.** You get the class, the family and the confidence, or "uncertain" when the confidence is under the model's threshold.

<p align="center">
  <img src="assets/classify.png" alt="A prediction on the Classify page: opioid, nitazene family, with the class probabilities" width="780">
</p>

The other pages let you look around the data:

| Page | What is there |
|---|---|
| **Library** | All 1,570 compounds, searchable, each with its spectra and 2D/3D structure |
| **Map** | Every compound placed by the similarity of its spectrum |
| **Results** | The tables and figures behind the scores |
| **Science** | Each step of the method, with interactive figures |

<p align="center">
  <img src="docs/images/app-compound.png" alt="The library page of fentanyl: cleaned HIGH spectrum and 3D structure" width="49%">
  <img src="docs/images/app-map.png" alt="The map: compounds coloured by class, unlabeled ones in grey" width="49%">
</p>

## How it works

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="docs/images/pipeline-light.svg">
    <img src="docs/images/pipeline-dark.svg" alt="Pipeline: three spectra and the precursor m/z are cleaned, turned into 3,929 features, classified by self-training into 19 families and 7 classes, with an option to abstain" width="900">
  </picture>
</p>

| Feature group | Features |
|---|---|
| Spectra: three levels of 650 one-unit m/z bins, and the precursor m/z | 1,951 |
| A. Mass defect, nitrogen rule, Kendrick defect, fragment defect | 6 |
| B. Candidate molecular formula from the precursor mass (weighted atom counts, double-bond equivalents) | 10 |
| C. Neutral losses (precursor m/z minus fragment m/z), three levels of 650 bins | 1,950 |
| D. Spectrum summaries (peak count, base peak, share above half the precursor, intact ion) | 12 |

<p align="center">
  <img src="assets/science.png" alt="The cleaning stepper on the Science page" width="780">
</p>

## Architecture

The notebooks do the training once; the app only loads what they produced.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="docs/images/architecture-light.svg">
    <img src="docs/images/architecture-dark.svg" alt="Architecture: notebooks produce models and tables, an export script prepares the app data, a FastAPI backend serves predictions to a Next.js frontend" width="900">
  </picture>
</p>

`app/backend/features.py` repeats the cleaning and feature steps of notebooks 01 and 02 with numpy, so a pasted spectrum is turned into the same 3,929 numbers the models were trained on. `scripts/check_app_features.py` checks this against the notebooks' matrix.

## Results

Evaluated with grouped cross-validation (compounds are grouped by structural similarity and a group is never split) and a holdout set scored once at the very end.

| | |
|---|---|
| Holdout macro-F1 over the six drug classes | **0.80** (95% bootstrap interval 0.70 to 0.87, 126 compounds) |
| Cross-validation macro-F1 | 0.81 ± 0.01 (5 folds × 3 repeats) |
| Holdout accuracy, 7 classes / 19 families | 0.75 / 0.73 |
| Abstains below a confidence of 0.45 | 19% of the holdout; 83% of the answered ones are right |
| Majority-class baseline | 0.06 |

The four semi-supervised methods that were compared (best setting of each, cross-validation macro-F1 over the six drug classes):

| Method | Macro-F1 |
|---|---|
| Self-training with logistic regression (final model) | 0.806 ± 0.013 |
| Co-training on two views of the features | 0.798 ± 0.008 |
| Label spreading | 0.691 ± 0.004 |
| Cluster, then label | 0.587 ± 0.048 |

More labels help: the final model scores 0.48, 0.59, 0.72 and 0.81 with 10%, 20%, 50% and all of the training labels.

<p align="center">
  <img src="reports/figures/06_holdout_confusion.png" alt="Holdout confusion matrix over the seven classes" width="49%">
  <img src="reports/figures/05_label_fractions.png" alt="Cross-validation score of the four methods with 10, 20, 50 and 100 percent of the labels" width="49%">
</p>
<p align="center"><sub>Left: holdout confusion matrix of the final model. Right: score of each method as labels are added.</sub></p>

## Evaluation protocol

- **Unit of splitting: the compound.** A compound has three spectra and many have near-identical analogs, so compounds are grouped by structural similarity (Morgan fingerprints, Tanimoto, Butina clustering, cutoff chosen per family) and a whole group goes to one side.
- **Holdout:** 20% of the labeled compounds are set aside first and scored once, after the model, the features and the threshold were fixed.
- **Model selection:** grouped 5-fold cross-validation repeated 3 times on the rest; the unlabeled pool never contains a test compound.
- **Threshold:** the lowest confidence at which at least 85% of the answered compounds are right in cross-validation while at least 60% are answered.

<p align="center">
  <img src="assets/results.png" alt="The holdout exam on the Results page" width="780">
</p>

## Scope and limits

- It is a screening aid: a prediction is a ranked hypothesis, and identification still needs confirmation with reference methods.
- It reads positive-mode DART-MS spectra measured at the library's LOW, MID and HIGH levels.
- Compounds outside the 19 families, including ordinary medicines that resemble drugs, are handled less reliably: a class hidden from training is flagged as uncertain only 32% of the time, against 22% for normal predictions. The heterogeneous "other" class reaches 72% recall at 46% precision.
- The labels are hand-curated by one person; the holdout has 126 compounds, so the intervals are wide.

The Results page of the app shows every table and figure behind these numbers.

## Repository

```
notebooks/    01 prepare data · 02 exact-mass features · 03 labels · 04 split · 05 train and compare · 06 final model
data/labels/  the hand-checked labels, the family-to-class table, the split
models/       the four trained semi-supervised models (scikit-learn 1.5.2)
reports/      tables/ and figures/ written by the notebooks
scripts/      export_app_data.py (data for the app) · check_app_features.py (app features against the notebooks)
app/backend   FastAPI service: loads the models, builds the same 3,929 features, serves predictions
app/frontend  Next.js app: landing page, classifier, library, map, results, science
report/       project report and defence slides (PDF)
assets/       app screenshots
docs/images/  diagrams and screenshots used in this README
render.yaml   Render blueprint for the backend
```

## Run it

**Data.** The NIST DART-MS Forensics Database ("Locust" library, positive mode, helium, SDF) is not redistributed here. Download it from [data.gov](https://catalog.data.gov/dataset/nist-dart-ms-forensics-database-is-cid) (released under the [NIST open licence](https://www.nist.gov/open/license)) and put `HePos_Locust.SDF` in `data/raw/locust/`.

**Notebooks.**

```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
jupyter lab            # run notebooks/01 to 06 in order (05 takes about half an hour on 4 cores)
```

**App.**

```bash
python scripts/export_app_data.py                     # writes app/backend/data from the notebooks' outputs

cd app/backend
python -m venv .venv && .venv/bin/pip install -r requirements.txt
.venv/bin/uvicorn main:app --port 8000                # backend on :8000

cd ../frontend
npm install && npm run dev                            # frontend on :3000
```

The backend needs scikit-learn 1.5.2, the version that wrote the saved models. `scripts/check_app_features.py` confirms that the app builds exactly the notebook's features for all 1,570 compounds.

## Credits

Spectra and structures: [NIST DART-MS Forensics Database](https://catalog.data.gov/dataset/nist-dart-ms-forensics-database-is-cid) ("Locust" library, in-source CID). NIST is not affiliated with this project.

A machine-learning mini project for the Machine Learning course at ESI-SBA, by [solxire](https://solxire.dev).

## Run the API with Docker

The image holds the backend code and the trained models. It does not hold the NIST-derived data, so first create `app/backend/data/` with `scripts/export_app_data.py` (see the run steps in this README), then mount it:

```bash
docker run --rm -p 8000:8000 \
  -v "$PWD/app/backend/data:/app/app/backend/data:ro" \
  ghcr.io/solxire88/centipedeclassifier-api:1.0.0
```

The API is then at `http://localhost:8000` (`/health` to check it).

## License

The code is released under the [MIT License](LICENSE). The NIST data has its own terms, linked above.
