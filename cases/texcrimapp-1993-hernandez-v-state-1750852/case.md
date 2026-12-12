# Hernandez v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 853-88; 861 S.W.2d 908
- Decided: 23 June 1993
- CourtListener cluster: 1750852
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

Indicted for sexual assault alleged to have been committed on or about
8 February 1985: intentionally and knowingly causing the penetration of the
vagina of the complainant, "a person younger than seventeen years of age and
not his spouse". No lack of consent was alleged. Appellant offered evidence of
the complainant's prior sexual relations to raise the promiscuity defense of
former § 22.011(d)(1); the trial court excluded it and refused the charge.

## What the court held

Affirmed the court of appeals, which had reversed the conviction: the defense
belongs to the (a)(2) method of prosecution, which does not involve consent, so
it may be raised whether or not consent was contested.

> "appellant was entitled to raise the statutory defense regardless of whether
> consent was contested."

Results checked:

1. On 8 February 1985 the promiscuity defense is open to a defendant who does
   not put consent in issue (and equally to one who does).

## Formalization notes

- Governing date: the offense, 8 February 1985.
- `victimAge := 14`. The opinion gives no exact age; the question granted speaks
  of a child "aged fourteen to seventeen years" and the offense requires under
  17, so 14, 15 and 16 give the same result.
- `childPromiscuous := true` is the appellant's proffer taken as true, which is
  what entitlement to a defensive instruction assumes. The court did not decide
  whether the evidence showed promiscuity.
- `monthsActorOlder := 48` records that appellant was an adult more than three
  years older; his age is not stated, and the claim does not read it.
- The block's dated offense rule (`offense22011On`) returns `none` before
  1 September 1991, so the offense as a whole is not claimed. The claim uses the
  block's `promiscuityOn`, the dated defense by itself. The court's remark that
  the State could still have charged lack of consent under (a)(1) cannot be
  checked on this date for the same reason.
- What the test can see: `promiscuityOn` takes no account of `consented`. The
  block's comment cites this case for that, so the test confirms the block
  carries the holding; it is not an independent derivation.
