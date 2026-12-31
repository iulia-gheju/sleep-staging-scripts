# Curating the Scopus merge

This is an additional OpenRefine 3.9.3 pass on the restored 174-row Scopus CSV. It is not a reconstruction of how the original workbooks were merged. The [selection audit](../docs/search.md) explains why the independent merge has 175 rows before filtering. Keep a copy of the input unchanged.

1. In OpenRefine, create a project from the full local merged CSV. Use UTF-8, comma separator, quotes enabled, one header line, zero skipped rows and no automatic type conversion. In particular keep DOI, EID and author identifiers as text. Use the complete restored metadata export, not a spreadsheet containing only titles.
2. Check for these exact column names: `Authors`, `Author full names`, `Affiliations`, `Author Keywords`, `Index Keywords`. Each list uses semicolons. Do not split author names or addresses on commas.
3. Review the mappings below before applying them to a different export. Clear all facets. In **Undo / Redo → Apply**, paste the entire [operations.json](operations.json) array and apply it once. These five operations were extracted from the project history. No project archive is needed.
4. Check the counts and sample the affected rows. Resolve any errors before export. For additional edits, save the updated history with **Undo / Redo → Extract**. Review it for private content before sharing.
5. Clear facets, export **all rows** to UTF-8 CSV as `data/curated.csv` (or TSV with the .tsv extension). Continue with the [R run](../docs/curated.md).

## Rules and audit

| Column | Rule | Changed rows out of 174 |
|---|---|---:|
| Author Keywords | Normalize case and whitespace; replace exact variants; deduplicate within a paper | 85 |
| Index Keywords | Same rules, kept separate | 92 |
| Authors | Trim individual names and restore three surname spellings | 4 |
| Author full names | Same surnames and two given-name variants | 5 |
| Affiliations | Trim, collapse spaces, harmonize one IITRAM address and deduplicate | 3 |

The [thesaurus](thesaurus.csv) documents the exact matches embedded in the JSON. Editing the CSV alone does not change the operations. Preserve specific phrases such as "single-channel EEG". Do not add variant frequencies: two variants can occur together.

Within this snapshot, Scopus identifiers link Yucelbas/Yücelbaş, Ozsen/Özşen, Leppanen/Leppänen, Cuneyt/Cüneyt and Sebnem/Şebnem variants. The rules target these spellings, not all name variants. Check IDs again before applying the same rules to new records. Names never serve as primary keys. For IITRAM, remove postal code 380026 from the matching Ahmedabad address only. Retain the department, institution and country.

The comparison after trimming also checks that no identifiers, titles, years, citation totals, document types, languages or reference strings changed. Missing fields are not imputed. The seven metric changes are documented in the [curated study guide](../docs/curated.md).
