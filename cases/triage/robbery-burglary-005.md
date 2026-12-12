# Triage: batch robbery-burglary-005

RB = `TxLaw.Rules.PE.RobberyAndBurglary`.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 2385557 | Ortega v. State | texcrimapp | 1981-12-08 | RB | no | Entry through a screen door to a locked wooden door: whether that space is inside is what the block takes as input (`bodyInside`/`objectInside`). The reversal is for extraneous-offense evidence. |
| 1509985 | Jackson v. State | texcrimapp | 1982-06-09 | RB | yes | texcrimapp-1982-jackson-v-state-1509985 ("not then open to the public" is not an element for a habitation) |
| 1782723 | Marrs v. State | texcrimapp | 1983-03-23 | RB | no | Accomplice corroboration and indictment notice. The entry ruling is an inference that he was inside, which the block takes as input. |
| 1800156 | Britton v. State | texcrimapp | 1983-07-13 | RB | no | Jury charge omitted the culpable mental states; charge sufficiency is not computed. |
| 2388958 | Flournoy v. State | texcrimapp | 1984-02-15 | RB, PE.CulpabilityAndParties | no | Sufficiency of attempted burglary. Attempt is outside RB, and the attempt block takes "beyond preparation" for such an act as input (`Step.other`). |
| 2460847 | Aguilar v. State | texcrimapp | 1985-01-09 | RB | no | Lesser included offense of attempted criminal trespass; not modelled. |
| 1564875 | Ex parte Aaron | texcrimapp | 1985-05-08 | none | no | Habeas: unsigned jury waiver and stipulation of evidence. |
| 5240265 | Ex parte Oliver | texcrimapp | 1986-01-29 | RB | no | Indictment alleged intent to exercise control over property. That this is not intent to commit theft is the input `Aim.theft`; no block computes theft intent. Indictment sufficiency is not modelled. |
| 2461068 | Tolley v. State | texcrimapp | 1986-05-14 | none | no | Accomplice corroboration and inference from recent possession. |
| 1525936 | Browning v. State | texcrimapp | 1986-09-17 | RB | no | Jury charge on a presumption of intent from nighttime entry; inference of intent is not modelled. |
| 2429960 | Alexander v. State | texcrimapp | 1988-05-18 | RB | no | Who may be alleged as "owner" (greater right to possession), in an attempted burglary; the block computes neither. |
| 2412855 | Blankenship v. State | texcrimapp | 1989-11-15 | RB | no | Whether a vacant rent house was a habitation: the block takes `adaptedForOvernight` as input, which is the very finding in issue. |
| 1577235 | Grettenberg v. State | texcrimapp | 1990-05-09 | none | no | Notice that the State would seek a deadly weapon finding. |
| 2438438 | Rivera v. State | texcrimapp | 1991-02-20 | RB | yes | texcrimapp-1991-rivera-v-state-2438438 (§ 30.02(a)(3) asks no intent on entry) |
| 1682022 | Boyd v. State | texcrimapp | 1991-07-03 | none | no | Indictment in a capital case need not say which burglary subdivision; notice only. |
| 2428815 | Camacho v. State | texcrimapp | 1993-10-13 | none | no | Capital murder appeal on jury selection, extraneous offenses and charge requests; sufficiency not challenged. |
| 2432507 | Lawhorn v. State | texcrimapp | 1995-04-05 | RB | no | Legally impossible to intend escape once escape was complete. That turns on the elements of § 38.06, which no block computes; `Aim.felony` is an input, so the holding would have to be typed in. Gap: RB has no notion of a legally impossible intended offense. |
| 1516801 | Alba v. State | texcrimapp | 1995-06-28 | RB | yes | texcrimapp-1995-alba-v-state-1516801 (separate felonies supply the burglary; no "bootstrapping" from the murder) |
| 1774459 | Gomez v. State | texcrimapp | 1998-02-04 | none | no | Lost exhibits and the appellate record. |
| 2387421 | Jones v. State | texcrimapp | 1998-10-28 | RB | yes | texcrimapp-1998-jones-v-state-2387421 (no intent to steal, or no assault, is not robbery) |
