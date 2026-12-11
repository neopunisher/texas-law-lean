# White v. State

- Court: Texas Court of Criminal Appeals
- Docket: PD-1596-15
- Decided: 15 February 2017 (509 S.W.3d 307)
- CourtListener cluster: 5447700

## Facts (from the opinion)

White delivered "less than a gram of methamphetamine" to a confidential
informant within 1,000 feet of a youth center. Convicted of delivery in a
drug-free zone, a third degree felony (§§ 481.112(a), (b); 481.134(d)),
enhanced by a prior felony to second degree; 15 years. The CCA held the State
need not prove he knew he was in a drug-free zone, and affirmed.

## What the court said (results checked)

1. "if the amount he delivers is less than one gram, then the defendant is
   guilty of a state jail felony. Tex. Health & Safety Code § 481.112(b)."

Not modelled: § 481.134(d) (state jail to third degree in a drug-free zone),
which this block cites but does not compute, and Penal Code § 12.42(a).

## Formalization notes

- Block: `HS.ControlledSubstanceDelivery`. Methamphetamine is Penalty Group 1.
  Weight not stated beyond "less than a gram"; 500 mg is used.
- Governing date: not stated; the court of appeals decided in 2015, so
  1 January 2014 is used.

## Analysis (stale)

Holds under today's text; stale only because H.B. 6 (2023) amended
§§ 481.112–.114. The opinion's statement of (b) matches today's.

## Dated rules (2026-12-11)

`HS.ControlledSubstanceDelivery` now has dated rules (§ 4 of the block: versions from 1 Sept 1994, 1 Sept 2007 (H.B. 946), 1 Sept 2011 (S.B. 331) and 1 Sept 2023 (H.B. 6)). The claims use `gradeOn` and `subOn` with 1 January 2014, the `v2011` text. (b) named "a state jail felony" in every version, so both claims hold.
