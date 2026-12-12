# Petty v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 27 October 1909 (rehearing denied 15 June 1910)
- CourtListener cluster: 4210995
- Block: `TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges`

## Facts (from the opinion)

Petty was convicted in the District Court of Bandera County, 30 November 1908,
of the theft of five goats and given two years in the penitentiary. The judgment
recites a jury "duly selected, empaneled and sworn" and names twelve men. The
verdict it copies is signed by a foreman, John Eckhart, who is not among them.
He argued that the record showed the jury was not the constitutional number.

## What the court held

Art. V § 13 and art. 632 C.C.P. required twelve in the District Court. The
judgment named twelve, and the court presumed the foreman's name was copied
wrongly: "Here the record affirmatively shows that appellant was tried by a jury
of twelve men." Affirmed. One judge dissented, reading the record to show
thirteen jurors, which would also break the rule of twelve.

## Formalization notes

- `theftTrial` is a district court felony. Third degree stands for "felony";
  1908 law had no degrees, and art. 33.01 gives every felony the same jury.
- `jurorsSworn := 12` is the count of names in the judgment. That the foreman's
  name was a copying error is the court's reading of the record; no block
  decides it, so this case tests only the number the rule requires.
- The block reads today's CCP art. 33.01, not art. V § 13 or art. 632 of the
  older code, so the claim is reported *stale*. Both older texts say twelve in
  the District Court. They say so for misdemeanors too, unlike today's art.
  33.01(b); that does not matter for this felony.
- Not modelled: the evidence of other goats, the third continuance, voluntary
  return of stolen property, sufficiency of the evidence.
