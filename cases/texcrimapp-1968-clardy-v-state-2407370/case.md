# Clardy v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 11 December 1968
- CourtListener cluster: 2407370
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Clardy was indicted (4 January 1966) for a murder of 26 November 1965, a
capital offense. On 2 May 1966 the State filed written notice that it would not
seek death; the same day he waived a jury, pleaded guilty to the court and got
30 years. He argued the court could not take a plea without a jury in a capital
case.

## What the court decided

Affirmed. Under art. 1.14 of the 1965 Code the death penalty passed out of the
case on the State's notice, and the court could accept the plea and jury waiver.

> "We therefore hold that under the circumstances presented the court was clearly authorized to accept appellant’s plea of guilty after his waiver of a jury trial."

## Formalization notes

- Governing date: the waiver, 2 May 1966. The 1965 Code applied (proceedings
  instituted 4 January 1966).
- `charge := .capitalDeathWaived` is exactly the record: a capital felony with
  the State's notice. It is not recast as an ordinary felony.
- The indictment-reading ground (art. 26.11) is not modelled.

## Finding: both claims fail — suspected block error

`capitalWaivable` returns `false` before 28 August 1967, so the block answers
`.notWaivable`. The court quotes art. 1.14, in force from 1 January 1966: "When
the State makes known to the court in writing in open court that it will not
seek the death penalty in a capital case, the defendant may enter a plea of
guilty before the court and waive trial by jury as provided in Article 1.13,
and in such case under no circumstances may the death penalty be imposed." The
statute and the holding agree against the block, so the claims are left failing.
The window should open on 1 January 1966 (28 August 1967 is the date of the
art. 1.15 amendment).

## Block review (later)

The analysis above describes the block before this review. Fixed. `capitalWaivable` now opens on 1 January 1966, and before 28 August 1967 a death-waived capital waiver must go with a plea of guilty (art. 1.14 as quoted above: "may enter a plea of guilty before the court"). Both claims hold.
