# State v. Moreno

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0821-08
- Decided: 23 September 2009 (294 S.W.3d 594)
- CourtListener cluster: 1789280
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 44.01(a)(1))

## Facts (from the opinion)

Moreno was tried by jury for cocaine possession from 21 May 2007. Before the
State rested, the judge, out of patience with a late witness, granted the
defense motion for a directed verdict, made on the ground that the elements had
not been met, saying he did not think they were. A few days later he signed an
order granting a "Directed Verdict" and dismissing the cause with prejudice. The
State appealed, arguing that no verdict can be directed before the State rests,
so the order was really an appealable dismissal of the indictment. The court of
appeals dismissed for want of jurisdiction.

## What the court held

Affirmed. In substance the order was an acquittal, which the State cannot appeal.

> "it is “a resolution, correct or not, of some or all of the factual elements of the offense charged.”"

Results checked:

1. The State may not appeal the order, even read as a dismissal.

## Formalization notes

- Governing date: the signed order, "a few days" after 21 May 2007; 24 May 2007
  stands in.
- The order is given the State's reading (`dismissesCharge`, "dismissed with
  Prejudice"), so that only `findsEvidenceInsufficient` stands against the
  appeal. That field is set from the record: the motion was for a directed
  verdict on unmet elements, the judge said so, and the order grants a directed
  verdict. The block's docstring cites this case.
- `jurySworn`: the jury trial had begun. It does not enter into (a)(1).
- The State's two theories (no authority to direct a verdict early; invited
  error) are not inputs of the block.
- Not legal advice.
