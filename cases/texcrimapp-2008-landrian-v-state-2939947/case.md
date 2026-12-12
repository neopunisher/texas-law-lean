# Landrian v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1561-07
- Decided: 8 October 2008
- CourtListener cluster: 2939947
- Block: `TxLaw.Rules.PE.AssaultGrading`

## Facts (from the opinion)

At a company party on 19 December 2003 Landrian threw a beer bottle; glass hit
Luis Brizuela in the left eye, and the eye was later removed. The charge let the
jury convict of aggravated assault for knowingly or intentionally causing bodily
injury using a deadly weapon (the bottle), or for recklessly causing serious
bodily injury. The jury returned a general verdict and also found that the
bottle was used as a deadly weapon. Self-defense was disputed.

## What the court held

The jury did not have to agree on which aggravating factor applied. The gravamen
is causing bodily injury; serious injury and deadly weapon only aggravate it.

> "Normally, the offense of aggravated assault, regardless of which aggravating
> factor is used, is a second-degree felony."

Results checked:

1. Each charged theory alone is second degree aggravated assault.
2. Recklessness is enough for the bodily injury under either factor.
3. Bodily-injury assault with neither factor is Class A, not aggravated.

## Formalization notes

- Governing date: the offense, 19 December 2003.
- The loss of an eye is `protractedLossOrImpairment` (loss of the function of an
  organ). The court did not decide seriousness; it was for the jury.
- `capableAsUsed` comes from the jury's deadly-weapon finding.
- Not modelled: jury unanimity, which is the ruling itself. These claims test
  only the statutory premise it rests on. The block cannot say whether the two
  theories are one offense or two.
- Self-defense is not formalized; the jury rejected it and it was not before
  the court.
- Not an independent test: `AssaultGrading` cites *Landrian* for these readings
  and has a worked example on its facts.

Not legal advice.
