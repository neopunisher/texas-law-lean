# In the Interest of R.A.H.

- Court: Supreme Court of Texas (per curiam)
- Docket: 03-0774
- Decided: 13 February 2004 (130 S.W.3d 68)
- CourtListener cluster: 5277116 (the same opinion is also cluster 894507)
- Block: `TxLaw.Rules.FA.ParentagePresumptionAndLimits`

## Facts (from the opinion)

R.A.H. was born to Hernandez in 1995. Avila filed a voluntary paternity suit.
At a hearing on 27 August 1997 Hernandez and Avila apparently agreed to his
paternity (only an unsigned docket entry records it). The trial court signed a
decree of paternity on 26 September 1997. On 26 September 2001 Jojola, who was
not a party to that suit, petitioned to contest paternity, with DNA results.
The Uniform Parentage Act (effective 14 June 2001) governs the petition.

## What the court decided

The court of appeals held the petition untimely under § 160.609(b). The
Supreme Court reversed: the "effective date" of an adjudication is the date
judgment was rendered, which here was the day the decree was signed, so the
petition was in time.

> "We hold judgment was rendered and paternity adjudicated on September 26,
> 1997 when the trial judge signed the paternity decree."

Results checked:

1. Jojola's petition of 26 September 2001 is timely (four years from the
   decree of 26 September 1997).
2. Rejected: the petition is untimely.
3. Measured from the 27 August 1997 hearing it would have been late (the court
   says the filing was more than four years after the hearing).

## Formalization notes

- Governing date: the day the petition was filed, 26 September 2001.
- The block does not decide which day is the "effective date" of an
  adjudication; that was the legal question, answered from the absence of any
  record of an oral rendition. `decree` takes the day the decree was signed,
  and `hearing` the day the court of appeals used. What the claims test is
  therefore the period itself: the petition was filed on the fourth
  anniversary exactly, so it is in time only because § 160.609(b) says "not
  later than". (The opinion's "less than four years after" is loose: it was
  four years to the day.) 26 September 2001 was a Wednesday.
- `birth`: the opinion gives only the year; 1 January 1995 stands in. It is
  used only for § 160.607, which needs a presumed father; none is mentioned.
- Jojola: `who := .otherIndividual`, not a party, no acknowledgment.
- Not legal advice.

## Analysis

All three claims hold, but the check marks them *stale*: §§ 160.607 and 160.609
were amended on 1 September 2011 (S.B. 502), and § 160.204 in 2003 and 2015.
The words of § 160.609(b) that the opinion quotes (not later than the fourth
anniversary of the effective date of the acknowledgment or adjudication, for a
non-signatory non-party other than the child) are the ones the block reads, so
the result is not expected to turn on the amendments. The enrolled 2011 text was
not compared here.
