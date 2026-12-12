# Triage: batch existing-031

Random-sample opinions, all from 1983 to 1985, citing Penal Code § 12.42. Most
recite the section only as the source of the sentence. The dated rules of
`PE.RepeatFelonyOffenders` start on 1 September 1994, so § 12.42 claims in this
batch are read against today's text and are reported as stale. Not legal advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 1772625 | Gordon v. State | texcrimapp | 1983-06-08 | none | no | Admitting guilt at punishment waived the complaint about impeachment with a remote prior. No block computes that waiver; § 12.42(b) is recited. |
| 1783343 | Swoape v. State | texcrimapp | 1983-10-26 | PE.RepeatFelonyOffenders; CR.JuryChargeAndPunishment | yes | texcrimapp-1983-swoape-v-state-1783343 (§ 12.42(c) range with one prior; unobjected charge error) |
| 1787505 | Bogany v. State | texcrimapp | 1983-11-23 | PE.RepeatFelonyOffenders | no | A fine not authorized by § 12.42(c) voids the verdict, and the appellate court may not reform it. The block does not model fines, and no block computes reformation; the range of (c) is recited. |
| 1686629 | Spencer v. State | texcrimapp | 1984-05-16 | none | no | Probable cause for a search warrant. The life sentence under § 12.42(d) is recited. |
| 1755464 | Releford v. State | texcrimapp | 1984-09-19 | CR.JuryChargeAndPunishment; PE.RepeatFelonyOffenders | no | The charge was not defective for omitting lack of consent (Woods), and a fine under § 12.42(c) voided the verdict. Fines are not modelled; `fundamental` has no test for an omitted element, so a claim would only restate which of its flags the court's holding leaves false. |
| 1484075 | Williams v. State | texcrimapp | 1984-09-19 | CR.JuryChargeAndPunishment | no | A disjunctive parties paragraph against a conjunctive indictment; any error was harmless. `reversal` gives no answer without the court's own harm finding, or a choice on whether the theory was unalleged, which is the point in dispute. |
| 1483947 | Thiel v. State | texcrimapp | 1984-09-26 | CR.JuryChargeAndPunishment | yes | texcrimapp-1984-thiel-v-state-1483947 (unobjected charge complaint preserved nothing) |
| 5237484 | Ex parte Owens | texcrimapp | 1984-11-14 | PE.RepeatFelonyOffenders | no | Ineffective assistance rejected; one prior already held void, so punishment is redone on the other. The voidness is an input and no block computes the rest. |
| 1719303 | Williams v. State | texcrimapp | 1985-02-06 | none | no | Sufficiency of evidence of forgery and a jury argument. No block computes either; § 12.42(d) is recited. |
| 1718992 | Bradley v. State | texcrimapp | 1985-02-27 | CR.JuryChargeAndPunishment | yes | texcrimapp-1985-bradley-v-state-1718992 (art. 37.09: voluntary manslaughter not a lesser included offense without sudden passion) |
| 2373742 | Kucha v. State | texcrimapp | 1985-03-06 | CR.JuryChargeAndPunishment; PE.RepeatFelonyOffenders | yes | texcrimapp-1985-kucha-v-state-2373742 (§ 12.42(b) range; unobjected omission not fundamental) |
| 1525321 | Ex parte Spaulding | texcrimapp | 1985-03-13 | PE.RepeatFelonyOffenders | no | A fine added to enhanced punishment voids the judgment, and the Governor cannot remit it. Neither fines nor commutation of a void sentence is computed. |
| 1525545 | Disheroon v. State | texcrimapp | 1985-03-27 | none | no | Proof that a prior conviction was uncounseled, and an unpreserved collateral estoppel objection to evidence. No block computes either. |
| 1719206 | Ex parte Hopson | texcrimapp | 1985-04-17 | PE.RepeatFelonyOffenders | yes | texcrimapp-1985-ex-parte-hopson-1719206 (§ 12.42(a)-(b) on third and second degree escape) |
| 1781843 | Warren v. State | texcrimapp | 1985-06-19 | none | no | Preservation of the failure to read enhancement paragraphs and take a plea (art. 36.01). Not modelled. |
| 1781982 | Currie v. State | texcrimapp | 1985-06-19 | none | no | Preservation of excluded evidence of the deceased's violent character. No block computes it; the life sentence under § 12.42(d) is recited. |
| 1781699 | Burks v. State | texcrimapp | 1985-07-24 | none | no | Sufficiency of evidence of forgery by possession. No block grades or defines forgery; § 12.42(d) is recited. |
| 1781561 | Ex parte Youngblood | texcrimapp | 1985-10-16 | PE.RepeatFelonyOffenders | no | Art. 37.10(b) (1985) lets the court delete an unauthorized fine, on habeas too. Neither art. 37.10 nor fines are modelled. |
| 1781678 | White v. State | texcrimapp | 1985-10-16 | none | no | Effect of withdrawing a premature notice of appeal (former art. 44.08). Not modelled; § 12.42 only names the sentences. |
| 2436919 | Ex parte Adams | texcrimapp | 1985-12-18 | CR.HabeasCorpus; PE.RepeatFelonyOffenders | no | A void prior could be attacked on habeas without a trial objection, with a new punishment hearing as the remedy. `screen1107` follows current case law on forfeiture (compare Ex parte Patterson, 1998) and its answer turns on how the ground is classified, which is the court's conclusion. |
