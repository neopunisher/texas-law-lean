# Triage: batch existing-022

20 opinions read; 4 testable and formalized. One row per opinion. "Block" is the
block that models the section or rule the court applied, or the cited section.
A duplicate is another CourtListener cluster of a decision already listed.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 9438636 | Ex parte Woods (Yeary, J., concurring) | texcrimapp | 2023-11-08 | HS.ControlledSubstancePossession | no | Only a concurrence; relief is involuntary plea (*Mable*). The lab found no controlled substance, so there is no weight or group for the ladder. |
| 9471946 | Ex parte Holmes (Yeary, J., concurring) | texcrimapp | 2024-01-24 | HS.ControlledSubstancePossession | no | Same posture as Woods: no controlled substance found, involuntary plea; § 481.115(b) only names the offense. |
| 9758664 | Ex parte Johnson, Stanley Lee (Yeary, J., dissenting) | texcrimapp | 2024-06-19 | HS.ControlledSubstancePossession | no (already formalized) | Another dissent in the decision formalized as `texcrimapp-2024-ex-parte-johnson` (cluster 9758662); the same weights and grades. |
| 2447987 | Ex parte Kopecky | texcrimapp | 1992-01-08 | HS.ControlledSubstancePossession | no | Double jeopardy between aggravated possession and the Tax Code possession offense. No block computes it; the 1989 aggravated ladder is only the charge. |
| 1575717 | Davis v. State | texcrimapp | 1992-04-15 | CR.StatementsAndSuppression | yes | `texcrimapp-1992-davis-v-state-1575717` (matchbox search suppressed). One claim fails: the block has no protective-frisk ground. |
| 2105629 | Fuller v. State | texcrimapp | 2002-03-27 | none | no | Variance in the victim's name and the hypothetically correct charge; no block computes variance. § 481.116 appears only in a footnote on a repealed statute. |
| 2936663 | Seals v. State | texcrimapp | 2005-11-16 | HS.ControlledSubstancePossession | no | Whether blood is an "adulterant or dilutant" (§ 481.002(49)). The block takes aggregate weight as an input, so counting the blood would put the holding in the fact field. |
| 2102563 | Seals v. State | texcrimapp | 2005-11-16 | HS.ControlledSubstancePossession | no (duplicate) | The same decision as cluster 2936663. |
| 9397351 | Massey v. State | texcrimapp | 2023-04-26 | CR.StatementsAndSuppression | yes | `texcrimapp-2023-massey-v-state-9397351` (new offense attenuates the taint; claims hold). |
| 10030663 | Ex parte Shelton (Yeary, J., dissenting) | texcrimapp | 2024-07-31 | HS.ControlledSubstancePossession | no | Only a dissent. The Court's relief is involuntary plea; the regrade to state jail felony on the lab weight is the dissenter's proposal. |
| 10978152 | Ex parte Johnson, Quincy Devon | texcrimapp | 2026-09-17 | HS.ControlledSubstancePossession | yes | `texcrimapp-2026-ex-parte-johnson-10978152` (only the premise that the lab weight is below the charged band; claims marked stale). |
| 1759836 | Wright v. State | texcrimapp | 1998-12-09 | HS.ControlledSubstancePossession | no | "Ultimate user" defense for a foreign prescription under § 481.117(a); the block does not model Subsection (a) or that defense. |
| 10118134 | Ex parte Flores (Yeary, J., dissenting) | texcrimapp | 2024-09-11 | HS.ControlledSubstancePossession | no | Only a dissent. The Court's relief is involuntary plea; the lab's alprazolam (Class A) comparison is the dissenter's. |
| 10716605 | State v. Organ | texcrimapp | 2025-10-30 | CR.StatementsAndSuppression | no | Whether a dog's nose through a car window is a search. The block takes the kind of act as an input, so choosing it would decide the question. |
| 1669213 | State v. Gonzalez | texcrimapp | 1993-04-14 | none | no | Discretion to grant a new trial in the interest of justice; no block computes it. § 481.120 only names the offense. |
| 1665684 | Harris County District Attorney's Office v. J.T.S. | tex | 1991-04-24 | CR.ExpunctionWaitingPeriods | no | Whether former art. 55.01's reference to repealed art. 42.13 reaches art. 42.12 probation. The block models only current ch. 55A, and its supervision field would assume the holding. |
| 1722709 | Reyes v. State | texcrimapp | 1993-02-03 | none | no | Whether ineffective assistance may be raised by motion for new trial with a hearing; § 481.121 and PE § 12.42 are only the conviction and sentence. |
| 1750452 | State v. Holguin | texcrimapp | 1993-09-29 | none | no | Double jeopardy (*Blockburger*) between paraphernalia and marihuana possession; no block computes it. |
| 2411000 | Morales v. State | texcrimapp | 1994-01-26 | CR.PleasAndWaivers | yes | `texcrimapp-1994-morales-v-state-2411000` (no deportation admonishment, reversible; claims hold). The block cites this case as an authority. |
| 1667417 | Brown v. State | texcrimapp | 1995-12-13 | HS.MarihuanaGrading | no | Sufficiency of "affirmative links" to knowing possession; the block does not model Subsection (a), and no grade was decided. |
