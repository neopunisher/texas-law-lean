# Romo v. State

- Court: Court of Criminal Appeals of Texas
- Docket: No. 52806
- Decided: 19 July 1978 (568 S.W.2d 298), on the State's motion for rehearing
- CourtListener cluster: 1787952
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (arts. 36.14, 36.19)

## Facts (from the opinion)

On 4 July 1974 Trevino, a passenger in a car Romo was driving, shot and killed
Martinez. Romo was convicted of murder as a party. The charge instructed
abstractly on §§ 7.01 and 7.02(a), but its application paragraphs submitted
murder and manslaughter as though Romo were the shooter. Romo made no objection
to that and requested no charge applying the law of parties.

## What the court decided

On Romo's motion for rehearing a majority had reversed for fundamental error.
On the State's motion the court held otherwise and affirmed:

> "in the absence of an objection, when the trial court fails to apply the law
> of parties to the facts of the case, it is not fundamental error."

It also held the evidence sufficient to show Romo aided Trevino with intent to
promote the murder.

Results checked:

1. The unobjected omission does not reverse: affirmed.
2. Reversal as fundamental error (the earlier rehearing opinion) is rejected.

## Formalization notes

- `appealDecided` is 19 July 1978, so the pre-*Almanza* fundamental-error
  doctrine applies. The trial date is not stated; with no complaint it does not
  matter, and 1 January 1975 stands in.
- `complaint := none`: no objection and no request.
- **The one judgment.** `lawNeverApplied := false`: the charge did apply the law
  to facts (Romo as the shooter); what it left out was the application of the
  law of parties. Judge Odom's opinion called this no application at all; with
  `lawNeverApplied := true` the block reverses, as he would. The block has no
  field for "the law of parties is defined but not applied", so this case is
  decided by how that field is read.
- The sufficiency holding is not tested: intent to promote is the whole dispute
  and `Complicity` takes it as a fact. The excluded hearsay point is not modelled.
