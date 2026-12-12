# Triage: batch existing-040

All twenty cite Penal Code § 31.03 and were decided from 1978 to 1980, under the
1973 Penal Code as amended. `TxLaw.Rules.Theft` has no text before
1 September 2011 and does not model § 31.03(a)–(d), so consent, appropriation,
intent and the old value bands are not computed by it.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 2432843 | McNew v. State | texcrimapp | 1978-02-15 | Theft | yes | texcrimapp-1978-mcnew-v-state-2432843 (theft of one head of cattle is third degree; ten years in range. Read on today's text, so stale) |
| 2392329 | Ex Parte Mangrum | texcrimapp | 1978-04-12 | none | no | Whether the 1977 repeal of the welfare fraud offense abated a pending prosecution (Code Construction Act savings clause), on pretrial habeas in a misdemeanor. No block computes abatement or art. 11.09. |
| 2420067 | Rider v. State | texcrimapp | 1978-06-07 | CR.JuryChargeAndPunishment | yes | texcrimapp-1978-rider-v-state-2420067 (written objection preserved; omitted element was error; unobjected former wording presents nothing) |
| 2443829 | Ex Parte Dantzler | texcrimapp | 1978-06-07 | CR.HabeasCorpus | no | The point decided is whether the welfare-fraud complaint is a no-evidence claim or a sufficiency attack when there is no reporter's record. The block takes that classification as `Claim.ground`, so a claim would only restate the holding. |
| 1797198 | Peoples v. State | texcrimapp | 1978-06-07 | none | no | A theft indictment alleging no value is fundamentally defective; a motion to revoke need not meet indictment standards. Sufficiency of pleadings is not modelled. |
| 5225584 | Levi v. State | texcrimapp | 1978-06-21 | CR.JuryChargeAndPunishment | no | Refusal of a charge on circumstantial evidence. The block has no rule for when that charge was owed, and no harm analysis was made. |
| 2443866 | Empy v. State | texcrimapp | 1978-09-20 | CR.PleasAndWaivers | yes | texcrimapp-1978-empy-v-state-2443866 (art. 26.13 does not govern a misdemeanor plea; the right-to-counsel holding is not computed) |
| 2443918 | Morgan v. State | texcrimapp | 1978-10-04 | CR.PleasAndWaivers | no | Whether a theft indictment omits an element (the dissent calls it a matter of notice). The block takes the kind of defect as an input, so forfeiture follows only from the holding. |
| 2443766 | Smith v. State | texcrimapp | 1978-10-18 | none | no | Indictment omitting intent to deprive is fundamentally defective. Sufficiency of an indictment is not modelled. |
| 2443849 | Neely v. State | texcrimapp | 1978-10-18 | CR.JuryChargeAndPunishment | yes | texcrimapp-1978-neely-v-state-2443849 (unauthorized use of a vehicle is a lesser included offense of theft) |
| 1773842 | Wages v. State | texcrimapp | 1978-11-15 | PE.RepeatFelonyOffenders | yes | texcrimapp-1978-wages-v-state-1773842 (aggregated third degree theft raised to second degree by one prior; stale) |
| 1569139 | Stone v. State | texcrimapp | 1978-11-22 | CR.StatementsAndSuppression | no | Art. 38.23 did not apply because the sitter's taking of the photographs was not theft (no intent to deprive). The block takes `brokeStatute` as an input. Former § 21.10 (no prior-conduct defense under 14) is not modelled. |
| 1773679 | Smith v. State | texcrimapp | 1978-11-22 | none | no | An indictment alleging value over $200 without the upper limit is not fundamentally defective. A pleading question on 1974 value bands; the enhancement challenge is to the record of a prior. |
| 1569421 | Mulchahey v. State | texcrimapp | 1978-12-13 | none | no | Indictment sufficiency, circumstantial proof of theft, and the insanity charge. § 12.42(d) life is recited and not contested; the priors are not described. |
| 1567574 | Minix v. State | texcrimapp | 1979-01-24 | none | no | Forgery indictment omitting lack of authority is fundamentally defective. No block computes indictment sufficiency. |
| 5228724 | Ashby v. State | texcrimapp | 1979-05-16 | none | no | Whether a shopper had effective consent to take goods from the shelf. § 31.01 consent and appropriation are not modelled. |
| 2391000 | Spain v. State | texcrimapp | 1979-06-06 | none | no | Confrontation: cross-examination of a witness about his probation. No block computes it. |
| 1510487 | Gillett v. State | texcrimapp | 1979-10-17 | CR.StatementsAndSuppression | no | No right of privacy violated by watching a fitting room with a posted sign, and sufficiency of lack of consent. The block takes the violation as an input; art. 38.23 itself was not decided. |
| 1792830 | Walker v. State | texcrimapp | 1979-11-14 | none | no | Consent of the owner's employee authorized to sell the scrap. Effective consent is not modelled. |
| 1632781 | Shaddox v. State | texcrimapp | 1980-01-09 | none | no | Theft indictment omitting "stolen property" and "by another" is fundamentally defective. Sufficiency of an indictment is not modelled. |
