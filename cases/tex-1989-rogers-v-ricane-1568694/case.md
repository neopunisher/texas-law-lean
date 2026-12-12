# Rogers v. Ricane Enterprises, Inc.

- Court: Supreme Court of Texas
- Decided: 14 June 1989
- CourtListener cluster: 1568694
- Block: `TxLaw.Rules.CP.AdversePossessionPeriods` (Civ. Prac. & Rem. Code § 16.024)

## Facts (from the opinion)

The Rogers Group brought trespass to try title on 2 April 1984 to recover a
working interest under a partial assignment of an oil and gas lease. The Ricane
Group moved for summary judgment on limitations, asserting peaceable and
adverse possession from 1979, through drilling and production, for more than
three years. The motion put no chain of title into the record.

## What the court held

The three-year statute needs "title" or "color of title", which the movant did
not prove, so summary judgment cannot rest on it. Reversed and remanded.

> "Because the Ricane Group has failed to meet their burden of proving adverse possession under “title” or “color of title” as a matter of law, summary judgment cannot be sustained on the basis of the running of the three-year statute of limitations."

Results checked: more than three years had passed; on this record the
three-year statute does not bar the suit.

## Formalization notes

- `chain := .neither` records that no chain of title or color of title was shown
  on summary judgment. It is the state of the record, not a finding that none
  exists. The test is narrow: possession for more than three years, without
  that showing, does not bar the suit.
- Possession "began in 1979"; 31 December 1979 is used, so the elapsed time to
  2 April 1984 is 4 years and 93 days (the shortest possible).
- Peaceable and adverse possession are taken as the movant asserted them.
- `cultivatesUsesEnjoys := true` (drilling and production). No taxes or
  registered deed were shown, so § 16.025 is not met; § 16.026's ten years had
  not run.
- The suit was filed before the 1985 codification; the court quoted § 16.024.
- Not legal advice.

## Analysis

All claims hold. The checker marks them stale: §§ 16.024–16.026 were codified
on 1 September 1985, after the 1984 filing, and § 16.025 was amended in 2021.
The court applied the 1986 codification of § 16.024, whose words are those the
block reads.
