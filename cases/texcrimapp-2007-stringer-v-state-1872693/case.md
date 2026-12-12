# Stringer v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-757-06
- Decided: 7 November 2007
- CourtListener cluster: 1872693
- Block: `TxLaw.Rules.CR.PleasAndWaivers` (arts. 1.13, 1.15)

The same opinion is also in the sample as cluster 2938519 (the slip opinion); it
is not formalized twice.

## Facts (from the opinion)

Stringer, charged with possession of child pornography (third-degree felony),
pleaded guilty before the judge without a plea bargain. In signed written
admonishments he waived a jury "both as to my guilt and assessment of my
punishment" and, in the next sentence, "Under Art. 1.15" waived appearance,
confrontation and cross-examination and consented to stipulations. He signed no
other waiver of confrontation. At punishment he objected on Confrontation
Clause grounds to an unadjudicated offense in the presentence report. The court
of appeals held the written waiver reached the punishment hearing.

## What the court held

Reversed: the art. 1.15 waiver reached the guilt stage only.

> "Because Article 1.15 applies only to the guilt stage, we hold that Stringer’s written waiver of his right to confrontation and cross-examination applied only to the guilt stage."

Results checked:

1. The waiver made with the plea did not waive confrontation at punishment.
2. Art. 1.15 applied to the guilt stage of this bench plea, and does not reach a
   case with a jury verdict.
3. Rejected: the waiver applied at punishment.

## Formalization notes

- `confrontationWaivedAtPunishment` takes one fact, whether there was a
  separate waiver for punishment. The record shows only the art. 1.15 paragraph
  (`separateWaiver := false`). The block was written from this holding and the
  function returns its argument, so claim 1 is a weak test: it cannot weigh the
  State's argument from the wording and placement of the paragraph.
- Confrontation objections and harm were remanded and are not tested.
- The plea date is not given; 2005 stands in.
- Not legal advice.
