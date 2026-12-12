# Triage: batch existing-051

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 1400998 | Woods v. State | texcrimapp | 2005-01-12 | PE.EvadingArrest | no | Holds that the lawfulness of the detention cannot be tried on a pretrial motion to suppress. No block computes which motion may raise an element. |
| 1369537 | Hobbs v. State | texcrimapp | 2005-06-22 | PE.EvadingArrest, PE.RobberyAndBurglary | yes | texcrimapp-2005-hobbs-v-state-1369537 |
| 2936852 | Hobbs, John Vernon (dissent) | texcrimapp | 2005-06-22 | PE.EvadingArrest | no | Holds only the dissent from the decision tested under 1369537. |
| 1369425 | Drichas v. State | texcrimapp | 2005-10-19 | PE.RepeatFelonyOffenders, PE.AssaultGrading | no | The ruling is legal sufficiency of a deadly weapon finding for a truck. The block's input for that (`capableAsUsed`) is the conclusion itself, and no block asks whether others were actually endangered. The punishment range was not decided here, and the dates of the priors are not given. |
| 2936732 | Drichas, David | texcrimapp | 2005-10-19 | PE.RepeatFelonyOffenders, PE.AssaultGrading | no | Same decision as 1369425. |
| 1488740 | Calton v. State | texcrimapp | 2005-11-02 | PE.EvadingArrest, PE.RepeatFelonyOffenders | yes | texcrimapp-2005-calton-v-state-1488740 |
| 2540227 | Ex parte Carner | texcrimapp | 2012-04-25 | PE.EvadingArrest | yes | texcrimapp-2012-ex-parte-carner-2540227 |
| 2949519 | Ex parte Jones | texcrimapp | 2014-06-04 | PE.EvadingArrest | yes | texcrimapp-2014-ex-parte-jones-2949519 |
| 2949520 | Ex parte Jones | texcrimapp | 2014-06-04 | PE.EvadingArrest | no | Same decision as 2949519, formalized there. |
| 5449623 | Ex parte Aguilar | texcrimapp | 2017-09-20 | PE.EvadingArrest | no | Plea involuntary for wrong immigration advice. No block computes that; the grade of attempted evading is background. |
| 4802417 | Gonzalez v. State | texcrimapp | 2020-10-28 | PE.AssaultGrading, CR.JuryChargeAndPunishment | yes | texcrimapp-2020-gonzalez-v-state-4802417 (evading is only a footnote) |
| 4861780 | Najar v. State | texcrimapp | 2021-03-03 | PE.EvadingArrest | no | Whether a siren heard by the jury was "other evidence" under Rule 21.3(f). No block computes it. |
| 9404010 | Ex parte Valles (concurrence) | texcrimapp | 2023-05-31 | PE.EvadingArrest | no | Out-of-time appeal for counsel's late notice of appeal. No block found that computes the TRAP 26 deadlines; the text read is a concurrence. |
| 9422783 | Shirley v. State | texcrimapp | 2023-08-23 | PE.EvadingArrest | no | Whether the attempted stop had reasonable suspicion despite a claimed suspension of registration rules. The evading block takes lawfulness as an input. |
| 10302951 | Priest v. State | texcrimapp | 2024-12-11 | PE.EvadingArrest | no | Petition dismissed as improvidently granted; nothing decided. |
| 2406010 | Johnson v. State | texcrimapp | 1988-10-17 | PE.ChallengedOffenses | yes | texcrimapp-1988-johnson-v-state-2406010 (the listed date is the stay; the opinion was delivered 20 April 1988) |
| 2426755 | Ieppert v. State | texcrimapp | 1995-10-11 | CR.PleasAndWaivers | no | An ex post facto bar is not forfeited by silence. The block's art. 1.14(b) rule is about defects in the charging instrument, which the court held this was not; no block models absolute (Marin) rights of this kind. |
| 5449396 | Prichard v. State | texcrimapp | 2017-06-28 | PE.AnimalCrueltyGrading, PE.RepeatFelonyOffenders | no | A deadly weapon finding is for human victims only. No block computes that limit: the punishment block takes the finding as an input, and the grade of cruelty was not in dispute. |
| 2447283 | Raven v. State | texcrimapp | 1976-02-18 | CR.JuryChargeAndPunishment | yes | texcrimapp-1976-raven-v-state-2447283 |
| 1515722 | Trippell v. State | texcrimapp | 1976-04-07 | PE.ProstitutionGrading | no | Reversed for limiting cross-examination of a witness; the doubt about sufficiency is expressly not the ground, and no block computes aggravated promotion (§ 43.04). |
