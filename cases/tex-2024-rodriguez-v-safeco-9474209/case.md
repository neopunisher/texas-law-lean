# Rodriguez v. Safeco Insurance Co. of Indiana

- Court: Supreme Court of Texas (certified question from the Fifth Circuit)
- Docket: 23-0534
- Decided: 2 February 2024
- CourtListener cluster: 9474209
- Block: `TxLaw.Rules.IN.ResidentialPropertyClaimAttorneyFees`

## Facts (from the opinion)

A tornado struck Rodriguez's home on 25 May 2019. Safeco paid $27,449.88.
Rodriguez's counsel said Safeco owed $29,500 more and threatened to sue;
Rodriguez sued on 18 June 2020. Safeco invoked appraisal. On 5 April 2022 the
panel valued the damage at $36,514.52; on 12 April 2022 Safeco paid $32,447.73
as the full appraisal amount, plus $9,458.40 to cover any possible statutory
interest. The parties agree that chapter 542A governs the fees.

## What the court decided

With the appraisal award and any possible interest paid, nothing remains to be
awarded in a judgment on the policy claim, so the § 542A.007(a)(3) formula
gives no fees and § 542A.007(c) bars them.

> "section 542A.007 of the Insurance Code prohibits an award of attorney’s fees"

Results checked:

1. The § 542A.007(c) bar applies (the (a)(3)(A) ratio is below 0.2).
2. The most the court may award in attorney's fees is $0.

## Formalization notes

- `judgment := 0`: the amount left to be awarded on the policy claim after full
  payment. That the payment discharges the policy claim is the court's contract
  holding (*Ortiz v. State Farm Lloyds*, 2019), which no block computes; the
  test here is only what §§ 542A.007(a)(3) and (c) do with a judgment of zero.
- `demand`: the $29,500 counsel said was owed is used as the amount stated in a
  § 542A.003 notice. The opinion does not describe a formal notice or its date
  (1 January 2020 is a placeholder before suit). If no amount had been stated,
  the block (`feeAward`, `demanded = 0`) would drop (a)(3) and (c) and give a
  positive ceiling; see `no_divisor_readings_differ`.
- Fees found (`feesToPlea`, `otherLaw`) are not in the opinion; $10,000 is a
  placeholder. The result does not depend on any positive figure.
- The interest payment is not recomputed; the parties did not dispute it.
- Governing date: suit filed 18 June 2020.
