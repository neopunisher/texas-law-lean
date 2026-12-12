# Triage: civil-claims-004

Twenty rows, for sixteen decisions (J.F.C., A.V., C.H. and Leibman each appear twice). Eight cases formalized. Not legal advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 4614294 | Baylor Scott & White v. Weems | tex | 2019-04-26 | CP.CommonClaims § 74.351 | yes | tex-2019-baylor-v-weems-4614294 |
| 4690355 | In re Turner | tex | 2019-12-20 | CP.CommonClaims § 74.351(s) | yes | tex-2019-in-re-turner-4690355 |
| 4874500 | Rogers v. Bagley | tex | 2021-04-16 | CP.CommonClaims §§ 74.001, 74.351 | yes | tex-2021-rogers-v-bagley-4874500 (the 60-day remand for the individuals is not modelled) |
| 6445776 | Lake Jackson Medical Spa v. Gaytan | tex | 2022-02-25 | CP.CommonClaims §§ 74.001, 74.351 | yes | tex-2022-lake-jackson-spa-v-gaytan-6445776 (patient relationship taken as found) |
| 6445774 | In re LCS SP | tex | 2022-02-25 | CP.CommonClaims § 74.351(s) | no | The only question is whether general operating policies are "related to the patient's health care", which is the input `aboutPatientsCare`; a claim would repeat the holding. The stay of the report deadline is an appellate power under Tex. R. App. P. 52.10, not computed. |
| 6466538 | E.D. v. Texas Health Care | tex | 2022-05-06 | CP.CommonClaims § 74.351(l), (r)(6) | no | Whether the expert report fairly summarizes breach and causation is what `statesBreach` and `explainsCausation` take as given. |
| 9411188 | Collin Creek Assisted Living v. Faber | tex | 2023-06-30 | CP.CommonClaims §§ 74.001, 74.351 | yes | tex-2023-collin-creek-v-faber-9411188 |
| 9426740 | Uriegas v. Kenmar | tex | 2023-09-15 | CP.CommonClaims § 74.351(c), (r)(5)(C) | yes | tex-2023-uriegas-v-kenmar-9426740 (causation author and extension only; report adequacy is not computed) |
| 10293003 | Walker v. Baptist St. Anthony's | tex | 2024-12-13 | CP.CommonClaims § 74.351 | no | The sampled text is only the concurrence (Bland, J.), on expert qualification and report content, both inputs to the block; the opinion of the Court is not in it. |
| 10603711 | Bush v. Columbia Medical Center of Arlington | tex | 2025-05-23 | CP.CommonClaims § 74.351(r)(6) | no | Only whether the causation opinion was conclusory, which the block takes as the input `explainsCausation`. |
| 10603703 | Leibman v. Waldroup (dissent) | tex | 2025-06-06 | CP.CommonClaims § 74.001(a)(13) | no | The sampled text is the four-justice dissent, not a holding of the Court. |
| 10603704 | Leibman v. Waldroup | tex | 2025-06-06 | CP.CommonClaims § 74.001(a)(13) | no | The whole dispute is whether a medical standard bears on the letters and whether an expert is needed: the inputs `careStandardBears`, `duringPatientCare` and `healthExpertNeeded`. The block's docstring takes its gloss from this case. |
| 1754345 | In re Doe 2 | tex | 2000-03-07 | none (FA § 33.003) | no | Judicial bypass of parental notification; § 161.001 is cited only by analogy. No block cites § 33.003. |
| 5273358 | In the Interest of S. | tex | 2001-06-07 | CP.CommonClaims § 161.001 | no | A dissent from the denial of a petition for review; the Court decided nothing. |
| 1353786 | In re C.H. | tex | 2002-07-03 | CP.CommonClaims § 161.001 | no | Standard of appellate factual-sufficiency review, then remand; no ground or best-interest finding decided, and sufficiency review is not modelled. |
| 5275402 | In the Interest of C.H. (same decision as 1353786) | tex | 2002-07-03 | CP.CommonClaims § 161.001 | no | As 1353786. |
| 1377577 | In re J.F.C. | tex | 2002-12-31 | CP.CommonClaims § 161.001 | yes | tex-2002-in-re-jfc-1377577 |
| 5275637 | In the Interest of J.F.C. (same decision as 1377577, with dissents) | tex | 2002-12-31 | CP.CommonClaims § 161.001 | yes (duplicate) | Formalized once, in tex-2002-in-re-jfc-1377577. |
| 1868703 | In re A.V. | tex | 2003-07-03 | CP.CommonClaims § 161.001 | yes | tex-2003-in-re-av-1868703 |
| 5276422 | In the Interest of A.V. (same decision as 1868703) | tex | 2003-07-03 | CP.CommonClaims § 161.001 | yes (duplicate) | Formalized once, in tex-2003-in-re-av-1868703. |
