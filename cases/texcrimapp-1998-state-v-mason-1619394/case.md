# State v. Mason

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 1300-97
- Decided: 28 October 1998 (980 S.W.2d 635)
- CourtListener cluster: 1619394
- Block: `TxLaw.Rules.PE.UnlawfulCarryingWeapons`

## Facts (from the opinion)

The indictment alleged that on or about 6 September 1996 Mason possessed a
firearm at a location other than the premises where he lived, having been
finally convicted on 10 July 1991 of a felony, burglary of a motor vehicle.
The trial court quashed the indictment: former § 46.05 (which reached only
felonies involving violence) controlled, because the prior conviction came
before 1 September 1994.

## What the court decided

The court of appeals agreed with the trial court. The Court of Criminal Appeals
reversed: the date of the prior conviction is not an element, so § 46.04
controls, and it reaches every felon who possesses a firearm away from home.

> "This Court concludes the text of § 46.04 proscribes possession of a firearm
> by all felons away from the residences where they live."

Results checked:

1. The facts alleged are a third degree felony under § 46.04(a).
2. Rejected: under former § 46.05 they are no offense under § 46.04.

## Formalization notes

- Governing date: the possession, 6 September 1996.
- The firearm's kind is not stated (`otherFirearm := true`).
- Release dates for the 1991 conviction are not stated and do not matter away
  from home: (a)(1) or (a)(2) applies either way.
- The prior was a felony when committed. At the time of possession burglary of a
  vehicle was a Class A misdemeanor (S.B. 1067, 1993, amending § 30.04, effective
  1 September 1994), so both "at possession" fields are false. This is from the
  statute, not the opinion, which only calls the 1991 conviction a felony.
- Not modelled: the transition clause of S.B. 1067 § 1.18, the point the court
  actually argued over, and former § 46.05.

## Analysis

Both results hold, and `check` marks both stale: §§ 46.02 and 46.04 were amended
after 1996, and neither claim names a day. The point that decides this case is
dated by the scene's own `date`. Section 46.04(f)-(g) was added by H.B. 2730
(2009, § 11.24) for offenses committed on or after 1 September 2009, so for this
possession `offenses04` takes "felony" from § 1.07(a) instead
(`isFelonyBefore2009`): designated a felony, or punishable in a penitentiary,
judged when the prior offense was committed. That is a choice in the block
(`CaseLaw.felonyBefore2009`), and both results rest on it. It agrees with the
court's application of § 46.04(a) to "all felons".

Today's (f)-(g) would give the other answer. Under (g) an offense is not a felony
if, when the firearm is possessed, it is neither designated a felony nor contains
all the elements of one, and burglary of a vehicle was neither in 1996. So the
same indictment, for a possession on or after 1 September 2009, would not state
an offense. This is why the report's `convictedFelon` row is `false`: it takes no
date and reads (f)-(g).
