# Madden v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 22 May 1985 (opinion by McCormick, J.)
- CourtListener cluster: 1565150
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

The appellant, tried for a rape of 5 August 1978, had given the police a written
statement during custodial interrogation that day. On cross-examination the
State set out to impeach him with parts of it. The defense objected and asked
that the court first determine whether it was freely and voluntarily given. The
trial court overruled the objection.

## What the court decided

Reversed and remanded. Art. 38.22 §§ 5 and 6 require a voluntariness
determination when the defendant asks for it, even for a statement used only to
impeach.

> "where the trial judge, as in the instant case, refuses to determine the
> voluntariness of the statement at the specific request of the defendant, we
> have no choice but to find reversible error"

## Formalization notes

- The one fact is that the question was raised
  (`voluntarinessQuestioned := true`). This is a thin test:
  `s3822_6_findingsRequired` reads only that field. What it does check is that
  the block puts no case-in-chief limit on § 6, which is the point the court
  decided.
- Whether the statement was in fact voluntary was not decided.
- Marked stale by the checker: the rule takes no date and art. 38.22 has been
  amended since 1978. § 6's sentence about an independent finding, quoted in the
  opinion, is in the same terms the block applies.
- Sufficiency and venue rulings are not modelled.

Not legal advice.
