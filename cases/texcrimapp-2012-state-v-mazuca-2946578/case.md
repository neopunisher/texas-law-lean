# State v. Mazuca

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1035-11 (375 S.W.3d 294)
- Decided: 23 May 2012
- CourtListener cluster: 2946578
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.23)

## Facts (from the opinion)

On 11 December 2008 El Paso officers, on a detail assigned to look for traffic
violators, stopped a car in which Mazuca was a passenger, for tail lights that
they said showed white. The trial court found that the lights showed red and
did not believe the officer's testimony to the contrary; the State no longer
contested that the stop was unlawful. An officer asked Mazuca for
identification, which he produced, ran a warrant check, and found outstanding
arrest warrants. Within minutes of the stop the officer found ecstasy in
Mazuca's pocket. The record showed no purpose other than enforcing the traffic
laws.

## What the court decided

The trial court suppressed the ecstasy and the Eighth Court of Appeals
affirmed. The CCA reversed. When a valid arrest warrant comes to light between
an illegal stop and the seizure, attenuation turns chiefly on the purpose and
flagrancy of the misconduct, and here there was neither.

> "Applying the appropriate analysis today, we hold that the trial court should
> have denied that motion."

Results checked:

1. The ecstasy is not excluded under art. 38.23.
2. Rejected: it is excluded (trial court and court of appeals).
3. Without the intervening warrant it would ordinarily be suppressed (the
   opinion's summary of the rule).

## Formalization notes

- Governing date: the day the evidence was obtained, 11 December 2008.
- One `Evidence` item: the ecstasy, tainted by the stop. `act := .stop` with no
  ground (`sawTrafficViolation := false`, on the trial court's finding; no
  warrant, consent or specific facts).
- `interveningEvent := true`: the outstanding arrest warrants.
- `flagrantMisconduct := false`: a judgment. The CCA drew it from undisputed
  record facts (the traffic detail, no sign the officers hoped to find a
  warrant, identification asked for and not demanded); the trial court had
  concluded that flagrancy favoured suppression, without findings. The block
  takes this as an input and does not weigh it. With `true` it excludes.
- `taintBroken` in the block cites this case as its authority, so the check is
  that the block reproduces its own source on its facts, not an independent test.
- Temporal proximity, which the court weighed lightly, is not a field.
