# Rojas v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 39635
- Decided: 8 June 1966, rehearing denied 22 June 1966 (404 S.W.2d 30)
- CourtListener cluster: 1717180
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.07 § 2(a)).
  `PleasAndWaivers` was looked at and dropped: the admonishment is not at issue.

## Facts (from the opinion)

Rojas pleaded guilty to felony driving while intoxicated before a jury (trial
3 February 1966). The jury was instructed to find him guilty and discharged,
and the judge assessed five months under the two-stage procedure of art. 37.07.
He had not waived a jury on punishment and objected.

## What the court held

Reversed: art. 37.07's procedure does not apply to a plea of guilty, and art.
26.14 required a jury to assess punishment.

> "Article 37.07, supra, by its terms applies to pleas of not guilty alone."

Results checked:

1. The two-stage procedure did not apply to this trial.
2. Rejected (trial court and dissent): it did.

## Formalization notes

- Art. 26.14, the ground for who assesses punishment on a guilty plea, is not
  modelled by any block. So only the scope of art. 37.07 is tested.
- `juryAssesses` is not claimed. It reads art. 37.07 § 2(b), which belongs to
  the two-stage trial that does not apply here; run on this case with no written
  election it would say the judge assesses, contrary to art. 26.14. It has no
  input for a guilty plea.
- `bifurcated` reads today's § 2(a); the 1965 text also required a plea of not
  guilty, as the opinion quotes it.
- Both claims are reported stale: they hold under today's text of art. 37.07,
  which has been amended since 1966, and `bifurcated` takes no day.
- Not legal advice.

## Update: block revised

Art. 26.14 is now modelled (`s2614`) and claimed. The note above that it is not modelled no longer applies.
