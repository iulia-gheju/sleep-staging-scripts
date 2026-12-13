# Search strategy and selection audit

[Project](../README.md) · [Run instructions](reproduce.md) · [Flow data](../reference/selection.csv)

## Questions and boundaries

1. Which publications and groups provide useful EEG/EOG/EMG comparisons?
2. Which concepts connect multimodal sleep staging with errors in individual stages?
3. Which differences between datasets or validation designs limit a comparison?

Scopus supplied the quantitative corpus. Google Scholar was used for exploration; no separate Scholar-only additions can be established. The scope was automatic human sleep staging, English, 2015–2024 inclusive, articles, conference papers and book chapters. The dates of the original searches and the complete unfiltered hit counts were not retained. The export row counts below are not database hit counts. File dates and bibliography access dates cannot recover the missing search dates.

For replication, use Scopus Advanced Search for Q2–Q3. Apply the language and document-type filters above. For a fresh ten-year search, also restrict the years to 2015–2024. The archived workbooks contained other years, so the R scripts apply that filter after merging. Record any new search date, exact filters and count in a separate log. Citation totals may change on a new retrieval.

## Query progression

Q1. Initial keyword search as recorded, before expanding the terminology:

```text
"sleep staging" EEG EOG EMG
```

Q2. Alternative spellings and related phrases. EEG is required with either EOG or EMG.

```text
TITLE-ABS-KEY(
  ("sleep staging" OR "sleep stage classification" OR "automatic sleep scoring")
  AND (EEG OR electroencephalogra*)
  AND (EOG OR electrooculogra* OR EMG OR electromyogra*)
)
```

Q3. Broader retrieval. The proximity expression accommodates variations in the stage terminology. PSG, multimodal or multichannel descriptions can qualify without naming every sensor.

```text
TITLE-ABS-KEY(
  (sleep W/3 stag* OR "sleep scoring" OR "sleep classification"
   OR "sleep state classification")
  AND (EEG OR EOG OR EMG OR polysomnograph* OR PSG OR multimodal OR multichannel)
)
```

An exploratory Q3 run was reported as 70 results. The exact filter state and its correspondence to individual files are unknown. Do not add 70 to the export totals.

Q4. Proposed follow-up for stage-specific errors. No completed run or yield is documented. It contributes no separately claimed records.

```text
TITLE-ABS-KEY(
  ("sleep staging" OR "sleep stage classification")
  AND (EOG OR EMG OR multimodal)
  AND (misclassif* OR confusion OR "error analysis" OR "class-wise"
       OR "stage-specific" OR "per-class")
)
```

The later terminology review used [MeSH](https://www.nlm.nih.gov/mesh/introduction.html) as a reference for Sleep Stages, Electroencephalography, Electrooculography, Electromyography, Polysomnography and Deep Learning. This was a retrospective check, not an original filter. Learning terms were optional because requiring them would narrow retrieval.

## Selection and the discrepancy in the historical merge

| Step | Saved merge | Recalculation with EID or DOI |
|---|---:|---:|
| Initial workbook + three exports | 100 + 55 + 59 + 61 | 100 + 55 + 59 + 61 |
| Input occurrences | 275 | 275 |
| Rows absent after consolidation | 101 | 100 |
| Distinct rows before dates | 174 | 175 |
| Published before 2015 | 8 | 9 |
| Published after 2024 | 22 | 22 |
| Additional type or known language exclusions | 0 | 0 |
| **Included publications** | **144** | **144** |

The saved merge lacks a 2010 entry titled *Monitoring and Staging Human Sleep*. A 2023 entry shares that title but has different identifiers. The reason for the earlier omission is unknown. The audit keeps different identifiers distinct, then excludes the 2010 entry by year. The eligible EID sets agree. The number 174 describes only the saved intermediate file.

The spreadsheets do not provide a one-to-one mapping between queries and files. The inputs overlap. A 45-paper reading list has 37 matches in the eligible corpus. Eight are from 2025. The 37 are candidates for appraisal; they do not replace the 144-paper denominator.

## PRISMA 2020 reporting crosswalk

The recorded steps support a partial selection audit. They do not establish complete systematic-review reporting. See the [official checklist](https://www.prisma-statement.org/prisma-2020-checklist) and [flow guidance](https://www.prisma-statement.org/prisma-2020-flow-diagram), accessed 13 December 2026.

| Item | Evidence or limitation |
|---|---|
| 4–5: questions and eligibility | Scope and operational limits above. |
| 6–7: sources and search | Queries and available filters above. Exact execution dates and full hit totals unavailable. |
| 8–10: selection and data | Identifier audit, local filters, data dictionary and preliminary appraisal. Independent reviewer counts and screening decisions were not recorded. |
| 13: synthesis | Descriptive counts, networks and structured comparison; no pooling of classifier scores. |
| 16a–b: selection | Table above and generated selection figure. Full-text reports sought, not obtained or excluded by reason are unknown, not zero. |
| 17: characteristics | Eight preliminary comparisons in [the evidence sheet](../reference/evidence.csv); not a complete extraction of all records. |
| 27: availability | Public summaries and code; record-level Scopus data require access. |

No risk-of-bias assessment, formal certainty grading or complete full-text exclusion register is claimed.
