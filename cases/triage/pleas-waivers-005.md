# Triage: pleas-waivers-005

Block under test: `TxLaw.Rules.CR.PleasAndWaivers` (arts. 26.13, 1.13, 1.14, 1.15).
20 opinions decided: 13 formalized, 7 not testable. Two formalized cases have a
failing claim (Richards, Carranza). Not legal advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 2407166 | Alvarez v. State | texcrimapp | 1974-07-17 | CR.PleasAndWaivers | yes | misstated range before 1975 reversed; `texcrimapp-1974-alvarez-v-state-2407166` |
| 1792372 | Standley v. State | texcrimapp | 1975-01-15 | CR.PleasAndWaivers | yes | missing element raised first on appeal before 1985; `texcrimapp-1975-standley-v-state-1792372` |
| 2438710 | Woodberry v. State | texcrimapp | 1977-03-09 | CR.PleasAndWaivers | no | duty to withdraw a jury plea when evidence of innocence appears; the block leaves it out |
| 2457440 | Richards v. State | texcrimapp | 1978-03-01 | CR.PleasAndWaivers | yes | no fear/persuasion inquiry needed after 1975; FAILS on the jury-plea exception to the "not binding" admonishment; `texcrimapp-1978-richards-v-state-2457440` |
| 5224497 | Ex parte Sealey | texcrimapp | 1978-03-29 | none | no | the admonishment complaint is rejected for want of a record on habeas; the other ground is in pari materia, not a block here |
| 2363218 | Bass v. State | texcrimapp | 1979-01-31 | CR.PleasAndWaivers | yes | no (a)(2) withdrawal right without a rejected bargain; broken promise; `texcrimapp-1979-bass-v-state-2363218` |
| 1724197 | Johnson v. State | texcrimapp | 1981-04-08 | CR.PleasAndWaivers | yes | no art. 26.13 admonishment on a misdemeanor; `texcrimapp-1981-johnson-v-state-1724197` |
| 1718835 | Morgan v. State | texcrimapp | 1985-03-06 | CR.PleasAndWaivers | yes | art. 44.02 pretrial-motion exception (narrow); `texcrimapp-1985-morgan-v-state-1718835` |
| 1625272 | Rodriguez v. State | texcrimapp | 1985-04-17 | CR.PleasAndWaivers | yes | art. 1.15 evidence by judicial confession; art. 44.02; `texcrimapp-1985-rodriguez-v-state-1625272` |
| 1782496 | Scott v. State | texcrimapp | 1985-05-22 | none | no | a magistrate's authority over a "negotiated" plea under art. 1918c; no block computes it |
| 1793472 | Shannon v. State | texcrimapp | 1986-04-30 | CR.PleasAndWaivers | no | the question is the remedy for an unfulfillable bargain (resentencing or withdrawal), which the block does not compute; a voluntariness claim would only restate the court's premise that the promise was unfulfillable |
| 2459734 | Ray v. State | texcrimapp | 1996-03-27 | none | no | when the art. 42.12 § 5(a) deferred-adjudication warning is due; not an art. 26.13 admonishment and no block computes it |
| 2408413 | Ex parte Morrow | texcrimapp | 1997-05-21 | CR.PleasAndWaivers | no | habeas; whether a kept money-return promise improperly induced the plea, and counsel's advice on collateral consequences; the block has no field for a lawful kept promise, so all-false facts would be the court's conclusion |
| 2419604 | Cain v. State | texcrimapp | 1997-06-18 | CR.PleasAndWaivers | yes | omitted deportation warning harmless to a citizen; `texcrimapp-1997-cain-v-state-2419604` |
| 2393844 | High v. State | texcrimapp | 1998-03-11 | CR.PleasAndWaivers | yes | omitted range is not automatic reversal; `texcrimapp-1998-high-v-state-2393844` |
| 1620080 | Carranza v. State | texcrimapp | 1998-11-25 | CR.PleasAndWaivers | yes | FAILS: already-removable noncitizen held harmed, the block says `weighed`; `texcrimapp-1998-carranza-v-state-1620080` |
| 1760121 | Martinez v. State | texcrimapp | 1998-12-09 | CR.PleasAndWaivers | yes | misstated maximum, substantial compliance; `texcrimapp-1998-martinez-v-state-1760121` |
| 1961089 | Perez v. State | texcrimapp | 2000-02-09 | none | no | disqualified juror, art. 44.46; art. 26.13 appears only through Cain, and `AppealsArrestAndStrikes` does not model art. 44.46 |
| 1877619 | Burnett v. State | texcrimapp | 2002-10-30 | CR.PleasAndWaivers | yes | omitted range harmless where the record shows he knew; `texcrimapp-2002-burnett-v-state-1877619` |
| 1384959 | Aguirre-Mata v. State | texcrimapp | 2003-05-14 | CR.PleasAndWaivers | yes | same, reaffirmed against a due-process theory; `texcrimapp-2003-aguirre-mata-v-state-1384959` |
