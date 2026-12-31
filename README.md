# Evaluating the contribution of EOG and EMG to EEG-based sleep-stage classification

Iulia Maria Gheju · West University of Timișoara

[![R replication](https://github.com/iulia-gheju/sleep-staging-scripts/actions/workflows/check.yml/badge.svg)](https://github.com/iulia-gheju/sleep-staging-scripts/actions/workflows/check.yml)

This R project reproduces a bibliometric investigation of **144 publications from 2015–2024**. The research question behind it is which EEG-only sleep-stage errors might be corrected, or introduced, when eye-movement (EOG) and muscle (EMG) signals are added. The unit analyzed here is a publication. The scripts do not train a sleep classifier.

## OpenRefine, Bibliometrix and TikZ

The [curated study guide](docs/curated.md) covers the updated investigation. Two snapshots are kept separate: the original bibliographic audit and a rerun on the same records after OpenRefine cleaning. Both contain **144 papers, 571 distinct Scopus author IDs and 4,687 citations**.

- [Reapply the five OpenRefine operations](openrefine/cleaning.md) to a local copy of the merged Scopus file.
- [Run the curated analysis](docs/curated.md#run-the-analysis) with R 4.5.0 and Bibliometrix 5.6.0. This needs record-level data.
- [Build the seven-page figure set](docs/curated.md#build-the-figures) with XeLaTeX from [figures.tex](figures.tex). The [plot data](aggregate/plots/) are public. No Scopus access is needed for rendering.
- [Reproducibility section for the paper](tikz/reproducibility.tex) · [Workflow source](tikz/workflow.tex) · [Selection flow](tikz/selection.tex) · [Analysis workflow](tikz/analysis.tex)

Cleaning reduced the number of distinct author keywords from 260 to 245. The number of papers mentioning EEG, EOG and EMG in author keywords changed from 14, 12 and 8 to 27, 22 and 13, respectively. These counts describe terminology, not signal usage confirmed by reading the papers.

### What each script does

| Script | Responsibility |
|---|---|
| [run.R](run.R) | Selects inputs, runs the analysis and compares the output against the appropriate snapshot. |
| [import.R](R/import.R) | Reads Scopus fields as text, merges on identifiers and filters eligibility. |
| [convert.R](R/convert.R) | Writes tagged plaintext and verifies the Bibliometrix import against Scopus identifiers, years and citations. |
| [bibliometrix_analysis.R](R/bibliometrix_analysis.R) | Runs performance analysis, networks, thematic maps and cross-period term matching. |
| [metrics.R](R/metrics.R) | Computes annual totals, citation indices, author credit and co-authorship. |
| [synthesis.R](R/synthesis.R) | Counts terms, sources and affiliations and builds independent reference and keyword analyses. |
| [figures.R](R/figures.R) | Produces the original base-R preview graphics. |
| [export_plot_data.R](R/export_plot_data.R) | Exports 13 aggregate tables for the [PGFPlots templates](tikz/figures/). |

## Run the original snapshot without Scopus

Download [the repository ZIP](https://github.com/iulia-gheju/sleep-staging-scripts/archive/refs/heads/main.zip), extract it, open a terminal in the folder containing `run.R`, and run:

```sh
Rscript --vanilla run.R public
```

Tested with R 4.5.0 on Debian 13. Only the standard R distribution is needed. From RStudio, open the repository as a project and run `source("run.R")` in the console for the default public analysis.

Open `output/public/checks.csv` for the expected and observed values or `output/public/production.png` for the publication trend. The [Actions runs](https://github.com/iulia-gheju/sleep-staging-scripts/actions/workflows/check.yml) also provide a downloadable **public-results** artifact on success.

| Input | What the scripts do | Snapshot checks |
|---|---|---:|
| Public summaries in this repository | Recalculate publication, citation and team-size indicators; plot saved keyword and selection summaries | 45 |
| Four private exports | Deduplicate, filter and calculate metrics, ranked tables and networks from records | 70 |
| Private consolidated CSV | Apply the same eligibility rules and analyses to the existing merge | 70 |

The public counts are aggregate distributions. They do not contain abstracts, author IDs or reference lists. Rebuilding the author graph, keywords and reference links requires authorized local data. The [run guide](docs/reproduce.md) explains both routes.

## Original results at a glance

| Indicator | Result |
|---|---:|
| Papers in 2015–2019 / 2020–2024 | 35 / 109 |
| Articles / conference papers / book chapters | 87 / 51 / 6 |
| Sources / distinct Scopus author IDs | 98 / 571 |
| Citations / mean / median | 4,687 / 32.55 / 10.5 |
| Share of citations held by the ten most cited papers | 53.30% |
| Corpus h-index / g-index / i10 | 32 / 66 / 73 |
| Co-authored papers / distinct co-author pairs | 143 / 1,557 |

Publication volume peaked in 2024 (31 papers). Papers published in 2018 accumulated the most citations (1,217). The two rankings answer different questions. Citations are a snapshot and recent papers have had less time to accumulate them.

## Guide to the supplementary materials

- [Search history and record selection](docs/search.md): four queries, filters, PRISMA items, the 174/175 audit and final count of 144.
- [Run and verify the analysis](docs/reproduce.md): prepare CSV files, run R and interpret discrepancies.
- [Methods and output dictionary](docs/methods.md): definitions, calculations, network settings, figure descriptions and limitations.
- [Evidence and reading priorities](docs/evidence.md): how to interpret the results alongside eight comparisons from Table II.
- [Full expected values](reference/expected.csv) and [annual benchmark](reference/annual.csv).

The original work used OpenRefine, R and Biblioshiny. The R code reproduces the quantitative results independently; exploratory maps use documented settings rather than an undocumented GUI session.
