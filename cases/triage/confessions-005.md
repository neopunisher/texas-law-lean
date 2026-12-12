# Triage: batch confessions-005

Random-sample opinions citing Code of Criminal Procedure arts. 38.14, 38.22 or
38.23. Blocks: `CR.StatementsAndSuppression` and, for warrantless arrests,
`CR.AppealsArrestAndStrikes` (art. 14.01). Not legal advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 1659874 | Morr v. State | texcrimapp | 1982-04-21 | CR.StatementsAndSuppression | yes | texcrimapp-1982-morr-v-state-1659874 (disputed traffic violation, so a 38.23 jury instruction) |
| 1518574 | Fry v. State | texcrimapp | 1982-10-06 | CR.StatementsAndSuppression | no | On rehearing, arrest upheld under art. 14.04 (offenders about to escape). No block computes 14.04; the escape question is an input field. |
| 1753238 | Brown v. State | texcrimapp | 1983-09-14 | CR.StatementsAndSuppression | no | On remand: Tex. Const. art. I, § 9 is no stricter than the Fourth Amendment on plain view. A question of law the block takes as given; the facts are not restated. |
| 1574313 | Henrich v. State | texcrimapp | 1985-07-24 | CR.StatementsAndSuppression | no | Whether a State Bar disciplinary rule is a "law" under art. 38.23. The block has no input for the kind of rule; entering `brokeStatute := false` would be the holding itself. |
| 2370262 | Beasley v. State | texcrimapp | 1987-03-11 | CR.StatementsAndSuppression; CR.AppealsArrestAndStrikes | yes | texcrimapp-1987-beasley-v-state-2370262 (confession after unlawful home arrest, taint not removed) |
| 1679457 | Imo v. State | texcrimapp | 1991-12-11 | none | no | Whether the brief raised art. 38.23; remanded without deciding suppression. |
| 1517713 | Nelson v. State | texcrimapp | 1992-11-25 | CR.AppealsArrestAndStrikes; CR.StatementsAndSuppression | yes | texcrimapp-1992-nelson-v-state-1517713 (arrest for an offense in view; statements admitted) |
| 1750759 | Erdman v. State | texcrimapp | 1993-05-19 | CR.StatementsAndSuppression | no | Breath-test consent involuntary because of warnings beyond art. 6701l-5. Voluntariness of consent is the block's input; no implied-consent block. |
| 2385120 | Gurrola v. State | texcrimapp | 1994-02-09 | CR.StatementsAndSuppression | no | Whether an argument and walking away gave reasonable suspicion. The block takes that as `specificFacts`. |
| 1640211 | Atkinson v. State | texcrimapp | 1996-05-01 | CR.StatementsAndSuppression | yes | texcrimapp-1996-atkinson-v-state-1640211 (38.23 instruction on a disputed breath-test observation period) |
| 1677615 | Bauder v. State | texcrimapp | 1996-05-08 | none | no | Double jeopardy after a mistrial provoked by the prosecutor. |
| 2448514 | State v. Johnson | texcrimapp | 1996-11-20 | CR.StatementsAndSuppression | yes | texcrimapp-1996-state-v-johnson-2448514 (art. 38.23 reaches private persons) |
| 2382073 | Dunn v. State | texcrimapp | 1997-09-17 | CR.StatementsAndSuppression | yes | texcrimapp-1997-dunn-v-state-2382073 (unsigned arrest warrant, good-faith exception) |
| 1762401 | Baptist Vie Le v. State | texcrimapp | 1999-05-19 | none | no | Where a juvenile may be taken before a statement (Fam. Code §§ 52.02, 52.025). No block; juveniles are not modelled. |
| 1426616 | State v. $217,590.00 in United States Currency | tex | 2000-05-25 | CR.StatementsAndSuppression | no | Civil forfeiture: standard of review and voluntariness of consent to search, which is the block's input. |
| 2335511 | Gonzales v. State | texcrimapp | 2002-02-13 | CR.StatementsAndSuppression | no | Failure to notify a juvenile's parents does not exclude a statement without a causal connection; remanded to decide it. The block has no causal-connection input (possible gap: `violation` excludes on any `brokeStatute`), so either value of that field only restates an answer. |
| 1477099 | Hanks v. State | texcrimapp | 2004-06-23 | none | no | No factual-sufficiency review of a jury's implied art. 38.23 finding. |
| 2936214 | Woodard v. State | texcrimapp | 2004-10-20 | CR.StatementsAndSuppression; CR.AppealsArrestAndStrikes | yes | texcrimapp-2004-woodard-v-state-2936214 (lineup after unlawful arrest out; third-party consent search in) |
| 1577308 | Gallups v. State | texcrimapp | 2004-12-08 | CR.AppealsArrestAndStrikes | no | Home arrest lawful under arts. 14.03(a)(1) and 14.05; neither is modelled, and "suspicious place" is an input field. |
| 1507483 | Montanez v. State | texcrimapp | 2006-04-26 | none | no | Preservation and the standard of appellate review of a consent finding. |
