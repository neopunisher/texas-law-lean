# Wasylina v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0519-07
- Decided: 28 January 2009 (275 S.W.3d 908)
- CourtListener cluster: 1451028
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09),
  `TxLaw.Rules.PE.CulpabilityAndParties` (Penal Code § 6.02(e))

## Facts (from the opinion)

Wasylina was indicted for manslaughter. Over his objection the judge also
submitted criminally negligent homicide; the jury convicted of that. The court
of appeals found no evidence that he failed to perceive the risk, held the
evidence legally insufficient, and rendered an acquittal.

## What the court decided

Reversed and remanded: proof of recklessness is proof of criminal negligence.

> "We hold that proving the greater culpable mental state of recklessness
> necessarily proves the lesser culpable mental state of criminal negligence"

Results checked:

1. Criminally negligent homicide is a lesser included offense of manslaughter
   (art. 37.09(3)).
2. Proof of recklessness proves criminal negligence (§ 6.02(e)).
3. Rejected: the court of appeals' view that proof of recklessness does not
   prove criminal negligence.

## Formalization notes

- The offense date is not stated; the date used is the date of decision. Art.
  37.09 and § 6.02(e) have read the same since 1974.
- Both offenses require a death; they differ only in mental state.
- The block's `Offense` needs a victim string; the decedent is "Guthrie".
- Not claimed: whether the instruction was proper (the second step was left to
  the court of appeals on remand).
