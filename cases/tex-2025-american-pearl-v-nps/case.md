# American Pearl Group, L.L.C. v. National Payment Systems, L.L.C.

- Court: Supreme Court of Texas (certified question from the Fifth Circuit)
- Docket: 24-0759
- Date: 23 May 2025
- CourtListener cluster: 10603716

## Facts

Pearl sells NPS's payment-processing services. On 8 May 2019 (the date is from
the Fifth Circuit's 2025 opinion) NPS lent Pearl $375,100.85, to be repaid over 42 months; the Loan Agreement required
$684,966.76 in repayments on a schedule with constant principal and rising
interest, alongside an Option Agreement over part of Pearl's residuals
portfolio. Pearl sued in March 2022 claiming usury. The district court used
the "equal parts" method: $375,100.85 × 28% × 3.5 years = $367,598.83 maximum
interest, more than the $309,865.91 scheduled, so no usury. The Fifth Circuit
certified whether § 306.004(a)'s "actuarial method" requires the
declining-balance computation.

## What the court held (results checked)

The certified question was answered yes: under § 306.004(a) the actuarial
method spreads interest over the declining principal balance. Along the way:
"For purposes of this dispute, the maximum lawful interest rate is 28% per
year. TEX. FIN. CODE § 303.009(c)."

- The spreading holding (§ 306.004), which was the question certified, is not
  modelled and not checked.
- The 28% sentence is checked against § 303.009 and recorded as **disputed**.
- The text's weekly ceiling for this loan, 18%, is claimed and holds.

## Formalization notes

- Block: `FI.UsuryCeilings` (weekly ceiling, § 303.003 then § 303.009).
- Governing date: the loan was made on 8 May 2019 (the ceiling in force when
  the contract was made).
- `business := true`: a commercial loan between two businesses, as § 306.004
  ("commercial loan") and the court's citation of § 303.009(c) assume.
- `auction`: the 26-week Treasury bill rate is not in the opinion. In May 2019
  it was about 2.35%, so the computed weekly rate (§ 303.003(a), twice the
  auction rate, rounded) is about 4.75%. Any auction rate below 9% gives the
  same result. The 2.35% figure is from general knowledge of the market, not
  from a fetched source. The 18% does not rest on it: see the last paragraph on
  the published ceilings below.
- The Option Agreement and the spreading computation are not modelled.

## Analysis

The block gives 18% and the court's sentence says 28%. The block was re-read
against §§ 303.002–303.009 and was not changed:

- § 303.002 lets the parties agree to a rate that does not exceed "the
  applicable weekly ceiling".
- § 303.003(a) computes that ceiling from the Treasury bill rate.
- § 303.009(a): if the computed rate is under 18%, "the ceiling is 18 percent a
  year".
- § 303.009(c): for business credit, "the limitation on the ceilings determined
  by those computations is 28 percent a year". It limits the computed ceilings.
  It does not say the ceiling is 28%, as (d) says "the ceiling is 21 percent".
  Reading it to fix 28% would leave the computation with no work to do for
  business credit.
- § 303.009(f): "weekly ceiling" means the figure after the section is applied.

Outside evidence agrees. The Office of Consumer Credit Commissioner's published
quarterly and annualized (§ 303.008) and monthly (§ 303.005) standard rate
ceilings show 18.00% for all of 2019, for "Commercial thru $250,000" and for
"Commercial over $250,000" (tables fetched from occc.texas.gov). The weekly
table could not be fetched. The monthly ceiling for June 2019 is the average of
the weekly ceilings computed from May auctions (§ 303.005(b)); no weekly
ceiling is below 18% (§ 303.009(a)), so an average of 18.00% means each of
those weeks was 18%.

The rate was not in dispute in the litigation. The Fifth Circuit's certifying
opinion (No. 23-10804, 10 September 2024) says the parties disagree about the
formula by which the maximum amount, "calculated at the 28 percent annual
rate", is to be determined. The Supreme Court's words "for purposes of this
dispute" fit that: the figure was taken as common ground and not analysed.

The point was raised afterwards. The Fifth Circuit's opinion on return
(No. 23-10804, 15 July 2025, unpublished, note 1) says that two members of the
Texas bar sent the Supreme Court letters reporting that the maximum for
commercial loans is less than 28%, that Pearl moved for rehearing citing them,
and that the Supreme Court denied an extension of time and dismissed the motion.
That was not a ruling on the rate. The Fifth Circuit then reversed the dismissal
of the claim about the scheduled interest and remanded.

The figure would have decided the case under the "equal parts" method the court
rejected: at 28% that method gives $367,598.83, above the $309,865.91 of
scheduled interest, and at 18% it gives $236,313.54, below it. Under the
declining-balance method the court adopted, Pearl's own figure even at 28% is
$207,277.80, already below the scheduled interest. None of this is a finding
that the loan was usurious: the courts have not so held, and the option
agreement and the spreading calculation are not modelled here.
