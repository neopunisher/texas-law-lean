# JCW Electronics, Inc. v. Garza

- Court: Supreme Court of Texas, No. 05-1042
- Decided: 27 June 2008
- CourtListener cluster: 2834258
- Block: `TxLaw.Rules.CP.ProportionateResponsibility` (§§ 33.001, 33.012, 33.013)

## Facts (from the opinion)

Rolando Montez, arrested for public intoxication on 14 November 1999, was found
dead in his cell hanging from the cord of a telephone JCW had installed. His
mother, Pearl Garza, sued the City of Port Isabel and JCW. The jury found for
her on negligence, misrepresentation and breach of implied warranty of fitness,
and attributed 60 percent of the responsibility to Montez, 25 percent to the
City and 15 percent to JCW. The court of appeals affirmed on the warranty
theory, holding chapter 33 did not apply to it.

## What the court held

A claim for death from breach of implied warranty is a tort claim under chapter
33. The decedent is within "claimant" (§ 33.011(1)), and his 60 percent bars
recovery. Reversed; judgment that the claimants take nothing.

> "his contributory negligence bars recovery in this case"

## Results checked

1. The claimants are barred (§ 33.001).
2. They recover nothing, and JCW owes nothing.
3. Rejected: the court of appeals' judgment allowing recovery.

## Formalization notes

- Governing date: the death, November 1999 (the opinion dates the arrest to
  14 November and the death to a later day; 15 November is used).
- `claimant := 60` is the jury's finding for the decedent, who counts as the
  claimant by § 33.011(1).
- The City and JCW are entered as two liable defendants. No settlement.
- The amount of damages is not stated in the opinion. `$1,000,000` is a
  placeholder; the results (zero) do not depend on it.
- Not modelled: that chapter 33 applies to a UCC warranty claim (§ 33.002),
  the point the court actually argued. The claims test what follows once it
  applies.
