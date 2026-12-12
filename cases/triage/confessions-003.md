# Triage: batch confessions-003

Random-sample opinions citing Code of Criminal Procedure art. 38.22 (some also
38.23 or 38.14). Block: `TxLaw.Rules.CR.StatementsAndSuppression` (written for
this group; "CR.Statements" below). Not legal advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 1680112 | Faulder v. State | texcrimapp | 1979-04-18 | CR.Statements | no | Whether asking for "a couple of days to get this straight" invoked silence. That classification is the block's `invocation` input, so a claim would only restate the holding. |
| 2445079 | Ruth v. State | texcrimapp | 1979-05-16 | CR.Statements | yes | texcrimapp-1979-ruth-v-state-2445079 (fails: suspected block error, `inCustody` asks for a police station before manifested probable cause counts) |
| 5233104 | Prescott v. State | texcrimapp | 1982-12-15 | CR.Statements | yes | texcrimapp-1982-prescott-v-state-5233104 |
| 5234389 | Coleman v. State | texcrimapp | 1983-07-13 | CR.Statements | yes | texcrimapp-1983-coleman-v-state-5234389 |
| 2388790 | Daniel v. State | texcrimapp | 1984-02-15 | CR.Statements | yes | texcrimapp-1984-daniel-v-state-2388790 |
| 2454245 | Ingham v. State | texcrimapp | 1984-10-17 | CR.Statements | yes | texcrimapp-1984-ingham-v-state-2454245 |
| 1531046 | Paez v. State | texcrimapp | 1984-12-05 | CR.Statements | no | Held that a child-welfare caseworker was not acting for the police and that no interrogation was shown. Those are the block's `listener` and `prompt` inputs; the answer follows from them. |
| 1618485 | Adams v. State | texcrimapp | 1985-02-27 | CR.Statements | yes | texcrimapp-1985-adams-v-state-1618485 (art. 38.14 corroboration) |
| 1565150 | Madden v. State | texcrimapp | 1985-05-22 | CR.Statements | yes | texcrimapp-1985-madden-v-state-1565150 (art. 38.22 § 6; a thin, one-field test) |
| 1756403 | Armstrong v. State | texcrimapp | 1985-11-27 | CR.Statements | no | Due-process voluntariness on length of detention, access to family, polygraph and covert taping, none of which the block reads; art. 38.22 was not raised. Sufficiency of the warrant affidavit is an input to the block. |
| 2458171 | Ranson v. State | texcrimapp | 1986-04-09 | CR.Statements | no | Decided on preservation and harmless error. Only the dissent applies § 3(a) as then in force. |
| 2436723 | Zimmerman v. State | texcrimapp | 1988-04-20 | CR.Statements | yes | texcrimapp-1988-zimmerman-v-state-2436723 (pre-1977 custody rule) |
| 2446380 | Port v. State | texcrimapp | 1990-04-25 | CR.Statements | yes | texcrimapp-1990-port-v-state-2446380 |
| 2369299 | Jones v. State | texcrimapp | 1990-05-02 | CR.Statements | yes | texcrimapp-1990-jones-v-state-2369299 (fails: two suspected block errors, invocation bar ignores the prompt; no "normally attendant to arrest" exception beyond booking) |
| 2383645 | Romero v. State | texcrimapp | 1990-11-21 | CR.Statements | yes | texcrimapp-1990-romero-v-state-2383645 |
| 2411774 | Almanza v. State | texcrimapp | 1992-09-16 | CR.Statements | no | Whether finding heroin verified "it's my personal stuff" under § 3(c). That is the block's `factFoundTrue` input. |
| 2413947 | Tigner v. State | texcrimapp | 1996-05-22 | CR.Statements | yes | texcrimapp-1996-tigner-v-state-2413947 (tests the 20-day count only; that voir dire is "the proceeding" is taken as input) |
| 2408528 | Creager v. State | texcrimapp | 1997-09-10 | CR.Statements | no | Remanded without deciding admissibility. Held the "for or against" per se rule covers only pre-interrogation warnings; the block has no field for later remarks. Note for the block: the court said the promise test alone does not settle voluntariness, and `involuntary` has no wider totality input. |
| 2185148 | Johnson v. State | texcrimapp | 2002-04-10 | none | no | Harm from a missing written jury waiver (art. 1.13). Art. 38.22 appears only in the dissent. |
| 1580118 | Vega v. State | texcrimapp | 2002-06-26 | none | no | Juvenile statement taken in Illinois: Family Code title 3 controls, and the block does not model juveniles. Choice of law. |
