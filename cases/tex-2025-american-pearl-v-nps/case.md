# American Pearl Group, L.L.C. v. National Payment Systems, L.L.C.

- Court: Supreme Court of Texas (certified question from the Fifth Circuit)
- Docket: 24-0759
- Date: 23 May 2025
- CourtListener cluster: 10603716

## Facts (from the opinion)

Pearl sells payment-processing services. In May 2019 NPS lent Pearl
$375,100.85, to be repaid over 42 months; the Loan Agreement required
$684,966.76 in repayments on a schedule with constant principal and rising
interest, alongside an Option Agreement over part of Pearl's residuals
portfolio. Pearl sued in March 2022 claiming usury. The district court used
the "equal parts" method: $375,100.85 × 28% × 3.5 years = $367,598.83 maximum
interest, more than the $309,865.91 scheduled, so no usury. The Fifth Circuit
certified whether § 306.004(a)'s "actuarial method" requires the
declining-balance computation.

## Holding

The answer is yes: the actuarial method spreads interest over the declining
principal balance. Along the way: "For purposes of this dispute, the maximum
lawful interest rate is 28% per year. TEX. FIN. CODE § 303.009(c)."

The holding (§ 306.004, spreading) is not modelled by the block. The 28%
ceiling is, through § 303.009.

## Formalization notes

- Block: `FI.UsuryCeilings` (weekly ceiling, § 303.003 then § 303.009).
- Governing date: the loan was made in May 2019 (the ceiling in force when
  the contract was made).
- `business := true`: a commercial loan between two businesses, as § 306.004
  ("commercial loan") and the court's citation of § 303.009(c) assume.
- `auction`: the 26-week Treasury bill rate is not in the opinion. In May 2019
  it was about 2.35%, so the computed weekly rate (§ 303.003(a), twice the
  auction rate, rounded) is about 4.75%. Any auction rate below 9% gives the
  same result.
- The Option Agreement and the spreading computation are not modelled.

## Analysis

The claim **fails**: the block gives 18% and the court says 28%. The
formalization is not the cause. Any realistic 2019 auction rate puts the
computed rate below 18%. The difference is the block's reading of § 303.009(c),
recorded as a choice in `s303_009c`: "(c) is read as replacing (b)'s
24-percent maximum with 28 percent; (a)'s 18-percent minimum still applies to
business credit." Under that reading, 28% is reached only when the computed
rate exceeds 28%. The court treats § 303.009(c) as making 28% the ceiling for business credit
outright. The court did not analyse the point ("for purposes of this
dispute"), but its statement is a real disagreement with the block's reading
of (c), and the block's open questions do not cover it. (Not checked here: the
Consumer Credit Commissioner's published weekly ceilings, which are believed to
list 28% for some commercial credit and would bear on which reading is right.)
