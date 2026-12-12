# Triage: batch existing-047

Opinions that cite a section an existing block models (mostly Penal Code
ch. 31). Not legal advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 4279161 | Heath v. State (5th Court of Appeals) | tex (as listed) | 2015-09-17 | Theft; PE.RepeatFelonyOffenders | yes | `texapp-2015-heath-v-state-4279161`. The document is a motion for extension in the CCA with the court of appeals opinion of 30 July 2015 attached; that opinion is what is tested. |
| 4279571 | McCay v. State | tex (filed in CCA) | 2015-10-02 | PE.CulpabilityAndParties; PE.TheftOfServiceAndMisapplication | no | A petition for review with the court of appeals opinion attached. That opinion decides what an attempt indictment must allege, evidence of intent and consent, and Rule 403; no block computes any of them on stated facts. |
| 4286919 | Woods v. State | texcrimapp (in fact 6th Court of Appeals) | 2015-12-01 | Theft | no | The text is the State's brief, not an opinion; no court applied a rule. |
| 3216110 | Duncan v. State | tex (filed in CCA) | 2016-06-21 | Theft | no | Petition for review with a memorandum dismissing, for want of jurisdiction, an appeal from an order modifying community supervision; no block computes that. |
| 5449616 | State v. Ford | texcrimapp | 2017-09-20 | CR.AppealsArrestAndStrikes (art. 14.01) | no | Fourth Amendment probable cause to arrest for shoplifting; art. 14.01 is not applied and no theft grade is decided. |
| 6243042 | Johnson v. State | texcrimapp | 2018-11-07 | Theft; PE.CulpabilityAndParties | no | Sufficiency of intent and appropriation. The § 7.02(a)(2) holding (the other actor's intent need not be shown) has no input in the block: it would be a claim that only repeats `offenseCommitted` and `wantedOffense`. Value and grade are not disputed. |
| 4566878 | Lang v. State | texcrimapp | 2018-11-21 | none (PE § 31.16) | no | The text held is a dissent only; organized retail theft is not modelled. |
| 4893344 | Johnson v. State | texcrimapp | 2021-06-16 | none | no | Ineffective assistance of counsel; deficiency and prejudice are the court's own findings. |
| 5307789 | State v. Stephens | texcrimapp | 2021-12-15 | EL.AttorneyGeneralProsecution | yes | Already formalized in `texcrimapp-2021-state-v-stephens` (same opinion, ids 5136340 and 5136341; its case.md has no cluster line). Not duplicated. |
| 9431481 | Delarosa v. State | texcrimapp | 2023-10-04 | PE.SexualOffenses | yes | `texcrimapp-2023-delarosa-v-state-9431481` |
| 9499523 | Ex parte McMillan | texcrimapp | 2024-05-01 | PE.RepeatFelonyOffenders | no | The text held is a concurrence only, and it turns on whether a federal sentence with supervised release is a final conviction; the block takes finality as given (a prior in the list). |
| 10603733 | Seward v. Santander | tex | 2025-05-09 | CP.CommonClaims (§ 101.106) | no | Whether an off-duty officer acted within the scope of employment, which the block takes as a fact (`withinScope`), and the public-safety officer's rule, which is not modelled. |
| 10740909 | Joe v. State | texcrimapp | 2025-11-20 | none (PE § 31.18) | no | The text held is a dissent only; cargo theft is not modelled. |
| 10782765 | State v. Coleman | texcrimapp | 2026-01-29 | CR.StatementsAndSuppression (art. 38.23) | no | Turns on the meaning of "impersonate" in PE § 37.11 (not modelled). The block takes whether a statute was broken as a fact. |
| 1769444 | Bullet v. State | texcrimapp | 1976-07-19 | PE.TheftOfServiceAndMisapplication | no | Proof showed diversion (§ 31.04(a)(2)), the information charged deception (a)(1); the block does not model § 31.04(a). |
| 5223553 | Key v. State | texcrimapp | 1977-09-21 | CR.JuryChargeAndPunishment | yes | `texcrimapp-1977-key-v-state-5223553` |
| 1567566 | Chance v. State | texcrimapp | 1979-02-14 | PE.TheftOfServiceAndMisapplication | no | Whether parts fitted in a car repair are "service" (§ 31.01), not modelled; the 1975 value bands have no dated rule. |
| 1522624 | Cortez v. State | texcrimapp | 1979-04-11 | PE.TheftOfServiceAndMisapplication | no | A check passed after the work was done could not be the deception that secured it (§ 31.04(a)(1)), not modelled. |
| 1633504 | Littlefield v. State | texcrimapp | 1979-09-19 | PE.TheftOfServiceAndMisapplication | no | The § 31.04(b) presumption for absconding on a car lease: the block takes `absconded` and `payOnRendering` as facts, and whether they held is the whole dispute, so a claim would only repeat them. |
| 2437645 | Reger v. State | texcrimapp | 1980-05-21 | PE.TheftOfServiceAndMisapplication | no | Sufficiency of intent to avoid payment, citing § 31.04(b)(1): whether he "absconded" is not stated apart from the holding. The 1975 grade bands have no dated rule. |

Testable: 4 (three formalized here, one already formalized). Not testable: 16.
