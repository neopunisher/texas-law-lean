# Triage: batch existing-011

Random-sample opinions citing a section an existing block models. A duplicate
is another CourtListener cluster of an opinion already covered. Not legal
advice.

20 opinions, 8 testable. 23 statements, all proved by the kernel except one
that fails (Matthews). The checker marks 21 of the 23 stale (no dated rules),
including the failing one, so its own failing count is zero. CourtListener
dates are used.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 1534249 | Smith v. State | texcrimapp | 1971-05-19 | CR.CriminalLimitations | yes | texcrimapp-1971-smith-v-state-1534249 (weak: misdemeanor theft charged five days later) |
| 5220263 | Cotton v. State | texcrimapp | 1975-06-04 | CR.CriminalLimitations | no | Holds limitations does not apply to a motion to revoke probation. The block computes timeliness of an indictment or information and has no view on which instruments the statute reaches. |
| 1786239 | Cooper v. State | texcrimapp | 1975-09-23 | CR.CriminalLimitations | yes | texcrimapp-1975-cooper-v-state-1786239 |
| 2376580 | Ex parte Davila | texcrimapp | 1975-12-17 | PE.SexualOffenses | yes | texcrimapp-1975-ex-parte-davila-2376580 (age of consent 17 under the new Code) |
| 1737809 | Vasquez v. State | texcrimapp | 1977-11-16 | CR.CriminalLimitations | yes | texcrimapp-1977-vasquez-v-state-1737809 (the block counts any pending indictment; it has no validity field) |
| 2439790 | Ex parte Ward | texcrimapp | 1978-01-18 | CR.CriminalLimitations | no | Decides that a justice court is not a "court of competent jurisdiction" for tolling a felony, which the block leaves to the caller. The one-year period then in force for Chapter 21 felonies is not in the block. |
| 1776355 | Black v. State | texcrimapp | 1982-06-09 | PE.RobberyAndBurglary | no | Sufficiency of the evidence of serious bodily injury, which the block takes as an input. Art. 12.05 appears only in a concurrence. |
| 1517216 | Ex parte Matthews | texcrimapp | 1996-10-23 | CR.CriminalLimitations | yes | texcrimapp-1996-ex-parte-matthews-1517216 (one claim fails: absence tolls only once a person is "the accused", which the block does not carry) |
| 1662539 | Puente v. State | texcrimapp | 2002-03-20 | CR.CriminalLimitations | yes | texcrimapp-2002-puente-v-state-1662539 (footnote 7: misdemeanor limitations ran on 1 March 2000) |
| 2936535 | Hernandez v. State | texcrimapp | 2004-02-04 | CR.CriminalLimitations | no | Duplicate of cluster 1652100, formalized in texcrimapp-2004-hernandez-v-state. |
| 4260867 | Carter v. State (State's brief) | tex (in fact 7th Court of Appeals) | 2015-01-06 | CR.CriminalLimitations | no | A party's brief, not an opinion; no court applied a rule. |
| 4301638 | State v. Drummond | texcrimapp | 2016-09-28 | CR.CriminalLimitations | no | Decides that the document filed was both a complaint and an information, which no block computes. The offense date and the date of the second indictment are not stated. |
| 6243039 | Marks v. State (dissents) | texcrimapp | 2018-10-03 | CR.CriminalLimitations | no | The cluster holds dissenting opinions only; decides nothing. |
| 1718219 | Jones v. State | texcrimapp | 1991-01-23 | CR.ReleaseBecauseOfDelay | yes | texcrimapp-1991-jones-v-state-1718219 (late declaration of readiness; the block's ruling cites this case) |
| 2947416 | Ex parte Gill (Tommy John Gill) | texcrimapp | 2013-11-20 | CR.ReleaseBecauseOfDelay | no | Duplicate of cluster 2947415, formalized in texcrimapp-2013-ex-parte-gill. |
| 4897401 | Ex parte Lanclos | texcrimapp | 2021-06-30 | CR.ReleaseBecauseOfDelay | yes | texcrimapp-2021-ex-parte-lanclos-4897401 |
| 4897400 | Ex parte Lanclos (Yeary, J., dissenting) | texcrimapp | 2021-06-30 | CR.ReleaseBecauseOfDelay | no | Dissent only; decides nothing. |
| 5287190 | State v. Lopez | texcrimapp | 2021-09-29 | CR.ReleaseBecauseOfDelay | no | Constitutional speedy trial under Barker v. Wingo, which no block computes. Art. 17.151 appears only in the appellee's account and is not decided. |
| 2416823 | Jones v. State (Clinton, J., dissenting from denial of rehearing) | texcrimapp | 1990-09-12 | CR.JurySizeAndPeremptoryChallenges | no | Rehearing denied without opinion; art. 33.01 is cited only in the dissent. |
| 1616490 | Hatch v. State | texcrimapp | 1997-12-10 | CR.JurySizeAndPeremptoryChallenges | no | Holds that the parties may agree to fewer than twelve jurors. The block lists verdicts by fewer jurors as not modelled and has no waiver input. |
