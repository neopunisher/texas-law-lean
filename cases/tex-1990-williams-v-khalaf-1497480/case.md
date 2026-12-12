# Williams v. Khalaf

- Court: Supreme Court of Texas
- Decided: 28 November 1990 (802 S.W.2d 651; opinion on rehearing)
- CourtListener cluster: 1497480
- Block: `TxLaw.Rules.CP.CivilLimitations` (Civ. Prac. & Rem. Code §§ 16.003, 16.004)

## Facts (from the opinion)

Khalaf and Williams agreed in July 1980 to build and run a club as partners.
In the latter part of September 1980 Williams found that Khalaf had
incorporated the business on 17 September 1980 without him, and left the job.
Khalaf sued in October 1980. Williams counterclaimed for breach of contract in
October 1983 and in September 1986 amended to add fraud on the same facts.

## What the court decided

The court of appeals held the fraud counterclaim barred by a two-year statute.
The Supreme Court reversed: after the 1979 amendments the limitation period for
fraud is four years.

> "We adhere to our classification of fraud as a “debt” for limitations purposes."

Results checked:

1. The period for fraud is four years, not two.
2. The October 1983 counterclaim (to which the 1986 fraud pleading relates
   back) was within that period.

## Governing date

The day the claim accrued, taken as 17 September 1980.

## Formalization notes

- Action: `fraud`. In 1980 § 16.004 (then art. 5527) did not name fraud; the
  court reached four years by classing fraud as "debt". Today's § 16.004(a)(4)
  names fraud, so the block reaches the same number by a different road.
- Accrual 17 September 1980 (the incorporation; the earliest day, least
  favourable to timeliness).
- The counterclaim day in October 1983 is not stated; the 31st is used (the
  latest).
- Not modelled: relation back of the 1986 amendment (§ 16.068) and the
  counterclaim statute (§ 16.069). Without relation back, September 1986 is
  outside four years; the case checks only the period and the 1983 filing.

## Analysis

All claims hold under today's text and are marked stale. § 16.004(a)(4) now
names fraud (added by Acts 1999, 76th Leg., ch. 950). The report's amendment
list omits that act: `tools/case.py` reads "eff. ... Amended by Acts 1999 ..."
as part of the 1985 act.
