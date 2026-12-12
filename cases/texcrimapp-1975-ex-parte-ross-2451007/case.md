# Ex parte Ross

- Court: Court of Criminal Appeals of Texas
- Decided: 16 April 1975 (522 S.W.2d 214)
- CourtListener cluster: 2451007
- Block: `TxLaw.Rules.PE.CulpabilityAndParties` (§ 6.02)

## Facts (from the opinion)

Ross pleaded guilty on 26 September 1974 to driving on a public highway while
under the influence of intoxicating liquor (art. 6701l-1). The complaint made
no allegation about his mental state. On habeas corpus he argued that
§§ 1.03(b) and 6.02 of the new Penal Code required one.

## What the court decided

No culpable mental state is required for that offense; relief on that ground
was denied.

> "We hold that the Legislature by enactment of Sections 1.03(b) and 6.02 of the new Penal Code did not intend to require proof of a culpable mental state in prosecutions under Article 6701"

## Formalization notes

- Governing date: the opinion gives no offense date; 1 September 1974 is a
  stand-in (after the Penal Code took effect, before the plea).
- `offense := .drivingWhileIntoxicated`: the block records this holding under
  that constructor, so the test is a regression check of the block against its
  source. The constructor names the offense, not the answer, but the answer for
  it was taken from this case.
- § 49.11 (1995) did not exist; the block's date condition on chapter 49 does
  not bear on this constructor.
- Not modelled: the other grounds (non-attorney judge, waiver of counsel).
