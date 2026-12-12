# In the Interest of A.V. and J.V.

- Court: Supreme Court of Texas
- Docket: 01-0706
- Decided: 3 July 2003 (113 S.W.3d 355)
- CourtListener cluster: 1868703
- Also in the sample as cluster 5276422 (the same decision)
- Block: `TxLaw.Rules.CP.CommonClaims` (FA § 161.001)

## Facts (from the opinion)

Puig, the alleged father of A.V. (born 1986) and J.V. (born 1988), was
convicted of a federal drug offense in 1993 and sentenced to 100 months. An
attempted escape in 1994 added forty months; his projected release was June
2003. The Department sued in July 1997 and in April 1998 amended to seek
termination on former (Q) (imprisonment) and (N) (constructive abandonment). A
jury found for termination on both and in the children's best interest; the
order was signed on 26 January 2000. The court of appeals held (Q)
unconstitutionally retroactive, reading its two years as the two years before
the petition, and (N) unsupported.

## What the court decided

(Q)'s two years run forward from the filing of the petition, and applying it is
not unconstitutionally retroactive. (Q) is a valid ground; with the unchallenged
best-interest finding it supports termination. Reversed and rendered
terminating Puig's rights.

> "We hold that subsection Q's time period is prospective and that the subsection is
> constitutional even though applied to a parent incarcerated before the subsection's effective *357 date."

Results checked:

1. Ground (Q), imprisonment, is established counting forward from the petition.
2. The ground bore the letter Q.
3. Termination may be ordered on that one ground with best interest.
4. Rejected: the court of appeals' result, that the judgment could not stand.

## Formalization notes

- Governing date: the petition seeking termination, April 1998 (the suit was
  first filed in July 1997). Order rendered 26 January 2000.
- `monthsConfinedFromPetition := 62`: April 1998 to June 2003. Counting from
  July 1997 gives 71; both exceed 24.
- `convictedForKnowingCrime`: a federal drug conviction, taken as knowing.
- Constitutionality (retroactivity) is not modelled; claim 4 holds only because
  the block never strikes down a ground.
- **Block observation:** `inForce` returns `true` for `.imprisonment` for every
  filing date, although the opinion says (Q) "went into effect on September 1,
  1997" (the suit here was first filed in July 1997). The court applied it to
  this suit, so the claims are not affected, but a suit and order wholly before
  that date would be told the ground existed.
- Not modelled: broad-form charge error; (N), which the court did not reach.

## Update (2026-12-11)

`inForce` now returns `false` for `.imprisonment` in an order rendered before
September 1, 1997. The claims are unaffected.
