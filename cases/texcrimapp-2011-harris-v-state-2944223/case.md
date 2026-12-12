# Harris v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0945-10 (359 S.W.3d 625)
- Decided: 9 November 2011
- CourtListener cluster: 2944223
- Block: `TxLaw.Rules.PE.SexualOffenses` (`exposureOffenses`, `offense2111On`)

## Facts (from the opinion)

In a single act Harris masturbated in his car knowing that a six-year-old girl
and two nine-year-old girls were present. He pleaded guilty to three counts of
indecency with a child by exposure, one per child, and got ten years on each.

## What the court decided

The Thirteenth Court of Appeals held each child present made a separate
offense. The CCA reversed and remanded to reform the judgment: the act of
exposure is what is punished.

> "the unit of prosecution is each exposure."

Results checked:

1. The exposure before each girl satisfies § 21.11(a)(2)(A), third degree.
2. One act of exposure before three children is one offense.
3. Rejected: it is three offenses.

## Formalization notes

- The offense date is not in the opinion. 1 January 2008 is assumed (the
  indictment's "not the spouse" wording puts it before 1 September 2009; the
  court of appeals decided in 2010). Any date from 1 September 1994 to then
  gives the same answers to claim 1.
- `monthsActorOlder := 240` is assumed; Harris's age is not given. It only
  rules out the age defense.
- `exposureOffenses` records this very holding (its docstring cites *Harris*),
  so claims 2 and 3 are regression tests of the block, not independent checks.
- The sentences and § 3.03 are not modelled.
- Cluster 2944224 is a second copy of the same opinion.
