# Triage: batch assault-005

20 rows read; 7 testable and formalized (one more row is a second copy of one of them).

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 2376692 | Vaughn v. State | texcrimapp | 1975-12-10 | PE.AssaultGrading; PE.RobberyAndBurglary | yes | intent to injure a child is intent to commit a felony; texcrimapp-1975-vaughn-v-state-2376692 |
| 1512779 | Ronk v. State | texcrimapp | 1976-12-01 | PE.AssaultGrading | no | omission to get medical care under the 1974 § 22.04 (indictment alleged no duty); the block returns notModelled for omissions then, and no block computes § 6.01(c) |
| 1783729 | Ronk v. State | texcrimapp | 1979-01-17 | none | no | vindictive reindictment for murder (Blackledge v. Perry) |
| 1510251 | Phillips v. State | texcrimapp | 1979-10-24 | PE.AssaultGrading | yes | a boy of 14 years 1 month is a child; texcrimapp-1979-phillips-v-state-1510251 |
| 1509200 | Pickering v. State | texcrimapp | 1980-02-06 | PE.AssaultGrading | yes | bruises and small burns are not serious bodily injury; texcrimapp-1980-pickering-v-state-1509200 |
| 2455925 | Johnson v. State | texcrimapp | 1984-06-20 | PE.AssaultGrading | no | sufficiency of proof of intent; 2 February 1980 is in the block's notModelled window for § 22.04 |
| 1531149 | Montelongo v. State | texcrimapp | 1984-12-05 | PE.AssaultGrading | yes | negligent death of a child is injury to a child; texcrimapp-1984-montelongo-v-state-1531149 |
| 2468550 | Moore v. State | texcrimapp | 1988-03-30 | none | no | validity of an order granting a new trial, and acquittal that follows; no § 22.04 rule applied |
| 1495752 | Holley v. State | texcrimapp | 1989-02-22 | PE.AssaultGrading; PE.CapitalMurder | no | jury charge on felony murder; turns on which grades of 1983 injury to a child were felonies, a window the block does not model (notModelled), and on charge construction |
| 1775712 | Cates v. State | texcrimapp | 1989-06-07 | CR.StatementsAndSuppression | no | the only dispute is whether a DHR investigator was a law-enforcement agent, which the block takes as an input (`Listener.policeAgent`) |
| 1636941 | Florio v. State | texcrimapp | 1990-02-07 | PE.AssaultGrading | no | no omission liability without a statutory duty, June 1985; notModelled window (the element helper `s2204a` would accept assumed care, a 1989 rule, if misused on that day) |
| 2456461 | Coffey v. State | texcrimapp | 1990-09-12 | none | no | witness invoking the Fifth Amendment and jury argument |
| 5259023 | Cooper v. State | texcrimapp | 1994-06-15 | none | no | only a dissent from refusing the State's petition; no holding |
| 1504553 | Hawkins v. State | texcrimapp | 1994-06-22 | PE.AssaultGrading | yes | assumed care creates a duty to act without a familial one; element test only, since `injuryGradeOn` is notModelled in 1991; texcrimapp-1994-hawkins-v-state-1504553 |
| 1640345 | Schultz v. State | texcrimapp | 1996-04-17 | none | no | mental state for child abandonment, § 22.041, which no block computes |
| 1754580 | Collier v. State | texcrimapp | 1999-09-29 | none | no | power of a court of appeals to reform to a lesser offense not charged to the jury; no block computes reformation |
| 1573449 | Goodman v. State | texcrimapp | 2001-11-21 | none | no | standard of factual-sufficiency review |
| 2332423 | Stuhler v. State | texcrimapp | 2007-01-24 | PE.AssaultGrading | yes | constipation is not serious bodily injury; mental-injury theory remains; texcrimapp-2007-stuhler-v-state-2332423 |
| 1753581 | Villanueva v. State | texcrimapp | 2007-06-27 | PE.AssaultGrading | yes | grades by act and by omission (double jeopardy itself not modelled); texcrimapp-2007-villanueva-v-state-1753581 |
| 2938907 | Villanueva, Gregory Lee | texcrimapp | 2007-06-27 | PE.AssaultGrading | no | second copy of the 1753581 opinion; tested there |
