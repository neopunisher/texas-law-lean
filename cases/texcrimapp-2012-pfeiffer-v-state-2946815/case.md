# Pfeiffer v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1234-11
- Decided: 18 April 2012
- CourtListener cluster: 2946815
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 44.01(c))

## Facts (from the opinion)

The trial judge denied Pfeiffer's motion to suppress methamphetamine found in a
traffic stop. He pleaded guilty to possession under a plea bargain and appealed
the suppression ruling. In its brief the State raised a cross-issue: the trial
court had wrongly excluded the trooper's testimony about a telephone call from
an investigator. The State filed no notice of appeal of its own.

## What the court held

The Sixth Court of Appeals held it had no jurisdiction over the cross-issue
because the State had filed no notice of appeal. The Court of Criminal Appeals
reversed.

> "We hold that the State need not file its own notice of appeal when it raises
> a cross-point concerning a ruling on a question of law under Article 44.01(c)."

(The quotation removes the footnote number and line breaks.)

## Formalization notes

- `convicted := true` (guilty plea), `defendantAppeals := true`.
  `mayRaiseCrossPoint` takes no notice of appeal, which is the holding.
- Date: the opinion gives no judgment date. The court of appeals number
  (06-11-00001-CR) puts it in late 2010; 1 December 2010 stands in. Any day
  from 3 November 1987 gives the same answer.
- The block's docstring for `mayRaiseCrossPoint` cites this case, so this is a
  regression test of that encoding.
- Cluster 2946816 is the same opinion in a second copy; it has no case of its
  own.

Not legal advice.
