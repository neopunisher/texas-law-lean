# Bullard v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 51025 (548 S.W.2d 13)
- Decided: 16 February 1977 (rehearing denied 9 March 1977)
- CourtListener cluster: 1497571
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. I § 15)

## Facts (from the opinion)

Bullard's felony theft conviction was affirmed, but the cause was remanded for a
new penalty hearing because one of two prior convictions alleged for enhancement
had not been properly proved. He had elected at the original trial to have the
judge assess punishment. Before the new hearing he moved to withdraw that
election and have a jury, saying the truth of the prior convictions raised fact
issues. The motion was overruled; the trial court found the priors true and
assessed life imprisonment.

## What the court decided

No error. Art. I § 15 guarantees a jury only where one existed at common law or
by statute in 1876, and assessing punishment was not part of that right; he was
also bound, on the limited remand, by his earlier waiver.

> "neither the State nor federal Constitution gives an accused the right to have
> a jury on the issue of punishment"

Results checked:

1. Art. I § 15 preserves no jury on the assessment of punishment.
2. The judge could decide the facts at the penalty hearing although a jury was
   asked for.
3. Appellant's reading, that § 15 gives a jury there, is rejected.

## Formalization notes

- Governing date: the decision date. The date of the new penalty hearing is not
  in the opinion, and § 15 has had no amendment that bears on it since 1935.
- `proceeding := .punishmentOfAccused`: the hearing was a penalty hearing, and
  the priors were alleged to enhance punishment. The dissent's view that their
  truth is an issue of fact apart from punishment is the losing reading.
- The block names *Bullard* as its source for this case of `juryPreserved`, so
  agreement here tests that the block states the holding, not an independent
  prediction.
- `juryDemandedAndNotWaived := true` and `evidenceConflicts := true` take
  appellant's side on both, so that claim 2 turns on § 15 alone. The court also
  held he was bound by his waiver (an independent ground, not claimed), and he
  later admitted his identity as the person convicted.
- Not modelled: art. V § 10, art. 37.07, waiver on remand.

Not legal advice.
