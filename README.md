# Evaluating the contribution of EOG and EMG to EEG-based sleep-stage classification

Iulia Maria Gheju · West University of Timișoara

[![R replication](https://github.com/iulia-gheju/sleep-staging-scripts/actions/workflows/check.yml/badge.svg)](https://github.com/iulia-gheju/sleep-staging-scripts/actions/workflows/check.yml)

This R project reproduces a bibliometric investigation of **144 publications from 2015–2024**. The research question behind it is which EEG-only sleep-stage errors might be corrected, or introduced, when eye-movement (EOG) and muscle (EMG) signals are added. The unit analyzed here is a publication. The scripts do not train a sleep classifier.

## Run it without Scopus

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

## Results at a glance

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

This is a new R implementation of the analyses in *Bibliographic investigation* (sections 1–14) and *Evaluating the Contribution of EOG and EMG to EEG-Based Sleep-Stage Classification* (sections II–IV). The original work used OpenRefine, Python and Biblioshiny. The R code reproduces the quantitative results independently; exploratory maps use documented settings rather than an undocumented GUI session.
