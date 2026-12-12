# Pavon v. State

- Court: Court of Appeals of Texas, First District (Houston); the sample lists it under `tex`
- Docket: 01-16-00076-CR (memorandum opinion, not designated for publication)
- Decided: 11 May 2017
- CourtListener cluster: 4390791
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

K.P., 11, testified that Pavon, a neighbour, pulled her pants down, touched her
vagina and tried to "put his private" in her "butt" and it hurt. He was
indicted for aggravated sexual assault of a child by causing his sexual organ
to contact her anus, § 22.021(a)(1)(B)(iv), (2)(B). The jury convicted and
assessed 85 years.

## What the court held

Affirmed: the evidence was sufficient for a rational jury to find contact.

> "A person commits the offense of aggravated sexual assault of a child if he
> intentionally or knowingly causes the anus of someone younger than 14 years
> of age to contact his sexual organ."

Results checked:

1. Contact with the child's anus, without penetration, is aggravated sexual
   assault, first degree.

## Formalization notes

- The offense date is not stated; 1 January 2015 is used (the clause and grade
  are the same from 2007 to the 2017 opinion).
- `victimAnusContact := true`, `penetratedAnus := false`: the attempted
  penetration that "hurt" is the contact the jury found. Whether the testimony
  proves it (credibility, the DNA evidence, art. 38.07) is the question the
  court decided, and no block computes it. The claim tests only the legal step
  from that contact and her age to the offense, and is a light test.
- `monthsActorOlder := 240`: his age is not stated; he is the father of her
  11-year-old playmate. It changes nothing under § 22.021.
