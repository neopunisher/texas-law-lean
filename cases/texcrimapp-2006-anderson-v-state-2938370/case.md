# Anderson v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0028-02, PD-0029-02, PD-0030-02
- Decided: 18 January 2006
- CourtListener cluster: 2938370
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Anderson was charged with two aggravated sexual assaults of children and
indecency with a third. He did not waive a jury, moved for jury-assessed
probation, and pleaded guilty before the jury. There was no plea bargain and no
suggestion that he was not a citizen. The court admonished him on the punishment
ranges but not on sex-offender registration. His own punishment witnesses
testified about registration; he had given a handwritten confession.

## What the court held

A total failure to give the registration admonishment is not substantial
compliance; it is non-constitutional error judged under Tex. R. App. P. 44.2(b)
on the whole record. It was harmless here. Judgments affirmed.

> "Here we are in the pure black area of total failure to admonish on the
> sex-offender registration requirement."

Results checked:

1. The registration admonishment was owed.
2. Its omission is weighed for harm on the whole record.
3. Rejected: treating the omission as substantial compliance, or as error that
   reverses without a harm analysis.

## Formalization notes

- Governing date of the plea: not stated; trial preceded the 2001 opinion of the
  court of appeals and the registration admonishment applied (from 1 September
  1999). 1 June 2000 stands in. Any plea from September 1999 to August 2005
  gives the same result (from 1 September 2005 art. 26.13(h) would make it no
  ground at all).
- `registrable := true`: aggravated sexual assault of a child and indecency
  with a child require Chapter 62 registration.
- `knewAnyway := false`, `didNotKnow := false`: the court found the defense
  witnesses "some, but not conclusive, evidence" that he knew. The block then
  answers `.weighed`, so the outcome (harmless) is **not** tested; only that
  there is neither automatic affirmance nor automatic reversal.
- The opinion says the second and third admonishments were not given because,
  with a jury assessing punishment, there was no plea bargain (citing Richards
  v. State (1978) for the second). The block's `required` demands (a)(2) "not
  binding" and (a)(3) of every felony plea from their dates, with or without a
  bargain or a jury. The court did not rule on this, so no claim is made; it is
  a possible gap for plea-to-jury cases.
