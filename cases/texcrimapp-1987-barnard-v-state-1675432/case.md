# Barnard v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 8 April 1987 (730 S.W.2d 703)
- CourtListener cluster: 1675432
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Capital murder; trial in March 1981. The State's challenges for cause were
sustained against:

- Sliger, "the classical equivocating juror": strong scruples against the death
  penalty, then said he could set them aside, then that they would
  substantially affect his deliberations. The State later withdrew the
  challenge and struck him peremptorily.
- Allen, who in the end said he could never convict of capital murder on
  circumstantial evidence.
- Barnes, who had reached a conclusion on guilt that would prejudice his
  verdict.

## What the court decided

Affirmed. The challenges to Sliger (with deference to the trial judge), Allen
and Barnes were properly sustained.

> "We find that the trial court did not err by granting the State's challenge for cause to this prospective juror."

Results checked:

1. Sustaining the challenge to Sliger was not error.
2. The State could challenge Allen for cause.
3. Barnes was to be discharged for his conclusion on guilt.

## Formalization notes

- Governing date: the trial, March 1981.
- Claims use the undated rules (`challengeableOn` answers `none` before
  26 August 1991), so the checker marks them stale.
- Sliger: `stances := [.neverDeath]`, `vacillates := true`. The answer rests on
  the block's deference to the trial court for a vacillating juror. The holding
  that the peremptory strike cured any error is not modelled.
- Allen: `stances := [.neverConvictOnKindOfEvidence]`.
- Barnes: a conclusion with `saysWillInfluence := true`. The opinion quotes the
  text then numbered (a)(10). That a juror answering yes is discharged without
  further questioning is not modelled. Venireman Moore, excused for the same
  reason, is not stated separately.
