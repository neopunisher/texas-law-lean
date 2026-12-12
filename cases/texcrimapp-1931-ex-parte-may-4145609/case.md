# Ex parte May

- Court: Court of Criminal Appeals of Texas (original habeas corpus)
- Decided: 27 June 1931
- CourtListener cluster: 4145609
- Block: `TxLaw.Rules.CN.LegislativeVoteThresholds`

## Facts (from the opinion)

May was arrested on 22 June 1931 for violating § 3c of H.B. 336 (42nd
Legislature, Regular Session), which adjourned on 23 May 1931. The free
conference committee substitute was adopted in the House on a record vote of
less than two-thirds of the elected members, and in the Senate viva voce with
no record vote.

## What the court decided

The vote that directs an earlier effective date must be taken on the bill as
finally agreed. The act was not yet in effect; May was discharged.

> "effective and that his arrest and detention are unauthorized."

Results checked:

1. The final votes do not meet art. III, § 39.
2. The act was not in force on 22 June 1931.

## Formalization notes

- Governing date: the arrest, 22 June 1931.
- House count: the opinion says only "less than two-thirds"; 99 of 150 (one
  short) is used. Senate: `yeasAndNays := false`; its count is immaterial.
- `directed := some (23 May)` stands for the act's emergency direction to take
  effect at once; the opinion gives no passage date, and any day before the
  arrest gives the same result.
- That the final vote, not an earlier one, is the § 39 vote is the court's
  holding; the block is given those votes. It computes that they fall short and
  that ninety days had not passed.

Not legal advice.
