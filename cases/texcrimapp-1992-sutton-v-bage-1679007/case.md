# State ex rel. Sutton v. Bage

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 71227
- Decided: 15 January 1992 (822 S.W.2d 55)
- CourtListener cluster: 1679007
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 44.01)

## Facts (from the opinion)

The trial judge signed a written order quashing an indictment on 16 November
1990. The district clerk filed it on 20 November. The District Attorney filed
the State's notice of appeal on 4 December. The clerk of the court of appeals,
on that court's instruction, declined to file the appeal as late.

## What the court decided

"Entered by the court" in art. 44.01(d) means signed by the judge (*State v.
Rosenbaum*, 818 S.W.2d 398). The notice was untimely and the clerk had no
ministerial duty to file it. Mandamus denied.

> "Given our holding in Rosenbaum , it is clear that the State's notice of
> appeal here was not timely under Article 44.01(d) and Rule 41(b)(1)."

Results checked:

1. A notice filed on 4 December of an order signed 16 November 1990 was out of
   time.2. The State could not maintain the appeal.

## Formalization notes

- Governing date: the order was signed on 16 November 1990, when the period was
  15 days. The 15th day, 1 December 1990, was a Saturday, so the block allows
  Monday 3 December (`CaseLaw.weekendExtends`); 4 December is still late.
- The relator and the dissents would have run the time from the clerk's filing
  on 20 November, which would make 4 December timely. The block takes the day
  of entry as an argument and does not choose between signing and filing (its
  docstring says signing), so that dispute is not something a claim can test.
- The dissent says the State also faxed a notice to the clerk on 4 December;
  the date is the same.
