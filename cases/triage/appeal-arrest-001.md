# Triage: appeal-arrest-001

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 1471018 | Thompson v. State | texcrimapp | 1969-09-22 | CR.AppealsArrestAndStrikes (art. 14.01) | no | Arrest of January 1964, before the text the block has (28 August 1967). The point is also whether what was seen through a window gave probable cause, which the block takes as the input `perceived`. |
| 2460391 | Lara v. State | texcrimapp | 1971-03-17 | CR.AppealsArrestAndStrikes | yes | texcrimapp-1971-lara-v-state-2460391 |
| 1728547 | Denny v. State | texcrimapp | 1971-11-02 | CR.AppealsArrestAndStrikes; CR.StatementsAndSuppression (art. 38.23) | yes | texcrimapp-1971-denny-v-state-1728547 |
| 5214663 | Daniels v. State | texcrimapp | 1972-01-26 | CR.AppealsArrestAndStrikes | no | Whether a tip plus a watched "purported sale" gave reason to believe a felony was being committed in view. That is the value of `perceived`; a claim would restate the holding. |
| 1503795 | White v. State | texcrimapp | 1974-07-02 | CR.StatementsAndSuppression | no | The right to arrest was not questioned. Decided on a station-house car search: whether it was incident to the arrest (an input of the block) and whether exigency excused a warrant (not computed for vehicles). |
| 1790749 | Henderson v. State | texcrimapp | 1979-06-13 | none | no | Escape information defective because "breach of the peace" is not an offense. A pleading ruling; art. 14.01 appears only in a footnote. |
| 1632475 | Brown v. State | texcrimapp | 1980-01-23 | CR.AppealsArrestAndStrikes | yes | texcrimapp-1980-brown-v-state-1632475 |
| 2409491 | Hardison v. State | texcrimapp | 1980-05-07 | none (art. 14.04 not modelled) | no | Arrest unauthorized under art. 14.04 for want of a showing of imminent escape. Art. 14.01 is only in the dissent. |
| 1770662 | Gill v. State | texcrimapp | 1981-12-23 | CR.StatementsAndSuppression (art. 38.23) | yes | texcrimapp-1981-gill-v-state-1770662 (claim fails: no limit on the scope of a vehicle search) |
| 2468149 | Bain v. State | texcrimapp | 1984-09-19 | none (art. 14.04 not modelled) | no | Arrest upheld because he was in the process of escaping (art. 14.04). The court found he was not arrested for the trespass the State relied on under art. 14.01. |
| 1755695 | Pichon v. State | texcrimapp | 1984-11-14 | CR.StatementsAndSuppression | no | In-court identification not tainted by an illegal arrest. Independence from the arrest is an input of the block, so a claim would restate the holding. |
| 1568820 | Stull v. State | texcrimapp | 1989-06-07 | CR.AppealsArrestAndStrikes | no | Whether departing youths plus earlier information showed an offense in view. That is the value of `perceived` (`innocentConductOnly`, whose docstring cites this case). |
| 2461261 | Rance v. State | texcrimapp | 1991-06-19 | none | no | Probable cause on an unrecalled broadcast description, under art. 14.03; the court expressly did not address art. 14.01. |
| 1534002 | Young v. State | texcrimapp | 1999-04-26 | none (necessity not modelled) | no | Ineffective assistance: no necessity instruction is due when the defendant denies the acts. Whether the citizen's arrest was lawful was not decided. |
| 1960022 | McGee v. State | texcrimapp | 2003-04-23 | CR.AppealsArrestAndStrikes | no | Whether a tip plus smelled and seen marihuana smoke gave probable cause under art. 14.01(b): the value of `perceived` (`conductMatchingReport`, whose docstring cites this case). The reasonableness of the body cavity search is not computed. |
| 2938597 | Miles v. State | texcrimapp | 2007-10-17 | CR.AppealsArrestAndStrikes; CR.StatementsAndSuppression | yes | texcrimapp-2007-miles-v-state-2938597 (art. 38.23 claim fails: block lacks the private-person pursuit rule of this case) |
| 4311580 | Major Thomas Davis v. State | tex (listed) | 2016-10-07 | none | no | Not an opinion: the sample text is an appellant's brief on court costs filed in the Third Court of Appeals. |
| 10603732 | Seward v. Santander | tex | 2025-05-09 | none | no | The sample holds only a concurrence on vicarious liability; art. 14.01 is mentioned in passing. |
| 1526207 | Gunter v. State | texcrimapp | 1967-12-06 | CR.StatementsAndSuppression; CR.AppealsArrestAndStrikes (art. 15.17) | yes | texcrimapp-1967-gunter-v-state-1526207 |
| 2412261 | Charles v. State | texcrimapp | 1967-12-13 | CR.StatementsAndSuppression (former art. 38.22) | yes | texcrimapp-1967-charles-v-state-2412261 |

## Notes on the blocks

- Gill: `vehicleSearch` is justified by contraband anywhere "in the vehicle", with no
  field for the part searched.
- Miles: a private person's traffic violation in an authorized pursuit is not
  excluded; `violation` excludes on any `brokeStatute`.
- Charles: former art. 38.22 as quoted (1965 text) asked for both the magistrate's
  and the officer's warning; `statutoryBars` accepts either before 29 August 1977.
- Charles: `mirandaViolated` keys on the statement date, though its docstring says
  trials from 13 June 1966.
- Gunter: `breached` asks arrests before 28 August 1967 for warnings the 1965 text
  of art. 15.17 did not require.
- Art. 14.01 claims need a `Day` in them, or they are marked stale for amendments to
  the block's other articles.

Not legal advice.
