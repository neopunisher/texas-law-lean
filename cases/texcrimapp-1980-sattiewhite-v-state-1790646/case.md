# Sattiewhite v. State

- Court: Court of Criminal Appeals of Texas; panel opinion 5 December 1979 (Phillips, J.), opinion on State's motion for rehearing en banc 7 May 1980 (Clinton, J.)
- Decided: 7 May 1980
- CourtListener cluster: 1790646
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 36.19); `TxLaw.Rules.PE.RobberyAndBurglary` (the indicted theory)

## Facts (from the opinion)

Aggravated robbery under § 29.03(a)(2): the indictment alleged a threat with a
gun to Maxine Wong while in the course of committing theft of money "from said
complainant, the owner of said property, without the effective consent". The
application paragraph required the theft, the intent, the threat and the gun,
but not those descriptive words. No objection. The cashier testified that no
money was taken. 25 years, enhanced.

## What the court held

The panel found fundamental error and reversed. On rehearing the court en banc
held that the charge, which required every element and the legal theory the
State advanced, was not fundamentally defective, and overruled the ground.

> "Accordingly, the first ground of error must be overruled."

Results checked:

1. No reversal for the unobjected omission.
2. The panel's reversal is rejected.

## Formalization notes

- The trial date is not given; 1 January 1977 stands in.
- `convictsOnUnallegedTheory` is computed: indictment theory and charge are the
  same predicate of the robbery block. That the omitted words add no theory or
  element is read from the two instruments; the words about ownership and
  consent are already inside "in the course of committing theft".
- `lawNeverApplied := false`: the charge applied the law to the facts.
- The block's answer comes from its pre-*Almanza* rule that unobjected error
  which is not one of its two kinds of fundamental error presents nothing.
  Compare *Young v. State* (1981, `texcrimapp-1981-young-v-state-2375611`),
  where an omitted element was held fundamental and the block disagreed.
- Not modelled: the second and third grounds (prior conviction papers;
  circumstantial evidence charge).

Not legal advice.
