# Triage: culpability-parties-006

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 2432557 | Jackson v. State | texcrimapp | 1995-05-17 | PE.CulpabilityAndParties | no | Whether an unobjected charge authorized conviction as a party, for sufficiency review. The side ruling that parties need not be indicted as such is § 7.01(c), which `s7_01c` states by ignoring the allegation; a claim would only repeat the jury's intent and aid findings |
| 2936560 | Paredes v. State | texcrimapp | 2004-01-14 | CR.StatementsAndSuppression; PE.CulpabilityAndParties | yes | texcrimapp-2004-paredes-v-state-2936560 |
| 1466713 | Paredes v. State (S.W.3d text) | texcrimapp | 2004-01-14 | CR.StatementsAndSuppression; PE.CulpabilityAndParties | no | Duplicate of 2936560 (same opinion), formalized there |
| 2936224 | Guevara v. State (slip text) | texcrimapp | 2004-10-20 | PE.CulpabilityAndParties | no | Sufficiency of circumstantial evidence of intent and aid, which are the block's inputs; the other ruling is that charge error is reviewed under art. 36.19, not Rule 44.2(b), with harm left to the court of appeals |
| 1499353 | Guevara v. State (S.W.3d text) | texcrimapp | 2004-10-20 | PE.CulpabilityAndParties | no | Duplicate of 2936224; not testable for the same reason |
| 2938301 | Gongora v. State | texcrimapp | 2006-02-01 | PE.CulpabilityAndParties; CR.JuryChargeAndPunishment | no | Parties need not be pleaded (the shooter is a party on any reading). The robbery instruction was refused without discussing whether the killing should have been anticipated; whether his statement disputed that is the judgment the block takes as input |
| 2940688 | Garza v. State | texcrimapp | 2008-04-30 | none | no | Double jeopardy (two convictions for one killing) and constitutional and jury-charge points; no block computes double jeopardy |
| 2940689 | Garza v. State (second copy) | texcrimapp | 2008-04-30 | none | no | Duplicate of 2940688; not testable for the same reason |
| 2939974 | Vega v. State | texcrimapp | 2008-10-01 | none | no | Factual sufficiency is measured by the hypothetically correct charge, so the court of appeals had to consider § 7.02(b); remanded without applying it |
| 2939973 | Vega v. State (second copy) | texcrimapp | 2008-10-01 | none | no | Duplicate of 2939974; not testable for the same reason |
| 1793548 | Walter v. State | texcrimapp | 2008-10-01 | none | no | Hearsay: which parts of a co-defendant's statement are against interest (Tex. R. Evid. 803(24)); party law only bears on the argument |
| 2944348 | Leza v. State | texcrimapp | 2011-10-12 | CR.StatementsAndSuppression | yes | texcrimapp-2011-leza-v-state-2944348 |
| 2948778 | In re State ex rel. Weeks | texcrimapp | 2013-01-16 | PE.CulpabilityAndParties | no | Mandamus over the charge: the evidence raised § 7.02(a)(2), and § 7.02(b) need not require anticipating the manner of killing. The block takes both the acts and intent and the anticipation finding as inputs |
| 2948775 | In re State ex rel. Weeks (dissent) | texcrimapp | 2013-01-16 | none | no | The dissenting opinion in 2948778, on mandamus |
| 2947536 | Zamora v. State | texcrimapp | 2013-10-23 | CR.StatementsAndSuppression; CR.JuryChargeAndPunishment | yes | texcrimapp-2013-zamora-v-state-2947536 (one claim fails: `accompliceStatus` omits the § 7.02(b) conspirator) |
| 5447576 | Guthrie-Nail v. State | texcrimapp | 2015-09-16 | none | no | Whether a deadly-weapon finding was made, for a judgment nunc pro tunc; party liability appears in the separate opinions |
| 3062019 | Beltran v. State | texcrimapp | 2015-10-14 | none | no | Some evidence raised sudden passion, judged by the defendant's own conduct; no block computes entitlement to that instruction (`PE.CapitalMurder` takes sudden passion as found) |
| 4741258 | Metcalf v. State | texcrimapp | 2020-04-01 | PE.CulpabilityAndParties | no | Legal sufficiency of intent to promote or assist. `wantedOffense` is exactly the disputed fact, so a claim would enter the court's conclusion. The rule that awareness is not intent is already the block's design |
| 4741260 | Metcalf v. State (dissent) | texcrimapp | 2020-04-01 | PE.CulpabilityAndParties | no | The dissenting opinion in 4741258 |
| 5301176 | George v. State | texcrimapp | 2021-11-24 | PE.CulpabilityAndParties; CR.JuryChargeAndPunishment | no | No evidence refuted anticipation, so no robbery instruction. Anticipation is a finding the block takes as input; the rejected bright-line rule is already why it is a separate field |

3 cases formalized (4 opinion rows are duplicate or second texts of a decision, 2 are dissents). Not legal advice.
