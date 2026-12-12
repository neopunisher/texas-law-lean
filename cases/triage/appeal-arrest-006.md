# Triage: batch appeal-arrest-006

All 20 sampled documents, all drawn for art. 44.01. The block is
`TxLaw.Rules.CR.AppealsArrestAndStrikes`. 7 have case directories. Where the
contested question is one the formalizer would have to answer by picking a
`OrderKind`, the case is marked "no": the claim could not fail.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 2946815 | Pfeiffer v. State | Tex. Crim. App. | 2012-04-18 | CR.AppealsArrestAndStrikes | yes | texcrimapp-2012-pfeiffer-v-state-2946815 |
| 2946816 | Pfeiffer v. State (second copy) | Tex. Crim. App. | 2012-04-18 | CR.AppealsArrestAndStrikes | yes (duplicate) | covered by texcrimapp-2012-pfeiffer-v-state-2946815 |
| 2946437 | Blanton v. State | Tex. Crim. App. | 2012-06-27 | none | no | Timeliness of a defendant's appeal from a nunc pro tunc judgment (rules of appellate procedure); art. 44.01 only in a footnote |
| 2945758 | State v. Richardson | Tex. Crim. App. | 2012-11-21 | CR.AppealsArrestAndStrikes | no | Whether quashing enhancement paragraphs dismisses "any portion" of an indictment is built into `OrderKind.dismissesCharge`, whose docstring names this case; no notice date is stated, so nothing else is left to compute |
| 2948314 | State v. Rosseau | Tex. Crim. App. | 2013-04-17 | CR.AppealsArrestAndStrikes | no | Jurisdiction follows Richardson (same input answers it); the rest is a facial challenge to Penal Code § 22.011(f) with no facts applied |
| 4260817 | State v. Moore (appellee's petition with the court of appeals opinion) | Tex. App. (Dallas) | 2014-10-30 | none | no | Probable cause for a blood search warrant after a boating stop; art. 44.01 only cited for jurisdiction |
| 4278327 | State v. Palmer (State's petition with the court of appeals opinion) | Tex. App. (Fort Worth) | 2015-06-25 | CR.AppealsArrestAndStrikes | yes | texapp-2015-state-v-palmer-4278327 |
| 5448170 | In re State ex rel. Powell v. Hocker | Tex. Crim. App. | 2017-04-05 | CR.AppealsArrestAndStrikes | yes | texcrimapp-2017-powell-v-hocker-5448170 |
| 6240858 | State v. Velasquez | Tex. Crim. App. | 2018-02-07 | none | no | Notice of a pretrial hearing under art. 28.01; no block computes it |
| 4513328 | State v. Hanson | Tex. Crim. App. | 2018-06-27 | CR.AppealsArrestAndStrikes | yes | texcrimapp-2018-state-v-hanson-4513328 (the deadline only; the (a)(2) question is built into `modifiesJudgment`) |
| 4854550 | In re State ex rel. Best | Tex. Crim. App. | 2021-02-03 | CR.AppealsArrestAndStrikes | yes | texcrimapp-2021-in-re-state-ex-rel-best-4854550 |
| 5301175 | State v. Lerma | Tex. Crim. App. | 2021-11-24 | none | no | Dismissal under Tex. R. Evid. 508 and preservation; the court assumed, without deciding, that the State had to object |
| 9383215 | Sledge v. State | Tex. Crim. App. | 2023-03-08 | none | no | Double jeopardy after a new trial on "contrary to law and evidence"; (a)(3) is mentioned only as an appeal the State did not take |
| 9397349 | Ex parte Moon | Tex. Crim. App. | 2023-05-03 | none | no | A juvenile transferee's interlocutory appeal under former art. 44.47(b) |
| 9987101 | Ex parte Curipoma (Keller, P.J., dissenting) | Tex. Crim. App. | 2024-06-26 | none | no | A dissent from a remand order, not a holding of the court |
| 9987104 | Ex parte Curipoma (Yeary, J., concurring) | Tex. Crim. App. | 2024-06-26 | none | no | A concurrence on who may represent the State in habeas, not a holding of the court |
| 10030667 | Ex parte Sinclair | Tex. Crim. App. | 2024-07-31 | none | no | An applicant's appeal under art. 11.072 with no appealable order from the trial court (magistrate's recommendation); the block computes only State appeals, and whether the recommendation was the judge's order would have to be put in the input |
| 10275224 | State v. Villa | Tex. Crim. App. | 2024-11-13 | CR.AppealsArrestAndStrikes | no | The contested question is Gov't Code § 30.00027 (State's appeal from a municipal court of record), which no block computes; the block would answer the same whatever that section said |
| 10320846 | State v. Cuarenta | Tex. Crim. App. | 2025-01-22 | CR.AppealsArrestAndStrikes | yes | texcrimapp-2025-state-v-cuarenta-10320846 |
| 10863885 | State v. Lambert | Tex. Crim. App. | 2026-05-21 | CR.AppealsArrestAndStrikes | yes | texcrimapp-2026-state-v-lambert-10863885 |

## Notes on the block

- No claim failed and no block error was found.
- Art. 44.01 has no rule for amending a notice (State v. Lambert relates later
  amendments back to a timely first notice) or for when and how the prosecuting
  attorney's authorization may be shown (State v. Palmer).
- `OrderKind` leaves the classification of an order to whoever fills in the
  facts, so holdings about what "dismisses", "modifies a judgment" or "grants a
  new trial" reaches cannot be tested against it.
