# Levinson Alcoser Associates, L.P. v. El Pistolón II, Ltd.

- Court: Supreme Court of Texas
- Docket: 21-0797
- Decided: 16 June 2023
- CourtListener cluster: 9407415
- Block: `TxLaw.Rules.CP.CivilLimitations` (Civ. Prac. & Rem. Code §§ 16.003(a), 16.004, 16.051)

## Facts (from the opinion)

El Pistolón sued its architects for breach of contract and negligence in June
2010. The suits were eventually to be dismissed for a defective certificate of
merit. After the Supreme Court's 2017 remand, and before the trial court
dismissed the first suit without prejudice in May 2018, El Pistolón filed a new
suit with the same claims and a new certificate. Levinson contended the claims
accrued at the latest in June 2010. The court of appeals held limitations was
equitably tolled while the first suit was on appeal.

## What the court held

No equitable tolling; the court of appeals is reversed and the trial court's
take-nothing summary judgment on limitations reinstated.

> "We hold there was no tolling during the
> appeal of the earlier-filed suit."

Results checked: the negligence claim (two years, § 16.003(a)) and the contract
claim (four years, §§ 16.004, 16.051) were both out of time when refiled.

## Formalization notes

- Accrual: "June 2010" at the latest; 30 June 2010 is used.
- Refiling: the opinion calls it the "2018 petition"; 1 January 2018 is used,
  the earliest day of that year. Any later day gives the same result.
- Negligent design of a commercial property is `trespassInjuryToProperty`
  (Levinson's § 16.003(a) "negligent injury to property"). The contract claim is
  `otherWithoutExpressPeriod` (§ 16.051); `debt` would also give four years.
- The `#rejected` claims agree with the court only because the block has no
  equitable tolling at all. They do not test the court's reason for refusing it.
- Not legal advice.
