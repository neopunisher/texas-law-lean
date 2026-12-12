# Clark v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 17 September 1986
- CourtListener cluster: 2461154
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Capital murder committed on 4 April 1981.

- Hall had scruples against the death penalty, was rehabilitated and
  re-questioned, and in the end made it absolutely clear that she could not
  answer the special issues yes even if the evidence established it. State's
  challenge sustained.
- Scott was "both an equivocating and vacillating juror": against the death
  penalty, at one point saying he would answer honestly, then that he would
  answer no if it would cause death. State's challenge sustained.
- Thornton strongly favoured death for this kind of murder, but testified she
  would follow the court's instructions on the law and evidence; her last
  answer was "I don't know anymore". Defense challenge denied.

## What the court decided

Affirmed. No error in sustaining the State's challenges to Hall and Scott, or
in denying the defense challenge to Thornton.

> "The trial judge did not err in overruling the appellant’s challenge for cause to venire person Thornton."

Results checked:

1. Sustaining the State's challenge to Hall was not error.
2. Sustaining the State's challenge to Scott was not error.
3. Denying the defense challenge to Thornton was not error.

## Formalization notes

- Governing date: the offense, 4 April 1981; the voir dire date is not given.
- Claims use the undated rules; `challengeableOn` answers `none` before
  26 August 1991, so the checker marks them stale.
- Hall: `stances := [.neverDeath]`, not vacillating at the end.
- Scott: `stances := [.neverDeath]`, `vacillates := true` (his answers moved
  back and forth). `rulingUpheld` then defers to the trial court.
- Thornton: `stances := [.alwaysDeath]` as the defense read her, and
  `vacillates := true` (she would follow instructions, then "I don't know
  anymore"; the court found her honestly confused). The result rests on the
  block's deference rule. The court said it did not rest on demeanor and held
  that bias against the law was not established as a matter of law from the
  whole voir dire; the block has no stance for "favours death but would follow
  the instructions".
