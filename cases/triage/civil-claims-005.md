# Triage: civil-claims-005

Block: `TxLaw.Rules.CP.CommonClaims` (§ 5, Fam. Code § 161.001; no record below turns on its other parts). Every row is a parental-termination opinion. Five opinions were sampled twice; the second copy is marked and not formalized again. Courts are given as the opinion shows them, which for the intermediate-court opinions differs from the sample's list.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 5278379 | In the Interest of J.L. | Tex. | 2005-04-08 | CP.CommonClaims | yes | (E) applied to a listed course of conduct. `tex-2005-in-re-j-l-5278379` |
| 894654 | In re J.L. | Tex. | 2005-04-08 | CP.CommonClaims | duplicate | Same opinion as 5278379; see that case |
| 1488951 | In re J.P.B. | Tex. | 2005-12-09 | CP.CommonClaims | no | Holds the evidence of (D) sufficient as to the father; (D) is only the two inputs "surroundings endangered" and "parent knew", which are the findings under review. Mother's points are preservation, counsel and x-rays |
| 2833412 | In the Interest of J.P.B. | Tex. | 2005-12-09 | CP.CommonClaims | no | Same opinion as 1488951 |
| 894798 | In re H.R.M. | Tex. | 2006-12-01 | CP.CommonClaims | yes | (Q), imprisonment for two years from the petition. `tex-2006-in-re-h-r-m-894798` |
| 5279861 | In the Interest of H.R.M. | Tex. | 2006-12-01 | CP.CommonClaims | duplicate | Same opinion as 894798; see that case |
| 5280466 | In the Interest of J.A.J. | Tex. | 2007-11-02 | none | no | Whether reversing termination undoes an unchallenged conservatorship appointment; conservatorship is not computed |
| 894919 | In re J.A.J. | Tex. | 2007-11-02 | none | no | Same opinion as 5280466 |
| 2834583 | In the Interest of J.O.A. | Tex. | 2009-05-01 | CP.CommonClaims | yes | (E), drug use and domestic violence as a course of conduct. `tex-2009-in-re-j-o-a-2834583` |
| 895111 | In re J.O.A. | Tex. | 2009-05-01 | CP.CommonClaims | duplicate | Same opinion as 2834583, with the concurrence; see that case |
| 2831270 | In the Interest of E.C.R. | Tex. | 2013-06-14 | CP.CommonClaims | no | Whether a removal for risk to the child was "for abuse or neglect" under (O). The block takes that as an input (`removedForAbuseOrNeglectUnder262`), so a claim would only restate the holding. Best interest has no formula |
| 2831344 | In the Interest of K.N.D. | Tex. | 2014-01-17 | CP.CommonClaims | no | Same question as E.C.R.; same input |
| 2831377 | In the Interest of S.M.R. | Tex. | 2014-06-06 | CP.CommonClaims | no | (O) not conclusive because compliance with the plan was disputed (an input); the rest is the standard of factual-sufficiency review and Rule 299, which are not computed |
| 4283484 | In the Interest of J.S. | Tex. App.--Tyler | 2015-08-12 | CP.CommonClaims | yes | (E) against both parents. `texapp-2015-in-re-j-s-4283484` |
| 4279173 | In the Interest of A.A.L.A. | Tex. App.--Houston [14th] | 2015-09-15 | CP.CommonClaims | yes | (M) prior termination and (E). `texapp-2015-in-re-a-a-l-a-4279173` |
| 4279908 | In the Interest of D.J.V. | Tex. App.--Houston [14th] | 2015-10-27 | CP.CommonClaims | no | (L) fails for want of a serious injury, which the block folds into the input `childHarmOffense`; (O) turns on removal for abuse or neglect, also an input |
| 4280179 | In the Interest of X.F.H. | Tex. App.--Houston [14th] | 2015-11-10 | CP.CommonClaims | yes | (E), drug use and crimes. `texapp-2015-in-re-x-f-h-4280179` |
| 4286709 | In the Interest of V.L.R. | Tex. App.--El Paso | 2015-11-18 | none | no | Reversed under the federal Indian Child Welfare Act, 25 U.S.C. § 1912(f) (proof beyond a reasonable doubt with a qualified expert), which no block models. The state grounds found, (N) and (O), were not reviewed. Note: `mayTerminate` knows nothing of the Act |
| 4301935 | In the Interest of A.S. | Tex. App.--Tyler | 2016-09-30 | CP.CommonClaims | yes | (E), drug use, driving under the influence with the child, neglect. `texapp-2016-in-re-a-s-4301935` |
| 4525129 | In the Interest of N.C.H.-M. | Tex. App.--San Antonio | 2018-08-08 | none | no | Written versus oral judgment, hearsay and judicial notice; no ground is reviewed |

## Notes

- No claim failed and no block error was found. All seven formalized cases are findings of a ground, mostly (E), so they test little beyond the block's rule that endangering conduct needs more than one act. J.S. and X.F.H. state that rule in terms; the block records it as an assumed reading (`CaseLaw.singleActEndangers`).
- Ground (D) cannot be tested as the block stands: both of its inputs are the court's conclusions.
- Removal "for the abuse or neglect of the child" (four opinions here discuss (O)) is an input, so the *E.C.R.* rule on risk and siblings is not computed.
