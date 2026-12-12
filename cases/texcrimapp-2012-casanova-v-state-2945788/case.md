# Casanova v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1521-11
- Decided: 21 November 2012
- CourtListener cluster: 2945788
- Blocks: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14),
  `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 36.19),
  `TxLaw.Rules.HS.ControlledSubstancePossession`

## Facts (from the opinion)

On 3 January 2007 an officer found rock cocaine and marijuana in the purse of
Casanova's wife, Esther Garza, in the hotel room the two shared. The officer
testified that Casanova appeared intoxicated and paranoid and said he had been
smoking crack and pot; Casanova denied saying so. Garza, who had pleaded guilty
to possession of the same cocaine, testified against him. No accomplice-witness
instruction was given and no one objected. The jury convicted him of possession
of less than one gram and gave one year.

## What the court decided

> "She was therefore an accomplice as a matter of law, and it was error for the
> trial court to fail to submit an accomplice-witness instruction to the jury."

The other evidence at least tended to connect him with the offense, and the
omission was not egregiously harmful. The court of appeals, which had found the
harm egregious, was reversed. (The failure to read the charge aloud was also
held not egregiously harmful.)

## Formalization notes

- Governing date: the offense. Art. 38.14 is unchanged since 1965.
- `otherEvidence`: presence in the room with the cocaine (`presentNearScene`) and
  the officer's account of an admission to smoking crack (`ownAdmission`). The
  court lists these with his appearance and his awareness of her drug use. Calling
  the admission "incriminating" is a judgment: it admits use, not possession of
  the cocaine in the purse. The court reviews it as a jury could believe it.
- The egregious-harm result is weighed from the whole record. The block returns
  no answer for it (`accompliceHarm true true = none`), so it is not claimed and
  the reversal itself is not tested.
- Jury charge not read aloud (arts. 36.14, 36.16): harm, weighed; not modelled.
- The § 481.115 ladder has no dated rule, so the claims on possession grades are
  marked stale (they hold under today's text).
- Not legal advice.
