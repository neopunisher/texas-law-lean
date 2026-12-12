# Heath v. State

- Court: Court of Appeals of Texas, Fifth District (Dallas), No. 05-14-00806-CR; memorandum opinion by Lang, J.
- Decided: 30 July 2015
- CourtListener cluster: 4279161
- Where the text comes from: the cluster is Heath's motion to the Court of Criminal Appeals (filed 17 September 2015, No. PD-1206-15) for more time to file a petition for review; the court of appeals opinion is attached to it, with exhibit pages that did not scan cleanly. The Court of Criminal Appeals decided nothing in this document.
- Blocks: `TxLaw.Rules.Theft`, `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts

From the opinion. A night watchman at a metal recycler saw a man throw bags of
aluminum over the fence and leave with them in a shopping cart. An officer
stopped Heath with aluminum in a cart; it weighed over a hundred pounds. Heath
was indicted for theft, a state jail felony because the property was aluminum
and worth less than $20,000, with two prior state jail felonies alleged under
§ 12.425(a). The jury found him guilty and the enhancements true and assessed
five years of imprisonment.

A police report among the attached exhibit pages dates the offense Saturday,
29 March 2014 and gives $166.50 for the aluminum (the page is badly scanned).

## What the court held

The court of appeals affirmed the conviction and modified the judgment to
correct the degree of the offense:

> "Theft is a state jail felony if the value of the property stolen is less than $20,000 and the property stolen is aluminum."

and, of the judgment, "the judgment lists an incorrect degree for the offense".
The page stating what degree the judgment listed did not survive the scan.

Results checked:

1. The offense is a state jail felony, although by value alone it would be a
   lower grade.
2. With two prior state jail felonies it is punished as a third degree felony,
   and five years is within that range.

## Formalization notes

- Governing date: the offense, 29 March 2014 (police report). Theft is graded
  with `Theft.gradeOn` (the 2011 text) and punishment with
  `RepeatFelonyOffenders.punishmentOn`.
- `value := 166_50` from the police report. The opinion says only that it was
  under $20,000; (e)(4)(F) gives the same result for any value below that.
- The priors are entered as two § 12.35(a) state jail felonies, as alleged and
  found true. The police report lists a 2005 forgery sentence of two years "in
  prison" and a 2011 enhanced theft; which convictions were alleged, and what
  kind each was, is not checked here.
- "Incorrect degree": the offense keeps its state jail grade; only the
  punishment range is raised. The claim that the grade is not third degree
  rests on this reading of the modification; the listed degree is not in the
  text.
- Sufficiency of the evidence on identity is not modelled.

Not legal advice.
