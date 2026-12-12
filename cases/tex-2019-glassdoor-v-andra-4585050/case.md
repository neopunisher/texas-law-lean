# Glassdoor, Inc. v. Andra Group, LP

- Court: Supreme Court of Texas, No. 17-0463
- Decided: 25 January 2019
- CourtListener cluster: 4585050
- Block: `TxLaw.Rules.CP.CivilLimitations` (§§ 16.002(a), 16.003(a))

## Facts (from the opinion)

Ten anonymous negative reviews of Andra Group were posted on Glassdoor between
July 2014 and June 2015. In August 2015 Andra filed a Rule 202 petition to
depose Glassdoor and learn who wrote them, to investigate claims for defamation
or business disparagement. The trial court granted discovery in part; the court
of appeals affirmed, on the view that Andra might develop a business
disparagement claim with a two-year limitations period. No suit had been filed
on the claims when the case was decided.

## What the court held

Libel has a one-year period (§ 16.002(a)) and business disparagement two years
(§ 16.003(a)); the court assumed the disparagement claim applied and that the
discovery rule helped Andra. Even so, both were barred, so the Rule 202
proceeding was moot. The judgments below were vacated and the case dismissed.

> "the statute of limitations barred Andra’s potential claims"

## Results checked

1. A libel suit would have been too late on 25 January 2019.
2. A business disparagement suit would have been too late on 25 January 2019.
3. Each was barred no later than two years after discovery.
4. Rejected: a claim was still open on the day of decision.

## Formalization notes

- Governing date: accrual, taken at its latest, 31 August 2015. The court
  assumed accrual on discovery, which was no later than the Rule 202 filing in
  August 2015; the day of filing is not stated, so the end of the month is used,
  which favours Andra.
- Libel is `Action.libel`. The block has no business disparagement action:
  characterization is an input. It is entered as `trespassInjuryToProperty`, the
  § 16.003(a) item for injury to property, because the court placed the claim
  under § 16.003(a) (assuming without deciding that Andra had one). On that
  claim the test is only the date arithmetic. Entered as an action with no
  express period, it would get the residual four years (§ 16.051) and still be
  open in January 2019.
- Not modelled: the single publication rule, the discovery rule, mootness, the
  Citizens Participation Act.
