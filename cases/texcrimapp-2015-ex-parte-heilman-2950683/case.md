# Ex parte Heilman

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1591-13
- Decided: 18 March 2015
- CourtListener cluster: 2950683
- Block: `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

On 13 October 2008 Heilman, a police officer, drafted a probable-cause
affidavit that left out an undercover operation and an informant. No charge of
any kind was filed during the grand jury investigation. On 22 December 2010 he
pleaded guilty on an information to Class A misdemeanor tampering with a
governmental record, in return for the State not seeking indictment for the
state jail felony, and signed a written waiver of limitations.

## What the court decided

The information came after the two-year limitation had expired, but a
limitations bar, even a "pure law" one, is a forfeitable right. The court of
appeals' grant of habeas relief was reversed, overruling Phillips v. State.

> "after the relevant two-year statute of limitations had expired"

Results checked:

1. Class A misdemeanor: two years.
2. The period expired in October 2010: in time on 1 October, not on
   31 October.
3. The information of 22 December 2010 was out of time.

## Formalization notes

- Governing date: the offense, 13 October 2008.
- `kind := .other`: tampering with a governmental record (Penal Code § 37.10) is
  not the physical-evidence tampering of § 37.09 that art. 12.01(1)(J) names.
- The presentment day of the information is not stated; the plea day, 22
  December 2010, is used. Any day after 14 October 2010 gives the same result.
- The holding that the bar may be waived or forfeited is in no block. The
  claims test only the limitation the court took as the premise. The block
  says the information was late, not that the plea was void.
