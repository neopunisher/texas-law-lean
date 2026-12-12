# Ngo v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: PD-0504-04
- Decided: 16 March 2005 (175 S.W.3d 738)
- CourtListener cluster: 1369576
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 36.19 and *Almanza*)

## Facts (from the opinion)

Ngo was tried for credit card abuse (Penal Code § 32.31) for conduct of
13 December 2002. The application paragraphs let the jury convict if he stole
the card, or received it knowing it was stolen, or presented it, with no
instruction that the jurors agree on one of the three acts. His counsel said he
had no objection to the charge. The prosecutor told the jury it need not be
unanimous on a theory. The jury returned a general verdict of guilty.

## What the court decided

The court affirmed the court of appeals: the charge allowed a non-unanimous
verdict, and the error, unobjected, caused egregious harm.

> "we will not reverse for jury-charge error unless the record shows "egregious harm" to the defendant."

Results checked:

1. Saying "no objection" leaves the error unpreserved.
2. Unpreserved error is not forfeited: the record still has to be weighed (the
   State's first ground, which it abandoned after *Bluitt*).
3. Because it is unpreserved, "some" harm would not reverse.

## Formalization notes

- Trial date: not given; 1 June 2003 stands in (offense December 2002, appeal
  decided 2005). Nothing turns on the day after 1975.
- "No objection" is `complaint := none`, as the block's `Complaint` docstring
  says.
- `contested := true` (Ngo denied using the card and stealing any card);
  `abstractOnly := false` (the fault is in the application paragraphs).
- The egregious-harm finding itself is the court's judgment, an input to
  `s3619`, so it is **not** claimed.
- Not modelled: the unanimity requirement and whether the three acts are three
  offenses or three means of one (the main question of the case), and
  § 32.31(b). The test is narrow: preservation and the standard of harm.
