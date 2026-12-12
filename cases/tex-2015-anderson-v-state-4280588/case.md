# Anderson v. State

- Court: Court of Appeals of Texas, Tenth District (Waco), No. 10-14-00182-CR; Scoggins, J. (memorandum opinion, not designated for publication). The sample holds it as an appendix to Anderson's petition for discretionary review, PD-1550-15, and lists it under "tex".
- Decided: 29 October 2015 (petition filed 1 December 2015)
- CourtListener cluster: 4280588
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

Anderson was convicted of three counts of aggravated sexual assault of a child
(§ 22.021(a)(2)(B)). C.G. was six or seven when the offenses happened in 2008
and early 2009; count 1 alleged that on or about 14 February 2008 he penetrated
her sexual organ with his finger, and the other charges were substantially
similar. No one testified whether they were married.

## What the court held

Affirmed. For offenses before 1 September 2009 a "child" was a person under 17
who was not the actor's spouse, so the State had to prove she was not; her age
and the rest of the record allowed the jury to find it.

> "the State was required in this case to prove beyond a reasonable doubt that C.G. was not only younger than seventeen years of age but also that she was not Anderson’s spouse."

Results checked:

1. Aggravated sexual assault of a child, first degree.
2. Had she been his spouse, there would have been no offense on these dates.

## Formalization notes

- Governing date: 14 February 2008 (count 1). Counts 2 and 3 are within 2008
  and early 2009 and use the same facts.
- `victimAge := 7` ("C.G. was seven years old at the time of the incidents");
  six would give the same results.
- `married := false`: the court's finding from her age.
- `monthsActorOlder := 240` stands in: Anderson was an adult; § 22.021 has no
  age defense.
- Claim 2 states the court's reading of the former definition of "child"; the
  marriage is a supposition, not a fact of the case.
- Not modelled: the sufficiency of circumstantial proof of non-marriage, cross-
  examination, and the jury charge on culpable mental states.

Not legal advice.
