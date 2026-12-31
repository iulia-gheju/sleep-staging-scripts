# Reproducing the curated investigation

[Searches and eligibility](search.md) · [OpenRefine](../openrefine/cleaning.md) · [Original analysis](reproduce.md) · [Methods](methods.md)

Use the repository root as the working directory. To redraw the figures without Scopus, skip to [Build the figures](#build-the-figures). The public aggregate run does not download papers or reconstruct record-level analyses.

## Run the analysis

1. Start with the saved merged CSV containing all 174 records and their metadata. Keep it as `data/Updated_bibliography.csv`. The original four-export audit is documented separately. If using a fresh search, log its date, complete search strings, filters, counts and discrepancies.
2. Follow the [OpenRefine instructions](../openrefine/cleaning.md). Export to `data/curated.csv`. Do not replace the input. All records must retain their identifiers and citation fields.
3. Use R 4.5.0 with PNG support and Bibliometrix 5.6.0. In the R console, install once:

```r
install.packages("bibliometrix", repos = "https://cloud.r-project.org")
packageVersion("bibliometrix")
```

For the exact tested version if CRAN has changed, use `remotes::install_version("bibliometrix", version="5.6.0", upgrade="never")` after installing remotes. See [tested session](session.txt) for dependency versions. The original modes still need only standard R.

4. In a terminal, run:

```sh
Rscript --vanilla run.R curated data/curated.csv
Rscript --vanilla tests/curated.R data/Updated_bibliography.csv data/curated.csv
```

Replace the second path with `data/curated.tsv` wherever appropriate. The second command validates the original snapshot, not an arbitrary new search. Check `output/curated/checks.csv` for differences. Set environment variable STRICT to 1 to make any mismatch stop the run.

## What happens in R

1. **Validate and select.** Read UTF-8 fields as text. Check EIDs/DOIs, dates and citation counts. Remove duplicates, then apply the date, type and known-language rules. The saved merge excludes eight pre-2015 and 22 post-2024 records. No further type or language exclusions were required. Missing language is unknown.
2. **Convert.** Write `records.txt` with PT/ER boundaries and a final EF. AU/AF are names, TI title, SO outlet, PY year, TC citations, UT EID (DOI fallback), DI DOI, DE/ID keywords, C1 affiliations, CR references. Flatten embedded line breaks. The WoS plaintext parser is a format adapter only; this study uses Scopus. Disable a second deduplication pass. Match each UT, year and citation count back to the source. Restore the Scopus database tag, author IDs and original field representations as specified in [convert.R](../R/convert.R). Preserve the source CSV; this is not a lossless conversion of every Scopus column.
3. **Analyze.** Save the imported collection and `biblioAnalysis` result locally. Export Bibliometrix matrices for keyword co-occurrence, author collaboration, reference co-citation and coupling. Use the independent ID-based graph for author counts. Reference splitting is adapted to the archived year-in-parentheses style; inspect other formats before reuse. Institution parsing can yield department fragments. The figure therefore uses six explicit affiliation substrings counted once per paper, not the parser ranking.
4. **Map.** Use author keywords, at most 40 terms, Louvain clustering, seed 1234, minfreq argument 2. Repeat for 2015–2019 and 2020–2024. The diagram links clusters by exact shared terms in the two returned membership tables. It does not claim to duplicate a saved Biblioshiny layout. The independent cosine clusters in [methods.md](methods.md) are separate.
5. **Verify.** The curated snapshot gives 144 publications, 4,687 citations, h = 32, g = 66 and 70/70 checks. The eight-paper appraisal is a manual synthesis, not eight automatically selected records or a new classifier experiment.
6. **Export.** The script writes 13 semicolon-separated aggregate CSVs under `output/curated/plots/`. Keep identifiers, record-level files, local output and the OpenRefine project private. Only reviewed chart tables are tracked under `aggregate/plots/`.

| Author keyword measure | Original | Curated |
|---|---:|---:|
| Distinct terms | 260 | 245 |
| EEG | 14 | 27 |
| EOG | 12 | 22 |
| EMG | 8 | 13 |
| EEG and EOG | 5 | 10 |
| EEG and EMG | 5 | 7 |
| EMG and EOG | 6 | 9 |

The last six rows count papers, not occurrences. Of 144 papers, 78 have author keywords and 75 have index keywords. Missing keywords are not evidence that a signal was absent.

## Build the figures

Run `xelatex -halt-on-error figures.tex` in the repository root. Alternatively upload the repository ZIP to Overleaf, select **figures.tex** as the main document and choose **XeLaTeX**. Use a current TeX Live installation with Latin Modern, TikZ and PGFPlots 1.18. The public figure pack uses `aggregate/plots/` and the original selection audit in `reference/selection.csv`.

For fresh local charts, insert `\renewcommand{\plotdir}{output/curated/plots}` immediately after the style input in figures.tex. Recompile, then check captions, the selection audit and interpretation against the new data before publishing. The workflow narrative and interpretations describe the archived study.

To embed a chart in a paper, copy the relevant preamble inputs from figures.tex. Put the desired plot command in a figure environment and use `\resizebox{\linewidth}{!}{...}` if necessary. Use `\input{tikz/reproducibility}` in the paper body for the draft section (requires hyperref or url).
