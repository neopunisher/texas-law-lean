# Triage: batch existing-042

Random-sample opinions citing a section an existing block models: all twenty cite
Penal Code § 31.03 (one also § 32.31), all from the Court of Criminal Appeals,
1982-1984. The dated theft rules of `TxLaw.Rules.Theft` start on 1 September
2011, and almost every opinion here turns on the elements of theft, the
sufficiency of the evidence or the pleading, which that block does not model
(§ 31.03(a)-(d)). The three that are testable turn mainly on the jury charge
(Code of Criminal Procedure arts. 36.19 and 37.09). Not legal advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 1622281 | Gorman v. State | texcrimapp | 1982-06-23 | none | no | Notice: on a motion to quash the State had to allege which manner of "appropriation" it relied on. No block computes what an indictment must allege. |
| 1521557 | Turner v. State | texcrimapp | 1982-07-21 | Theft | no | The charge had to submit § 31.09 before amounts could be added up. The block's `aggregate` only adds; it says nothing about pleading or charging aggregation, and the individual amounts are not used. |
| 2440393 | Williams v. State | texcrimapp | 1982-09-15 | none | no | In pari materia: the special statute (§ 32.33, hindering secured creditors) controls over theft. No block computes which of two statutes prevails. |
| 2418946 | Hill v. State | texcrimapp | 1982-09-22 | CR.JuryChargeAndPunishment | yes | `texcrimapp-1982-hill-v-state-2418946` (charge omitting an element was fundamental error; claim fails, the block has no omitted-element rule, same gap as Young). |
| 2418991 | Phillips v. State | texcrimapp | 1982-10-20 | none | no | Failure to perform a contract alone does not prove deception (§ 31.01). No block computes theft by deception. |
| 1637790 | Tawfik v. State | texcrimapp | 1982-11-03 | none | no | In pari materia: criminal simulation (§ 32.22) controls over theft. Not computed. |
| 2444977 | Ex Parte Smith | texcrimapp | 1983-02-09 | PE.CulpabilityAndParties | no | No mental state beyond intent to deprive need be alleged. The block works per definition, not per conduct element, so a claim would only read back the `prescribes` field. |
| 2445047 | Peterson v. State | texcrimapp | 1983-02-16 | none | no | Money paid under a construction contract: insufficient proof of deception. Not computed. |
| 2444964 | Watts v. State | texcrimapp | 1983-02-16 | PE.IdentityAndCardFraud | no | Wording of a card-abuse indictment, a cumulation order, and revocation for unpaid fees. None is computed. |
| 1513844 | Freeman v. State | texcrimapp | 1983-03-09 | PE.CulpabilityAndParties | no | Circumstantial evidence did not show he was a party (§ 7.02(a)(2)). Intent and acts of aid, the block's inputs, are exactly what was in dispute. |
| 1782758 | Dennis v. State | texcrimapp | 1983-03-16 | none | no | An indictment alleging "knowing said property to be stolen" sufficiently alleges that it was stolen. Pleading; not computed. |
| 1513880 | Denby v. State | texcrimapp | 1983-03-16 | none | no | Sufficiency of circumstantial evidence in an alleged check-kiting theft. Not computed. |
| 1502796 | Hite v. State | texcrimapp | 1983-03-16 | PE.CulpabilityAndParties | no | Acquittal of burglary was not inconsistent with conviction of theft. No block computes consistency of verdicts. |
| 1502582 | Inman v. State | texcrimapp | 1983-05-18 | PE.CulpabilityAndParties | no | Attempted theft of a car: sufficiency and the ownership allegation. Whether the acts went beyond preparation is a field of the block (`Step.other`) and is the holding itself. |
| 5235014 | Bibbs v. State | texcrimapp | 1983-10-19 | none | no | Evidence did not link the copper sold to the copper taken. Not computed. |
| 1658725 | Franklin v. State | texcrimapp | 1983-10-26 | none | no | Variance: the State had to prove the needless allegation that he knew who owned the stolen property. Not computed. |
| 2446663 | Sanders v. State | texcrimapp | 1984-01-04 | CR.JuryChargeAndPunishment; Theft | yes | `texcrimapp-1984-sanders-v-state-2446663` (misdemeanor theft by value is not a lesser included offense of theft from the person; art. 37.09 claims hold, the 1979 grade is stale). |
| 5235822 | Gooch v. State | texcrimapp | 1984-01-04 | CR.StatementsAndSuppression | no | Buyers of the stolen goods were not accomplice witnesses because they could not be prosecuted for the same offense. The block takes that (`chargedSameOrLesser`, `affirmativeAct`) as input, so the answer would turn on how it is filled. |
| 2397628 | Wilson v. State | texcrimapp | 1984-02-01 | none | no | Grain bought and not paid for: insufficient proof of deception. Not computed. |
| 1487249 | Williams v. State | texcrimapp | 1984-07-11 | CR.JuryChargeAndPunishment | yes | `texcrimapp-1984-williams-v-state-1487249` (the same omission as Hill held no fundamental error after *Evans* was overruled; rejected claim holds). |
