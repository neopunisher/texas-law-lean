# Cuevas v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0144-25
- Decided: 2 April 2026
- CourtListener cluster: 10837576
- Blocks: `TxLaw.Rules.PE.SelfDefense`,
  `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

In July 2017 Cuevas shot into Omobhude's ("Ose") car in a shopping-center
parking lot and Ose died. Cuevas testified that he had gone to sell marijuana
and brought a handgun; that Ose held a gun to his head, choked him, took his
phone and marijuana, and then cocked the gun and threatened to kill him. It
was stipulated that he was involved in criminal activity (marijuana, other than
a Class C misdemeanor). Over his objection the charge told the jury about the
presumption of reasonableness and that it does not apply to one engaged in
criminal activity. At trial the State repeatedly said a person committing a
crime cannot claim self-defense. He was convicted of murder.

## What the court held

The court of appeals found the presumption instruction erroneous but harmless.
The Court of Criminal Appeals assumed error, held the error caused some harm,
and reversed.

> "Since the error in submitting the presumption was objected to"

It also stated that the law "deprives a defendant of only a presumption of
reasonableness" when he is committing a crime.

Results checked:

1. No presumption of reasonableness on these facts.
2. Self-defense was still raised for the jury.
3. The State's statement that a person committing a crime cannot claim
   self-defense is rejected.
4. Instructing on the inapplicable presumption was error (assumed by the court).
5. The objection preserved the complaint.

## Formalization notes

- The encounter is Cuevas's own account. `knewCrime := some .robbery` is that
  account, so that criminal activity is the only thing removing the
  presumption; the State disputed it. `provoked := false` likewise (a
  provocation charge was also given; not modelled).
- `foundReasonable := false` in the base facts is not a finding. Claims 2 and 3
  use `selfDefenseRaised`, which takes reasonableness as found, as the question
  for the charge requires.
- `notRaisedByEvidence := !presumed encounter`: taken from the self-defense
  block's answer, not from the court. The court did not decide the error point
  itself; it accepted the court of appeals' finding.
- `means := .dictated`: the objection was argued on the record at the charge
  conference.
- Harm: the "some harm" finding weighs the four *Almanza* factors (voir dire,
  argument, rulings), which the block does not do. It is not claimed. The result
  (reversal) is therefore not tested.
- Day of the offense within July 2017 and the trial date are not given; 1 July
  2017 stands in for both.
- Governing date: the offense, July 2017.

Not legal advice.
