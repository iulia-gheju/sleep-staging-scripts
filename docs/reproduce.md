# How to reproduce the analysis

[Project](../README.md) · [Search history](search.md) · [Methods](methods.md)

## 1. Set up R

Use R 4.5.0 for the tested environment. Standard packages only: base, utils, stats, graphics, grDevices and tools. No package installation, API key, Python environment, Biblioshiny session or network connection is needed to run the scripts after download. Use an R installation with PNG support.

Download and extract the [project ZIP](https://github.com/iulia-gheju/sleep-staging-scripts/archive/refs/heads/main.zip) or clone the repository. In RStudio choose File → New Project → Existing Directory and select the directory containing `run.R`. Use the **Terminal** tab for the shell commands below. The **Console** alternative for the public run is `source("run.R")`.

## 2. Run the public version

```sh
Rscript --vanilla tests/check.R
Rscript --vanilla run.R public
```

The first command tests a small artificial dataset including a duplicate DOI, repeated title, missing metadata, missing citations and an isolated author. The second uses the five files in [aggregate](../aggregate). The expected console output is:

```text
public: 144 publications, 4687 citations, h = 32, g = 66
45 of 45 reference checks match. See output/public
```

Start with `output/public/checks.csv` and the four PNGs. The public run expands separate citation and team-size histograms, checks their totals against annual counts and calculates 25 indicators. It checks 20 year-specific values against the transcribed report. It plots, but cannot independently reconstruct, selection and keyword counts. The histograms cannot associate a paper's author count with its citations.

GitHub Actions repeats both commands in the R 4.5.0 container. To see the files without running R, open [Actions](https://github.com/iulia-gheju/sleep-staging-scripts/actions/workflows/check.yml), select a successful run and download **public-results** under Artifacts.

## 3. Prepare local inputs for a record-level reproduction

Only use exports you are authorized to process. Make a local directory named `data` at the project root. Both `data/` and `output/` are ignored by Git. Never place exports in the tracked aggregate or reference directories.

Use Scopus CSV with all available fields, especially citation information, bibliographic information, authors, affiliations, keywords and cited references. If starting with the workbooks, save the first sheet of each as UTF-8 comma-separated CSV. Preserve the header and quote fields containing commas; use semicolons within author and keyword lists. Keep IDs as text, not scientific notation. The workbook called 56 has 55 data rows because the header is not a record.

| Input | Data rows | Purpose |
|---|---:|---|
| Initial_bibliography.csv | 100 | Core export; the original first header `fg` is accepted as Authors |
| 56.csv | 55 | Additional metadata and records |
| 60.csv | 59 | Additional metadata and records |
| 62.csv | 61 | Additional metadata and records |
| Updated_bibliography.csv | 174 | Alternative consolidated input, not a fifth export |
| Selected_bibliography_45.csv | 45 | Optional shortlist only, never appended to the corpus |

Mandatory headers: `Title`, `Year`, `Document Type`, `Source title`, `Cited by`, `Author(s) ID` and at least one usable `DOI` or `EID` per row. Optional: `Author full names`, `Author Keywords`, `Index Keywords`, `References`, `Affiliations`, `Language of Original Document`. The richer consolidated CSV has 45 columns. A basic 20-column merge cannot recover the missing keywords and affiliations.

## 4. Choose one private route

Reconstruct from the four original files:

```sh
Rscript --vanilla run.R exports data
```

Or use the previously consolidated file:

```sh
Rscript --vanilla run.R merged data/Updated_bibliography.csv
```

For differently named exports, pass two or more paths explicitly, in order of precedence:

```sh
Rscript --vanilla run.R exports data/Initial_bibliography.csv data/56.csv data/60.csv data/62.csv
```

Put the optional shortlist beside the first input file. For strict snapshot verification in RStudio, run the following in the Console:

```r
Sys.setenv(STRICT = "1")
system2(file.path(R.home("bin"), "Rscript"),
        c("--vanilla", "run.R", "exports", "data"))
```

On the archived inputs both private routes give 70 matching checks. The selection figure starts at 275 rows for the four files and at 174 for the consolidated file. An already filtered input starts at its own row count.

## 5. Inspect and compare

Results go to `output/public`, `output/exports` or `output/merged`. Each mode replaces its previous generated files. Save prior results elsewhere before running a new search.

- `session.txt`: R version, platform and locale. Private `inputs.csv`: file names, row counts and local MD5 checksums.
- `selection.csv` and `title_review.csv`: check the flow and ambiguous titles first.
- `checks.csv`: observed and expected figures. A fresh export can differ legitimately. The public run always fails on a mismatch. Private runs report drift and fail on mismatches when STRICT=1.
- `evidence_check.csv` and optional `shortlist.csv`: check the eight cited comparisons and the separate candidate count. These checks are additional to the 70 benchmark rows.

When both routes are available, compare the actual eligible records in the R console:

```r
a <- read.csv("output/exports/eligible.csv")
b <- read.csv("output/merged/eligible.csv")
stopifnot(nrow(a) == 144, nrow(b) == 144, setequal(a$EID, b$EID))
```

The tracked aggregate files were taken from the verified four-export run: annual, citations, team_sizes, selection and top_keywords. Keep the original benchmark fixed when comparing new searches. The [methods guide](methods.md) explains what each measure can establish.
