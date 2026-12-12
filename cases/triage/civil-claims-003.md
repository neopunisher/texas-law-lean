# Triage: batch civil-claims-003

Random-sample opinions for the block `TxLaw.Rules.CP.CommonClaims` (all cite
CPRC § 74.351). A duplicate is another CourtListener cluster of a decision
already covered. Not legal advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 1486138 | In re Woman's Hospital of Texas | tex | 2004-03-05 | CP.CommonClaims | no | Separate opinion on the denial of mandamus petitions under former art. 4590i, which the block does not model. The Court applied no rule in the text given. |
| 2833388 | In re Woman's Hospital of Texas (slip copy) | tex | 2004-03-05 | CP.CommonClaims | no | Duplicate of 1486138; not testable for the same reason. |
| 894979 | Lewis v. Funderburk | tex | 2008-04-11 | CP.CommonClaims | yes | tex-2008-lewis-v-funderburk-894979 |
| 2834321 | Lewis v. Funderburk (slip copy) | tex | 2008-04-11 | CP.CommonClaims | no | Duplicate of 894979, formalized there. |
| 895078 | Badiga v. Lopez | tex | 2009-01-09 | CP.CommonClaims | yes | tex-2009-badiga-v-lopez-895078 |
| 2834680 | Badiga v. Lopez (Brister, J., dissenting; slip copy) | tex | 2009-01-09 | CP.CommonClaims | no | Dissent in the decision formalized at 895078. |
| 2834666 | In re Watkins | tex | 2009-01-23 | CP.CommonClaims | no | Mandamus denied whether the document was a deficient report or none. The Court did not classify it, and no block computes mandamus. |
| 2834518 | Hernandez v. Ebrom (Jefferson, C.J., dissenting) | tex | 2009-07-03 | CP.CommonClaims | no | Whether a provider who skips the interlocutory appeal may complain after judgment. The block computes what may be appealed, not waiver. Only the dissent is in the cluster. |
| 895206 | Spectrum Healthcare Resources v. McDaniel | tex | 2010-03-12 | CP.CommonClaims | no | The only issue is whether a docket control order was a written agreement extending the deadline. The block takes the agreed date as a fact (`agreedDeadline`), so either entry would be the answer assumed. |
| 2828995 | Spectrum v. McDaniel (Jefferson, C.J., dissenting; slip copy) | tex | 2010-03-12 | CP.CommonClaims | no | Dissent in the decision at 895206; not testable for the same reason. |
| 2829189 | Garcia v. Gomez (Jefferson, C.J., dissenting) | tex | 2010-08-27 | CP.CommonClaims | no | Whether there was some evidence of fees incurred under § 74.351(b). The block has no some-evidence test (`feeProofSufficient` is the 2019 *Rohrmoos* standard for an award). The dissent gives no filing or report dates. |
| 3008296 | Jelinek v. Casas (slip copy) | tex | 2010-12-03 | CP.CommonClaims | no | Legal sufficiency of causation evidence, and sanctions under former art. 4590i § 13.01(e) (suit filed May 2003). Neither is computed; § 74.351 does not govern. |
| 5281105 | Jelinek v. Casas | tex | 2010-12-03 | CP.CommonClaims | no | Same decision as 3008296; not testable for the same reason. |
| 2287073 | Yamada v. Friend | tex | 2010-12-17 | CP.CommonClaims | no | The holding (one set of facts cannot be split) is built into the block, which has no theory field. That the medical-standard theory was a health care liability claim was unchallenged and not decided, and no patient relationship shows it independently. |
| 2829286 | Turtle Healthcare Group v. Linan | tex | 2011-02-25 | CP.CommonClaims | yes | tex-2011-turtle-healthcare-v-linan-2829286 |
| 2829290 | Samlowski v. Wooten | tex | 2011-02-25 | CP.CommonClaims | yes | tex-2011-samlowski-v-wooten-2829290 |
| 895297 | Stockton v. Offenbach | tex | 2011-02-25 | CP.CommonClaims | yes | tex-2011-stockton-v-offenbach-895297 |
| 2829288 | Samlowski v. Wooten (Wainwright, J., separate opinion) | tex | 2011-02-25 | CP.CommonClaims | no | Separate opinion in the decision formalized at 2829290. |
| 3008284 | Omaha Healthcare Center v. Johnson | tex | 2011-07-01 | CP.CommonClaims | yes | tex-2011-omaha-healthcare-v-johnson-3008284 |
| 4565343 | Abshire v. Christus Health Southeast Texas | tex | 2018-11-16 | CP.CommonClaims | no | Whether Dr. Rushing's causation opinion was conclusory and the standard of care sufficiently stated. The block takes both as facts (`explainsCausation`, `statesStandard`). Reading reports together and who may opine on causation, which it does compute, were not what was disputed. |
