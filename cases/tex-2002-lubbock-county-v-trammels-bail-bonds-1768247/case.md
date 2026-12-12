# Lubbock County v. Trammel's Bail Bonds

- Court: Supreme Court of Texas
- Decided: 20 June 2002 (80 S.W.3d 580)
- CourtListener cluster: 1768247
- Block: `TxLaw.Rules.CP.CivilLimitations` (Civ. Prac. & Rem. Code § 16.003(a))

## Facts (from the opinion)

From 1985 Lubbock County charged bail bond providers ten dollars per bond; it
stopped in June 1992. Trammel's presented a claim on 17 June 1993 and sued on
11 August 1993. Gomez and Allstate intervened on 11 March 1994 and presented
their claims only in August 1997.

## What the court decided

§ 16.003(a) (taking of personal property) applies, and a claim accrues when
each charge is paid, not when the commissioners court rejects the claim.

> "limitations bars Gomez’s and Allstate’s claims for payments made before March 11, 1992"

Claims for charges paid from 11 March 1992 were left for trial. The court of
appeals had held accrual waited for presentment and rejection; reversed on that.

Results checked (Gomez and Allstate, joined 11 March 1994):

1. Two-year period for the taking of personal property.
2. A charge paid 10 March 1992 is barred.
3. A charge paid 11 March 1992 is not barred.

## Governing date

The accrual day at the boundary, 11 March 1992.

## Formalization notes

- Action: `takingOrDetaining`.
- Accrual at payment is the court's holding and is the block's input; what is
  tested is the period and the boundary day counted back from joinder. The two
  payment days are chosen to sit on each side of the court's line.
- The 1 January 1991 payment in the rejected result stands for any earlier
  charge the court of appeals had left open.
- Trammel's: the court rendered judgment for charges paid in the two years
  before 17 June 1993 (presentment), not before 11 August 1993 (suit), because
  the County did not appeal the trial court's judgment for Trammel's. Under
  § 16.003(a) alone, charges paid before 11 August 1991 would be barred. That
  rests on waiver, so no claim is made for it.

## Analysis

All claims hold under today's text and are marked stale for the 2005 amendment
to § 16.003, which does not change the period for taking personal property.
