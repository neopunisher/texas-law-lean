# BP America Production Co. v. Marshall

- Court: Supreme Court of Texas
- Docket: 09-0399
- Decided: 1 July 2011
- CourtListener cluster: 2829379
- Blocks: `TxLaw.Rules.CP.AdversePossessionPeriods` (§§ 16.025, 16.026),
  `TxLaw.Rules.CP.CivilLimitations` (§ 16.004(a)(4))

## Facts (from the opinion)

BP's leases from the Marshalls and Vaquillas depended on continuing good-faith
operations, which allegedly ceased in January 1981; BP told the lessors by
letter that they continued. Sanchez-O'Brien began drilling in April 1981, and
it, Fina and then Wagner held the lease, produced, and paid royalties. Vaquillas
sued in 1997 (and later claimed title); the Marshalls intervened in 2001 with a
fraud claim against BP. Vaquillas did not dispute that Wagner paid taxes and
claimed under a duly registered deed. The information BP withheld was on file
at the Railroad Commission no later than October 1982.

## What the court held

The Marshalls' fraud claims are time-barred; Wagner acquired Vaquillas's
leasehold by adverse possession. The court of appeals is reversed.

> "Accordingly, the Marshalls’ fraud claims against BP were time-barred."

> "Vaquillas’s suit was filed in 1997, well over ten years after the good faith operations allegedly ceased in January 1981."

Results checked: the fraud claim out of time; the ten-year statute met and
Wagner's title; both court of appeals results rejected.

## Formalization notes

- Fraud accrual: 31 October 1982, the latest day by which the court says the
  fraud was discoverable. "In 2001" is taken as 1 January 2001.
- Possession: from 13 April 1981 (the date drilling began, which the opinion
  gives) to 1 January 1997, 15 years and 263 days. Tacking (§ 16.023) is not
  modelled; the successive holders' possession is entered as one span.
- `adverse := true` is the court's holding that the royalty payments gave
  notice of ouster. The block does not decide hostility, so the title claim
  tests the periods and the other elements, not the cotenant ouster question
  that was the contested point.
- `chain := .neither`: the court did not reach the three-year statute. The
  five-year elements (taxes, registered deed) were undisputed.
- Not modelled: the discovery rule, fraudulent concealment, cotenancy.
- Not legal advice.

## Analysis

All claims hold. The checker marks them stale because the governing dates (1981,
1982) precede the 1985 codification, § 16.003 was amended in 1997 and 2005, and
§ 16.025 in 2021. The court applied the codified four-, five- and ten-year
statutes; the amendments do not change the periods used here.
