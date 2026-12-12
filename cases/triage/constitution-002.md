# Triage: batch constitution-002

Random-sample opinions citing Tex. Const. art. I §§ 15 and 17 (some also §§ 13,
art. II § 1), checked against `TxLaw.Rules.CN.BillOfRightsAndProperty`
("CN.BillOfRightsAndProperty" below). Not legal advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 1497571 | Bullard v. State | texcrimapp | 1977-02-16 | CN.BillOfRightsAndProperty | yes | texcrimapp-1977-bullard-v-state-1497571 (no jury on punishment; the block names this case as its source) |
| 2363455 | Franklin v. State | texcrimapp | 1978-12-20 | none | no | Whether a jury may recommend misdemeanor probation of jail time but not the fine (art. 42.13). Art. I § 15 is only background; no block computes the rule. |
| 1714503 | Ex parte Johnson | texcrimapp | 1985-10-09 | none | no | Unauthorized fine on an enhanced felony and retroactive use of the 1985 reformation statute (art. 37.10(b)). `PE.RepeatFelonyOffenders` does not model fines; nothing models art. I § 16. |
| 2402201 | Castleberry v. Branscum | tex | 1986-07-02 | CN.BillOfRightsAndProperty | no | Held that disregarding the corporate fiction is a fact question for the jury. `judgeMayDecideFact` takes as input that there is a fact question, which is the point decided (fact or law), so a claim would be circular. No block models veil piercing. |
| 2382235 | State Farm Lloyds v. Nicolau | tex | 1997-10-02 | CN.BillOfRightsAndProperty | yes | tex-1997-state-farm-v-nicolau-2382235 (only the scope of review: no-evidence yes, reweighing no) |
| 4147666 | Hanks v. City of Port Arthur | tex | 1932-04-06 | none | no | Charter condition of notice of a street defect before the injury is void. `Notice` holds only days allowed after an injury; `abrogationViolates` says the provision did not do what it tests (the court said it did not abolish the claim). |
| 4157169 | City of Waco v. Roberts | tex | 1932-04-06 | CN.BillOfRightsAndProperty | yes | tex-1932-waco-v-roberts-4157169 (FAILS: `noticeBars` has no exception for a taking claim under § 17) |
| 5081867 | Housing Authority v. Higginbotham | tex | 1940-06-26 | none | no | Public use for low rent housing; `publicUseAllowed` answers `none` before 2009. The delegation is to a public authority, not a private one. |
| 4190509 | State v. Hale | tex | 1941-01-22 | CN.BillOfRightsAndProperty | yes | tex-1941-state-v-hale-4190509 (FAILS: the block applies the 2004 knowledge test to a 1927 damaging) |
| 1658253 | H. Rouw Co. v. Texas Citrus Commission | tex | 1952-01-30 | none | no | The citrus commission tax held an unequal occupation tax (art. VIII § 1); the § 17 attack on the Act was not reached. No block computes the rule decided. |
| 2382521 | City of Amarillo v. Stockton | tex | 1958-03-12 | CN.BillOfRightsAndProperty | yes | tex-1958-amarillo-v-stockton-2382521 (no § 17 liability for lateral support without fault) |
| 1666267 | Texas Power & Light Co. v. Cole | tex | 1958-04-30 | none | no | Amending a condemnation petition to narrow an easement, and the jury charge on value. Possession on deposit is recited, not decided; compensation amount is not modelled. |
| 2381894 | Maher v. Lasater | tex | 1962-02-21 | none | no | A road across a neighbour for one owner's private use is void under § 17. `publicUseAllowed` answers `none` before 2009, though the ban on a purely private taking was settled: a possible gap in the block. |
| 2405518 | City of Abilene v. Downs | tex | 1963-04-17 | none | no | Venue, and when limitations accrued for sewage plant odors (when they became a nuisance). No block computes accrual or nuisance. |
| 2427574 | State v. Shoppers World, Inc. | tex | 1964-05-27 | none | no | Construction of the Sunday closing law's emergency exemption to avoid vagueness (art. I § 10). |
| 1735744 | City of Houston v. Renault, Inc. | tex | 1968-07-17 | CN.BillOfRightsAndProperty | yes | tex-1968-houston-v-renault-1735744 |
| 1656060 | City of Beaumont v. Marks | tex | 1969-02-05 | none | no | Whether lost access from a grade separation is a damaging (the reasonable access test) and a jury instruction on circuity. `compensableHarm` does not compute impairment of access, and its own elements were not in issue. |
| 2409045 | City of Austin v. Teague | tex | 1978-07-26 | CN.BillOfRightsAndProperty | yes | tex-1978-austin-v-teague-2409045 |
| 2443825 | Southwestern Bell Telephone Co. v. Public Utility Commission | tex | 1978-07-26 | none | no | A preponderance test for confiscation within record review is void. It is not the jury retrial de novo in `Measure.deNovoReviewOfAgencyDecision`, and choosing that constructor would assume the answer. |
| 2469579 | Felts v. Harris County | tex | 1996-03-07 | CN.BillOfRightsAndProperty | yes | tex-1996-felts-v-harris-county-2469579 (checks only the community damage exclusion, given the record fact) |
