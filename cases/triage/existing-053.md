# Triage: batch existing-053

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 10603693 | City of Houston v. Rodriguez and Okon | tex | 2024-12-31 | PE.EvadingArrest, PE.ProstitutionGrading | no | Official-immunity ruling on an officer's reassessment of a pursuit; no block computes it. Only the concurrence mentions §§ 38.04 and 43.02 (it says vehicle flight is a state jail felony under § 38.04(b)(1); the block records that the other printed (b) makes it third degree). |
| 10956270 | Williams v. State | texcrimapp | 2026-08-20 | PE.ProstitutionGrading | no | Harmless error in a § 43.04 indictment and unassigned error on remand; neither is computed, and § 43.04 is not in the block. |
| 1662025 | Mitchell v. Purolator Security | tex | 1974-10-30 | CP.AppellateJurisdiction | no | Direct appeal dismissed because the injunction was not granted on a constitutional ground. `c_directAppeal` takes that very conclusion as a field, so a claim would not test anything. |
| 1524296 | Garcia v. State | texcrimapp | 1975-10-22 | none | no | Exclusion of evidence raising entrapment (§ 8.06); no block models entrapment, and § 46.02 is in the block only in its 2021 text. |
| 2411621 | Hazel v. State | texcrimapp | 1976-03-31 | CR.JuryChargeAndPunishment, PE.CulpabilityAndParties | yes | `cases/texcrimapp-1976-hazel-v-state-2411621/` (two proved, one disputed) |
| 2452536 | Roy v. State | texcrimapp | 1977-06-29 | PE.UnlawfulCarryingWeapons | no | Vehicle is not "premises" (premises is a fact field, and the vehicle exception came later); necessity (§ 9.22) and art. I, § 23 are not modelled. |
| 2426597 | Tatom v. State | texcrimapp | 1977-09-14 | PE.UnlawfulCarryingWeapons | no | Whether nun-chucks are a "club" and sufficiency of intent; clubs are not in the block. |
| 2426525 | Trevino v. State | texcrimapp | 1977-09-21 | CR.PleasAndWaivers | no | Waiver of counsel not shown to be knowing and intelligent; the block only says counsel is not lost by silence, with no facts to apply. |
| 2462390 | Irvin v. State | texcrimapp | 1978-01-25 | CR.AppealsArrestAndStrikes, CR.StatementsAndSuppression | yes | `cases/texcrimapp-1978-irvin-v-state-2462390/` (all hold) |
| 2457412 | Shaffer v. State | texcrimapp | 1978-01-25 | CR.StatementsAndSuppression | no | Whether slow night driving gave reasonable suspicion; the block takes that as `specificFacts`. |
| 2457324 | Jordan v. State | texcrimapp | 1978-03-01 | CR.StatementsAndSuppression | yes | `cases/texcrimapp-1978-jordan-v-state-2457324/` (two failing: no frisk ground for `personSearch`) |
| 2443899 | Campbell v. State | texcrimapp | 1978-07-19 | CR.JuryChargeAndPunishment | yes | `cases/texcrimapp-1978-campbell-v-state-2443899/` (one holds, one disputed) |
| 1774017 | Ex parte Eldridge | texcrimapp | 1978-11-01 | CR.PleasAndWaivers | yes | `cases/texcrimapp-1978-ex-parte-eldridge-1774017/` (holds) |
| 1773766 | Uribe v. State | texcrimapp | 1978-11-29 | none | no | Carving and double jeopardy, indictment sufficiency, no sua sponte plea withdrawal; none is computed for this posture. |
| 1633126 | Ruedas v. State | texcrimapp | 1979-09-19 | none | no | Right to closing argument at a revocation hearing; not modelled. |
| 1514774 | Inzer v. State | texcrimapp | 1980-07-16 | CR.JuryChargeAndPunishment | yes | `cases/texcrimapp-1980-inzer-v-state-1514774/` (holds) |
| 1732345 | Baldwin v. State | texcrimapp | 1980-09-17 | CR.StatementsAndSuppression | no | Whether the officer had reasonable suspicion to detain; that is the `specificFacts` field itself. |
| 1739165 | Alexander v. State | texcrimapp | 1981-06-17 | PE.UnlawfulCarryingWeapons | no | Whether a motorcycle chain is a "club"; not modelled. |
| 5231295 | Reisner v. State | texcrimapp | 1982-02-10 | PE.UnlawfulCarryingWeapons | no | Whether a studded bracelet is a "club"; not modelled. |
| 1772458 | Meza v. State | texcrimapp | 1983-05-18 | PE.UnlawfulCarryingWeapons | no | Sufficiency of proof of a "club"; not modelled. |
