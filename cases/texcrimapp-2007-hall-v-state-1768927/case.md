# Hall v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1594-02
- Decided: 9 May 2007 (225 S.W.3d 524)
- CourtListener cluster: 1768927
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09). The batch listed
  the case under Penal Code § 46.04, which the opinion only cites in passing.

## Facts (from the opinion)

Hall was indicted for murder: that he caused the death of an individual by
shooting the individual with a gun, (a) with intent to cause death, or (b) with
intent to cause serious bodily injury and committing an act clearly dangerous
to human life. He was convicted of aggravated assault by threat.

## What the court decided

The court held that only the pleadings test applies at the first step of the
lesser-included-offense analysis, and that aggravated assault by threat was not
included in the murder alleged. The court of appeals, which had held the
conviction void, was affirmed.

> "The facts required to prove the lesser offense include two that are not the
> same as, or less than, those required to establish the offense charged"

Results checked:

1. Aggravated assault by threat is not included in murder with intent to kill.
2. Nor in the second theory of murder.

## Formalization notes

- Governing date: the decision. Art. 37.09 has read the same since 1974.
- The elements are the court's own two lists. The two facts it says murder does
  not require, the threat and the display, are written as their own strings. The
  block matches facts as written, so the test is whether 37.09(1)-(4) as
  modelled lets either murder theory reach a lesser offense that needs them.
- `injury := 0` for the threat: nothing is injured, and the threat itself is an
  element.
- The court lists "intentionally, knowingly, or recklessly" for the assault, so
  its lowest state, reckless, is used.
- Not modelled: the second step (no affirmative account of the evidence is
  needed once the first step fails) and the preservation point in the dissent.
