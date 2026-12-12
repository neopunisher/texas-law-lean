# Triage: batch assault-006

All 20 sampled opinions. "Duplicate" rows are a second record of a decision
formalized once.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 2938705 | Pizzo v. State | Tex. Crim. App. | 2007-09-26 | PE.SexualOffenses | yes | texcrimapp-2007-pizzo-v-state-2938705 |
| 1440995 | Pizzo v. State (S.W.3d text) | Tex. Crim. App. | 2007-09-26 | PE.SexualOffenses | yes (duplicate) | covered by texcrimapp-2007-pizzo-v-state-2938705 |
| 2939913 | Littrell v. State | Tex. Crim. App. | 2008-10-15 | CR.JuryChargeAndPunishment | yes | texcrimapp-2008-littrell-v-state-2939913 |
| 1763986 | Littrell v. State (S.W.3d text) | Tex. Crim. App. | 2008-10-15 | CR.JuryChargeAndPunishment | yes (duplicate) | covered by texcrimapp-2008-littrell-v-state-2939913 |
| 2939914 | Littrell v. State (slip text) | Tex. Crim. App. | 2008-10-15 | CR.JuryChargeAndPunishment | yes (duplicate) | covered by texcrimapp-2008-littrell-v-state-2939913 |
| 2942204 | Rey v. State | Tex. Crim. App. | 2009-04-01 | none | no | "Care, custody, or control" for child abandonment (§ 22.041(b)); no block computes § 22.041. § 22.04(d) is used only by analogy |
| 2942205 | Rey v. State (Keller, P.J., concurring) | Tex. Crim. App. | 2009-04-01 | none | no | Concurrence on the same § 22.041 question |
| 2947187 | Cornet v. State | Tex. Crim. App. | 2012-01-25 | PE.SexualOffenses | no | Entitlement to a § 22.011(d) medical-care instruction. The block takes `medicalCare` as a finding (its docstring already records that an examination counts), so a claim would only repeat the court; confession and avoidance is not computed |
| 2946593 | Miller v. State | Tex. Crim. App. | 2012-05-23 | PE.CapitalMurder, CR.JuryChargeAndPunishment | no | Sufficiency turned on identity; the refused felony-murder instruction turned on the absence of evidence negating intent; other points are evidentiary, punishment-argument or constitutional |
| 2946511 | Velez v. State | Tex. Crim. App. | 2012-06-13 | CR.StatementsAndSuppression, PE.CapitalMurder | yes | texcrimapp-2012-velez-v-state-2946511 |
| 2946510 | Velez v. State (slip text) | Tex. Crim. App. | 2012-06-13 | CR.StatementsAndSuppression | yes (duplicate) | covered by texcrimapp-2012-velez-v-state-2946511 |
| 2946399 | Hicks v. State | Tex. Crim. App. | 2012-06-27 | CR.JuryChargeAndPunishment, PE.AssaultGrading | yes | texcrimapp-2012-hicks-v-state-2946399 |
| 2947463 | Wortham v. State | Tex. Crim. App. | 2013-10-30 | CR.JuryChargeAndPunishment, PE.AssaultGrading | yes | texcrimapp-2013-wortham-v-state-2947463 |
| 2949419 | Rodriguez v. State | Tex. Crim. App. | 2014-06-18 | PE.AssaultGrading | yes | texcrimapp-2014-rodriguez-v-state-2949419 (only the § 22.04 rulings; the felony-murder "act" holding is not computed) |
| 4281059 | Wright v. State (State's petition with appendix) | listed as Tex.; filed in Tex. Crim. App. | 2015-12-23 | PE.AssaultGrading | no | A party's petition for review, not a court's decision. The attached court of appeals opinion turns on proof of causation and awareness, which are findings |
| 4314749 | Walker v. State | Tex. Crim. App. | 2016-10-19 | PE.AssaultGrading | no | Evidence insufficient to show either appellant did the act; proof of facts is not modelled, and no reformation rule is computed |
| 6618855 | Nawaz v. State | Tex. Crim. App. | 2022-06-22 | PE.AssaultGrading | no | Double jeopardy: § 22.04(a)(1) and (a)(2) are separate offenses. No block computes units of prosecution for § 22.04 |
| 9354910 | Cyr v. State | Tex. Crim. App. | 2022-12-21 | PE.AssaultGrading | no | Concurrent-causation instruction under § 6.04(a); causation is not modelled, and duty and elements were not disputed |
| 10659477 | Cockrell v. State | Tex. Crim. App. | 2025-08-20 | PE.AssaultGrading | no | Whether Health & Safety Code § 822.042(a) supplies a "statutory duty"; the block takes `legalDuty` as given and no block computes it for § 22.04 |
| 10659475 | Cockrell v. State (Finley, J., dissenting) | Tex. Crim. App. | 2025-08-20 | PE.AssaultGrading | no | Dissent on the same question |
