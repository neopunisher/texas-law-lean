# Tigner v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 71839
- Decided: 22 May 1996 (928 S.W.2d 540; Mansfield, J.)
- CourtListener cluster: 2413947
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

Arrested on 30 September 1993 for capital murder, the appellant gave a
tape-recorded statement a few days later. The State gave the defense a
transcript, and on 24 January 1994 a copy of the tape, four days before the
suppression hearing and seven days before voir dire. The jury was sworn 27 days
after the copy, and the statement was played on 24 February over an objection
under art. 38.22 § 3(a)(5).

## What the court decided

Reversed. A transcript is not a "copy", and "the proceeding", before which the
copy must be given by the 20th day, includes voir dire.

> "We therefore conclude that the term “proceeding,” as used in Article 38.22
> § 3(a)(5), encompasses voir dire."

## Formalization notes

- `copyDaysBefore` is counted from the tape (24 January) to voir dire (31
  January). Which event is "the proceeding" was the legal question, and the
  block takes the count as given: the claims test the 20-day rule applied to
  these dates, not the holding that voir dire is part of the proceeding.
  Counted to the swearing of the jury (27 days) the block would admit the tape.
- That a transcript is not a copy is already in the field's docstring.
- Warnings and waiver are taken as proper; they were not complained of. The
  claim of self-defense in the statement does not raise § 3(c).
- Harm analysis is not modelled.

Not legal advice.
