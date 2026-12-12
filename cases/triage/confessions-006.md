# Triage: batch confessions-006

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 2274287 | Buchanan v. State | texcrimapp | 2006-10-18 | - | no | preservation of error: whether a motion to suppress raised chapter 14 as well as the constitutions |
| 1590521 | Bartlett v. State | texcrimapp | 2008-11-26 | CR.JuryChargeAndPunishment | yes | instruction singling out a breath-test refusal is a forbidden comment (thin: the block's flag is close to the rule); texcrimapp-2008-bartlett-v-state-1590521 |
| 1496491 | Vennus v. State | texcrimapp | 2009-04-22 | - | no | invited error: the defendant kept the State from proving reasonable suspicion, so may not complain; not computed |
| 2943783 | Wilson v. State | texcrimapp | 2010-03-03 | - | no | the sample holds only Meyers' dissent; the dispute is whether a fabricated fingerprint report broke Penal Code § 37.09, which no block computes (entering it as `brokeStatute` would assume the answer) |
| 2943389 | Wilson v. State (rehearing) | texcrimapp | 2010-06-09 | - | no | only preservation and which penal section was before the court |
| 2945283 | State v. Robinson | texcrimapp | 2011-03-16 | - | no | burden of producing evidence of a statutory violation in a suppression hearing; no block allocates burdens |
| 2947091 | Black v. State | texcrimapp | 2012-02-15 | CR.StatementsAndSuppression | yes | warrant issued by a justice for an offense in her view (art. 45.103) upheld; block requires a sworn affidavit, claims fail; texcrimapp-2012-black-v-state-2947091 |
| 2946094 | Robinson v. State | texcrimapp | 2012-09-19 | - | no | no art. 38.23 instruction because the witnesses disputed only the legal effect of undisputed facts; the block takes the two factual versions and the contest as given and cannot tell law from fact |
| 2945763 | Miller v. State | texcrimapp | 2012-11-21 | CR.StatementsAndSuppression | yes | officers who stayed after consent was revoked had no right to be there; texcrimapp-2012-miller-v-state-2945763 |
| 2948317 | State v. Betts | texcrimapp | 2013-04-17 | CR.StatementsAndSuppression | yes | plain view from the street did not justify entering the yard; block says it did, claim fails; texcrimapp-2013-state-v-betts-2948317 |
| 2948201 | Gelinas v. State | texcrimapp | 2013-05-15 | CR.StatementsAndSuppression | yes | a seen equipment violation makes the stop legal, the reverse of the instruction given (thin test); texcrimapp-2013-gelinas-v-state-2948201 |
| 2947300 | Wehrenberg v. State | texcrimapp | 2013-12-11 | CR.StatementsAndSuppression | yes | independent source doctrine applies under art. 38.23; texcrimapp-2013-wehrenberg-v-state-2947300 |
| 4268479 | Perrin v. State | texcrimapp | 2015-04-13 | - | no | the sample text is only the appellant's brief in the court of appeals; no court held anything in it |
| 2950344 | State v. Jackson | texcrimapp | 2015-07-01 | CR.StatementsAndSuppression | yes | verified speeding attenuated the taint of a warrantless GPS search; texcrimapp-2015-state-v-jackson-2950344 |
| 3194100 | State v. Huse | texcrimapp | 2016-04-13 | - | no | whether a grand jury subpoena for medical records broke HIPAA or state law, and standing under Hardy; no block computes the subpoena's lawfulness |
| 3214107 | State v. One (1) 2004 Lincoln Navigator | tex | 2016-06-10 | - | no | the exclusionary rule does not apply in chapter 59 civil forfeiture; `excludedOn` has no kind-of-proceeding input, so it cannot give that answer |
| 4856401 | Wheeler v. State | texcrimapp | 2021-02-10 | CR.StatementsAndSuppression | yes | no good faith on an affidavit the officer knew was unsworn; texcrimapp-2021-wheeler-v-state-4856401 |
| 4887713 | Williams v. State | texcrimapp | 2021-05-26 | - | no | the sample holds only Yeary's dissent, on preservation of a lesser-included-offense request |
| 6458082 | Chambers v. State | texcrimapp | 2022-04-06 | CR.StatementsAndSuppression | yes | disputed rear license plate required an art. 38.23 instruction; texcrimapp-2022-chambers-v-state-6458082 |
| 10978151 | McDonald v. State | texcrimapp | 2026-09-17 | - | no | preservation, harm from a court-appointed expert, and no Fifth Amendment violation because the State never offered the statements; no block has "not offered" |

## Note on a block citation (not a test result)

The docstring of `violation` in `TxLaw.Rules.CR.StatementsAndSuppression` cites
*McDonald v. State* (2026) for "*Miranda* failures alone are not 'illegally
obtained' for art. 38.23". In cluster 10978151 that sentence is in Parker, J.'s
concurrence (joined by Yeary, J.), which relies on *Contreras v. State*, 312
S.W.3d 566, 582; the opinion of the Court does not decide an art. 38.23 point.
