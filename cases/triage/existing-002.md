# Triage: batch existing-002

Twenty Supreme Court of Texas opinions citing Bus. & Com. Code § 17.50. Blocks:
`BC.DtpaDamagesAndNotice` (DTPA), `CP.ExemplaryDamagesCap`,
`BC.DtpaStateEnforcementPenalties`. Three testable, seventeen not.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 2434120 | Sherman Simon Enterprises v. Lorac Service Corp. | tex | 1987-01-21 | DTPA | no | No evidence of any misrepresentation; consumer status. No block computes either; damages never reached. |
| 2434103 | Troutman v. Traeco Building Systems | tex | 1987-02-11 | DTPA | no | Sufficiency of the pleading to support the DTPA theory. |
| 1730755 | Melody Home Mfg. Co. v. Barnes | tex | 1987-11-04 | DTPA | yes | `tex-1987-melody-home-v-barnes-1730755` |
| 1529907 | Tarter v. Metropolitan Savings & Loan | tex | 1988-02-03 | DTPA | no | Collateral estoppel. |
| 2468632 | Alvarado v. Bolton | tex | 1988-04-06 | DTPA | no | Merger doctrine does not bar an express-warranty DTPA claim; remanded without ruling on the trebling or any amount. |
| 1780567 | W.O. Bankston Nissan v. Walters | tex | 1988-05-11 | DTPA | no | Measure of actual damages (out of pocket or benefit of the bargain); the block takes the amount as found. |
| 1780555 | Vail v. Texas Farm Bureau Mutual Ins. Co. | tex | 1988-05-11 | DTPA | no | Trebling came from former Ins. Code art. 21.21 § 16(b)(1) (mandatory, no knowing finding), which no block computes; matching it through § 17.50(b)(1) would be the right figure for the wrong reason. Sufficiency of the notice letter is itself the input the block takes (`statesAmounts`). |
| 2455468 | Donwerth v. Preston II Chrysler-Dodge | tex | 1989-07-05 | DTPA | yes | `tex-1989-donwerth-v-preston-ii-2455468` |
| 1775204 | Splettstosser v. Myer | tex | 1989-12-13 | DTPA | no | Test for groundlessness under § 17.50(c), remanded for the court of appeals to apply; no block computes groundlessness and no fee result was reached. |
| 1674541 | Black v. Dallas County Child Welfare Unit | tex | 1992-09-23 | none | no | Fees under CPRC ch. 105; § 17.50(c) cited by analogy. No block for ch. 105. |
| 1742716 | Abbott Laboratories v. Segura | tex | 1995-10-27 | DTPA | no | Indirect purchasers cannot use the DTPA around the antitrust bar; no block computes standing. |
| 2459736 | Amstadt v. United States Brass Corp. | tex | 1996-05-10 | DTPA | no | "In connection with" liability of upstream suppliers, res judicata, apportioning an indivisible negligence injury on retrial; no percentages or amounts decided. |
| 2427543 | Arthur Andersen & Co. v. Perry Equipment Corp. | tex | 1997-05-16 | DTPA | no | Consumer status, measure of damages in the jury charge, percentage attorney's fees; remanded for new trial. No block computes these. |
| 2393713 | Associated Indemnity Corp. v. CAT Contracting | tex | 1998-05-08 | DTPA | no | Surety's common-law duty, indemnity agreement, no evidence of producing cause under the DTPA. |
| 1619765 | State Farm v. Traver | tex | 1998-12-31 | DTPA | no | Insurer's vicarious liability for defense counsel's malpractice. |
| 2833489 | Murphy v. Russell | tex | 2005-07-01 | DTPA | no | Whether DTPA claims are health care liability claims needing an expert report under former art. 4590i; no block computes that. |
| 2833465 | Progressive County Mutual v. Boyd | tex | 2005-08-26 | DTPA | no | Harmless error: a no-coverage jury finding defeats the extra-contractual claims. |
| 2833630 | Tony Gullo Motors v. Chapa | tex | 2006-12-22 | DTPA; § 41.008; § 17.47 | yes | `tex-2006-tony-gullo-v-chapa-2833630` (the court caps DTPA additional damages at 3x economic; the block gives 2x) |
| 895184 | Metro Allied Insurance Agency v. Lin | tex | 2009-12-11 | DTPA | no | Proof of producing cause for failure to procure insurance. |
| 2831298 | Morton v. Nguyen | tex | 2013-08-23 | DTPA | no | Mutual restitution on cancelling a contract for deed under Prop. Code ch. 5; DTPA restoration cited by analogy. No block for either remedy. |
