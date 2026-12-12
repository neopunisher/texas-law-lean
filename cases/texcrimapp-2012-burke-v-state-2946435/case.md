# Burke v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1398-11
- Decided: 27 June 2012 (not designated for publication)
- CourtListener cluster: 2946435
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Burke, a police officer, was tried for official oppression (excessive force).
Venire member Yoast told the prosecutor he did not think he could be impartial
because of rough treatment by police when he was young. Later, asked together
with two others whether he could follow the law under a juror's oath, he said
with them that he could. At the bench he said again that he did not think he
could give Burke a fair shake. The State did not try to rehabilitate him. The
defense challenged him; denied. The defense struck him, used all its strikes,
asked for another, was refused, and identified an objectionable juror who sat.

## What the court decided

The Ninth Court of Appeals upheld the denial, treating Yoast as a vacillating
juror. The Court of Criminal Appeals reversed: one contradictory answer
against consistent statements that he could not be fair did not call for
deference to the denial. Error preserved and harmful; new trial.

> "While we must give the trial court's ruling \"particular deference,\" (28)
> this deference is not absolute."

Results checked:

1. Yoast was challengeable by the defense.
2. The error was preserved.
3. Rejected: the denial is upheld because Yoast vacillated.
4. The denial reverses the conviction.

## Formalization notes

- Governing date: the ruling at voir dire. Its day is not stated; 1 January
  2010 stands in.
- `biasTowardDefendant := true`: he said he could not give this defendant a
  fair shake.
- `vacillates := true`: the field is "gives inconsistent or equivocal answers
  about following the law", and the opinion says he gave one contradictory
  statement. The court did not say he did not vacillate; it said deference to
  such a juror is not absolute.

## Analysis

Claims 1 and 2 are proved. The rejected result 3 holds under the block, and
claim 4 fails, for one reason: `rulingUpheld` returns `true` for any ruling on a
juror with `vacillates` set (unless the juror is absolutely disqualified), and
`denialReverses` returns `false` for the same juror. The block therefore turns
deference into a rule that the ruling stands. That is a block error, or at
least a reading too strong for this case: *Granados* (85 S.W.3d 217) speaks of
deference, and *Burke* reverses despite an inconsistent answer. A formalizer
could make the claims pass with `vacillates := false`, but that would put the
court's weighing of the record into the facts. Left failing. The opinion is
unpublished, so it is not precedent, but it applies the ordinary standard of
review.
