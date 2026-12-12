# Triage: batch existing-034

20 opinions read; 4 testable and formalized (14 claims, all proved, none stale,
disputed or failing). One row per opinion. All 20 cite Penal Code § 12.42; the
block that models it is `PE.RepeatFelonyOffenders` ("12.42 block" below). In
most of them the enhancement was only recited.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 5255982 | Randle v. State | texcrimapp | 1993-01-20 | PE.RepeatFelonyOffenders | no | Ineffective assistance: counsel let a plea offer lapse. No block computes Strickland; the life sentence under § 12.42 is only recited. |
| 2388286 | Handle v. State | texcrimapp | 1993-01-20 | PE.RepeatFelonyOffenders | no (duplicate) | The same opinion as cluster 5255982 (No. 889-91, reported as Handle). |
| 2429549 | Thorpe v. State | texcrimapp | 1993-10-27 | PE.RepeatFelonyOffenders; HS.ControlledSubstancePossession | no | Whether the non-drug remainder was an "adulterant or dilutant" under the 1989 statute, whose definition the court read to require intent to add bulk. The possession block takes aggregate weight as an input and models the later ladder. |
| 1494013 | Ex parte Broxton | texcrimapp | 1994-11-16 | PE.RepeatFelonyOffenders | no | Double jeopardy from using an unadjudicated offense at capital punishment. No block computes it; § 12.42 appears in a footnote by analogy. |
| 1634190 | Enos v. State | texcrimapp | 1994-12-14 | PE.RepeatFelonyOffenders | no | Whether art. 56.03(g) takes victim impact statements out of the Gaskin rule. Not modelled. |
| 2405708 | Hill v. State | texcrimapp | 1996-01-10 | PE.RepeatFelonyOffenders; PE.AssaultGrading | no | Deadly-weapon finding for chains used in injury to a child by omission, and the special-issue and parole charges. The block takes "capable of causing death" as an input (the finding itself), and does not model § 22.04 for a 1991 omission. |
| 2462744 | Ex parte Beck | texcrimapp | 1996-05-22 | PE.RepeatFelonyOffenders | yes | `texcrimapp-1996-ex-parte-beck-2462744` (1995 state jail felony not reachable by § 12.42(d); 25 years exceeds the maximum). |
| 2419627 | Monreal v. State | texcrimapp | 1997-06-11 | PE.RepeatFelonyOffenders | no | Ineffective assistance from a claimed conflict of interest. Not modelled. |
| 2460055 | Brooks v. State | texcrimapp | 1997-11-26 | PE.RepeatFelonyOffenders | no | Whether an enhancement must be pled in the indictment (it need not). Neither the 12.42 block nor CR.PleasAndWaivers computes pleading of enhancements. |
| 2452995 | Johnson v. State | texcrimapp | 1998-10-07 | CR.AppealsArrestAndStrikes | no | Art. 35.16 challenge of jurors who would not consider the minimum for a principal (as against a party). The block takes the juror's stance as an input and has no principal/party field, so choosing "would not consider the minimum" is the holding itself. |
| 1799477 | Sadler v. State | texcrimapp | 1998-10-07 | CR.AppealsArrestAndStrikes | no | Jurors who would not consider the minimum if a child was present are not challengeable. The block cannot distinguish a refusal tied to the case's facts from a refusal of the legal range; picking the stance decides the case. |
| 1870373 | Ex parte Birdwell | texcrimapp | 1999-12-15 | PE.RepeatFelonyOffenders | no | Waiver of double jeopardy by an agreed second prosecution. Not modelled; the later § 12.42 enhancement is background. |
| 1580811 | State v. Webb | texcrimapp | 2000-03-01 | PE.RepeatFelonyOffenders | yes | `texcrimapp-2000-state-v-webb-1580811` (state jail felony enhanced under (a)(2) is not enhanced again under (d)). |
| 1463831 | Campbell v. State | texcrimapp | 2001-03-07 | PE.RepeatFelonyOffenders; HS.ControlledSubstanceDelivery | yes | `texcrimapp-2001-campbell-v-state-1463831` (two state jail priors give third degree; the block already records this opinion as its ruling). |
| 2358937 | Pettigrew v. State | texcrimapp | 2001-06-20 | PE.RepeatFelonyOffenders | no | Stacking sentences under art. 42.08. Not modelled. |
| 2936122 | Griffith v. State | texcrimapp | 2003-10-01 | PE.RepeatFelonyOffenders | no | Whether former rape and aggravated rape are offenses listed in § 12.42(c)(2)(B). The block takes that as the input `c2B`, so a claim would only repeat the holding. |
| 2936532 | State v. Kersh | texcrimapp | 2004-02-04 | CR.AppealsArrestAndStrikes | no (duplicate) | The same case as cluster 1652124 (group 1). Whether ignoring enhancement findings is a complaint about the "sentence" is the choice of `SentenceComplaint`, an input. |
| 1401328 | Harris v. State | texcrimapp | 2005-01-12 | HS.MarihuanaGrading; PE.RepeatFelonyOffenders | yes | `texcrimapp-2005-harris-v-state-1401328` (with no enhancement found, ten years was authorized; the record finding is an input). |
| 2937078 | Harris, Jonathan Merchant | texcrimapp | 2005-01-12 | PE.RepeatFelonyOffenders | no (duplicate) | The same opinion as cluster 1401328, formalized there. |
| 2936989 | Howell v. State | texcrimapp | 2005-03-09 | PE.RepeatFelonyOffenders | no | A challenge to proof of the § 12.42(d) sequence is not forfeited; remanded for the court of appeals to decide sufficiency. Offense dates are not stated and nothing was computed. |
