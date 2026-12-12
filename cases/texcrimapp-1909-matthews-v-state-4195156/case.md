# Matthews v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 10 November 1909; rehearing overruled 1 December 1909
- CourtListener cluster: 4195156
- Block: `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

Matthews was convicted of violating the local option law (selling intoxicating
liquor in Grayson County) and given a $25 fine and twenty days in the county
jail. The sales were "principally during the summer and fall of 1908". The
indictment was returned on 11 December 1908. The charge let the jury convict on
a sale at any time during 1908 before that day, and the State was not made to
elect a transaction.

## What the court held

The charge was not reversible error. The court stated the rule it measured it by:
"The usual rule is, a party can be convicted in misdemeanor cases for violation
of the law if it occurred within two years prior to the return of the
indictment." Affirmed.

It also held that the County Court term at which he was tried was lawful
(art. V §§ 17 and 29). No block computes that.

## Formalization notes

- The offense is `Kind.other`, `grade := .classB`. Misdemeanors had no classes in
  1908; art. 12.02(a) gives every class two years, so the choice changes nothing.
- `presented` is the day the indictment was returned, 11 December 1908.
- `earliestCharged` is 1 January 1908, the earliest day the charge reached. If
  that day is in time, every day the jury could have used is.
- `summerSale` is 21 June 1908, a stand-in for "the summer of 1908".
- The block reads today's art. 12.02, so all three claims are reported *stale*
  (1908 governing date; CCP recodified 1965, amended later). The court's own
  statement of the period, two years, is the same as today's art. 12.02(a).
- Not modelled: whether the State had to elect, the comment on silence, the
  County Court terms, sufficiency of the evidence, venue.
