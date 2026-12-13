# Methods and output dictionary

[Project](../README.md) · [Run instructions](reproduce.md) · [Selection audit](search.md)

## 1. Import and merge — R/import.R

Read UTF-8 CSV without numeric conversion. Standardize the header, trim fields and normalize DOI case and common URL prefixes. Match on a nonempty EID or DOI. Transitive matches form a group. Keep the first nonempty value in input order for each column, including the citation snapshot. Do not sum or maximize duplicated citation counts. Conflicting years in a matched group stop the run. Review possible title matches separately.

After merging, retain 2015–2024 and the three document types. Reject known non-English entries; preserve missing language as unknown. Only 84 language fields are populated, all English. A missing citation count or author identifier is an error, not a zero. The first unfiltered workbook and later exports have different columns; later records fill available gaps.

## 2. Performance — R/metrics.R

Let N be the paper count, a the number of distinct IDs on a paper, and c the paper's recorded citations. Each histogram contains one row per distinct value and its frequency. No publication identities are needed for these statistics.

| Output key | Calculation or definition |
|---|---|
| TP, SA, CA, CA_pct | N; papers with a = 1; papers with a > 1; 100 × CA / N |
| NAY, PAY | Years with at least one paper; N / NAY |
| appearances, CI | Sum of a; mean of a over all papers (including sole-authored papers) |
| CC | 1 minus the mean of 1/a. This is a coefficient, not a percentage. |
| TC, AC, median | Sum, arithmetic mean and median of c, including zeros |
| top10, top10_pct | Sum for the ten largest c; its percentage of TC |
| NCP, uncited, PCP, CCP | Number with c > 0; N − NCP; 100 × NCP / N; TC / NCP |
| h | Last descending rank r with at least r citations |
| g | Last rank r whose first r papers have at least r² citations in total; bounded by N |
| i10, i100, i200 | Number with at least 10, 100 or 200 citations respectively |
| early, late | Publications in 2015–2019 and 2020–2024 |

Undefined ratios are NA. In this snapshot the 32nd and 33rd papers have 34 and 32 citations. The top 66 papers have 4,380 citations (at least 4,356); the first 67 have 4,392 (below 4,489). These indices describe the corpus, not authors' careers. The annual citation table groups by publication year, not year of citation.

The private analysis adds 25 checks to the public 45. These cover authors, collaboration, source counts, document types, field coverage and selected keyword frequencies. Benchmarks in [expected.csv](../reference/expected.csv) combine quantities reported in the PDFs and data quality checks from the archived exports.

## 3. Authors and collaboration — R/metrics.R

Split Scopus IDs at semicolons and count an ID once per paper. Names are display labels matched to embedded IDs. Each author receives full citation credit for every paper they wrote. Adding these credits would count joint papers repeatedly.

- `ranked_papers.csv`: descending citations; EID and DOI break ties. The h-core takes the first h rows. Count distinct IDs in this group and separately in the i10 group.
- `authors.csv`: author counts, credits and component labels. The 571 IDs differ from Biblioshiny's 547 name-based authors. Initials can merge different people.
- `coauthorship.csv`: one undirected edge for every distinct pair. Its weight is the number of shared papers.
- `components.csv`: repeatedly join connected teams, including singletons. The largest connected group contains 29 authors across seven papers. Membership does not imply that all wrote each paper.

## 4. Metadata and networks — R/synthesis.R

`sources.csv` counts exact source titles. `document_types.csv` records publication categories. `affiliation_strings.csv` ranks addresses as supplied, not disambiguated universities. In `countries_observed.csv`, extract the last comma-delimited field in each affiliation and count each country once per paper. Check the labels before interpretation.

Only 84 papers supply affiliations. Their leading countries are India (28), China (17) and the United States (12). The earlier enriched report attributed 202 country assignments across 144 papers, including China (46), India (38) and the United States (16). The external record-level enrichment is unavailable. Neither these enriched totals nor corresponding-author counts are used as targets for the observed subset.

### Keywords and period comparison

Lowercase and trim semicolon-delimited author terms, then deduplicate within a paper. Keep synonyms distinct. `keywords_all.csv` counts 260 unique terms from 78 papers. `index_keywords.csv` is separate. A missing keyword field is not evidence that a concept is absent.

For `keywords_early.csv` and `keywords_late.csv`, the denominators are papers with author keywords (20 and 58). `keyword_pairs.csv` counts papers containing both exact terms. EEG and EOG appear together in five papers. This does not imply five controlled experiments.

For each period and the complete corpus, take the top 40 terms occurring in at least 2, 3 or 5 papers. Rank by frequency and then label. Use binary paper-by-term incidence, cosine similarity, average-linkage clustering on one minus similarity, and up to five clusters (half the retained term count, rounded up, capped at five). Skip a map with fewer than two terms.

`clusters_*_*.csv` reports terms and mean within- and between-group similarities. A singleton has no internal mean. These are exploratory alternatives to Biblioshiny centrality and density, not identical measures. `shared_terms_*.csv` links the periods by exact shared words; cluster numbers are local labels. Compare thresholds before interpreting a pattern.

### Reference networks

For the archived reference style, split after a closing parenthesis followed by a semicolon and whitespace. Semicolons also separate authors, so splitting at every semicolon is unsafe. Lowercase, normalize spaces and count exact strings once per paper. Check the results if the export format changes. Variants of one reference can remain separate.

- `cited_reference_counts.csv`: frequency in this corpus, not global citations. The one-based data row identifies each reference in `cocitation.csv`.
- `cocitation.csv`: how many corpus papers cite both references. Only references present in at least two papers are considered.
- `coupling.csv`: how many references two corpus papers share. Paper numbers refer to one-based data rows of `eligible.csv`.

The original graphical layouts and all their settings were not preserved. These tables reproduce explicit analyses without claiming identical node placements or clusters.

## 5. Figures — R/figures.R

The selection flow displays counts for the chosen input. Production and citation charts contrast annual volume and accumulated citation counts. The keyword chart reports the ten most frequent author terms. Teal marks the highest bar, including ties. All figures use base R and can be embedded in a future Quarto site.
