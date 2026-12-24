# Massey v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 26 April 2023 (on review of Massey v. State, 649 S.W.3d 500)
- CourtListener cluster: 9397351
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.23, attenuation)

## Facts (from the opinion)

On 16 February 2020 Sergeant Lukowsky followed a truck without a proper
registration sticker. Appellant was nervous and his hands shook; the area was a
"high drug area". The officer began a pat-down for his safety. Appellant reached
toward his pocket, pulled away and backed off, and was eventually tased and
handcuffed. A bag of methamphetamine that had not been there before lay on the
ground nearby. The trial court found the stop lawful, the pat-down unlawful for
lack of reasonable suspicion, and appellant's conduct to be resisting search and
evading detention. It denied suppression. He pleaded guilty (five years). The
court of appeals reversed.

## What the court decided

Reversed the court of appeals; suppression was properly denied. A new offense is
an intervening circumstance whatever its seriousness or predictability, and the
officer did not purposefully or flagrantly flout the Fourth Amendment.

> "Because we also find no evidence that
> Lukowsky purposefully or flagrantly flouted Appellant's Fourth
> Amendment rights, we conclude that any taint from the illegal Terry
> pat-down search was attenuated."

## Formalization notes

- Governing date: the search, 16 February 2020.
- `act := .personSearch` with no warrant, consent, arrest or contraband in view:
  the unlawfulness of the pat-down was not before the court, which took it as
  found. The block now has a protective frisk ground (`weaponsFrisk` with
  `specificFacts`), left unset here because the pat-down is taken as unlawful,
  so the block's agreement only repeats that input.
- `interveningEvent`: the resisting and evading, a fact the trial court found.
  `flagrantMisconduct := false` is the court's own assessment of the officer's
  purpose (no pretext; a real safety concern); the block takes flagrancy as an
  input. So the tested part is narrow: that a new offense with no flagrancy
  breaks the taint, against the court of appeals' view that a petty one does not
  count. The third claim shows the intervening event does the work.
- Temporal proximity, the first *Brown* factor, is not modelled.
- The opinion cites § 481.116(c) for one to four grams of methamphetamine;
  methamphetamine is in Penalty Group 1 (§ 481.115(c)). Grading was not at issue
  and no claim is made on it.
