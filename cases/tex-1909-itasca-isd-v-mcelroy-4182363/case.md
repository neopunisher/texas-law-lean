# Itasca Independent School District v. McElroy

- Court: Supreme Court of Texas (certified question)
- Decided: 15 December 1909
- CourtListener cluster: 4182363
- Block: `TxLaw.Rules.CN.LegislativeVoteThresholds`

## Facts (from the opinion)

A constitutional amendment on public schools was voted on at the 1908 general
election. It received a majority of all the votes cast for and against it, but
not a majority of all the votes cast in the election for Governor.

## What the court decided

"A majority of the votes cast" in art. XVII, § 1 means the votes cast on the
amendment, so it was adopted.

> "the words 'a majority of the votes cast' refer to the vote cast upon the
> amendment"

Results checked:

1. The amendment was adopted.

## Formalization notes

- Governing date: the 1908 general election (3 November 1908).
- The opinion gives no vote counts. `yes = 90,000`, `no = 70,000` and a
  governor's-race total of 200,000 are made up to satisfy the two stated
  relations (more for than against; fewer than half of all ballots for). The
  result is the same for any counts with those relations.
- A weak test: `art17_1c` takes only the votes for and against, so the court's
  reading of the denominator is already the block's. The claim would catch a
  block that asked for more than a simple majority.
- No `#rules`: the only facts are two vote counts, which are not a block type.
- The 1909 text predates § 1(c); the phrase is the same.

Not legal advice.
