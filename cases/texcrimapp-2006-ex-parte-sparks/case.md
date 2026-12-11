# Ex parte Sparks

- Court: Court of Criminal Appeals of Texas
- Docket: AP-75,083
- Decided: 20 September 2006 (206 S.W.3d 680)
- CourtListener cluster: 1400480
- Block: `TxLaw.Rules.PE.DwiGrading`

## Facts (from the opinion)

Sparks committed DWI on 3 May 2003. The indictment alleged it was a felony
because of prior DWI convictions entered 17 August 1979 and 24 June 1997.
Former § 49.09(e), in force at the time of the offense, barred use of the 1979
conviction (no intervening conviction within ten years). Sparks pleaded guilty
to felony DWI (enhanced to second degree by a prior aggravated assault,
§ 12.42(a)(3)) and got eight years.

## What the court decided

Habeas relief granted; the felony judgment is set aside:

> "Even if it were enhanced by the 1997 conviction, the 2003 offense could
> have been no more than a Class A misdemeanor"

and "his DWI offense was not a felony".

Results checked:

1. Not a felony, at most Class A, with both priors as alleged (the court's result).
2. Class A on the one usable prior.
3. The result as indicted and pleaded (felony, third degree before § 12.42),
   which the court set aside.

## Formalization notes

- Governing date: the offense, 3 May 2003.
- The block models today's § 49.09, from which subsection (e) was repealed
  effective 1 September 2005 (Acts 2005, 79th Leg., R.S., ch. 996, § 3). It has
  no remoteness rule, so it counts the 1979 conviction. With both priors as
  facts it gives a third-degree felony; the court, applying the 2003 text,
  says Class A. This is a difference in the text in force, not in reading.
- Claim 2 removes the 1979 conviction by hand (what former (e) did); the block
  then agrees with the court.
- The second-degree punishment via § 12.42(a)(3) is not modelled.

## Analysis

Claim 1 fails and claim 3 holds under the current text: the court applied
former § 49.09(e) (Acts 2001, 77th Leg., ch. 648, § 2), repealed by Acts 2005,
79th Leg., ch. 996, § 3, eff. 1 September 2005. The block has no version of
§ 49.09 before that repeal. A dated rule (`gradeOn`) with a pre-2005 version
that drops remote priors would be needed to reproduce the court's result from
the raw facts. The formalization (both priors are DWI convictions, final) is
as the opinion states them.

## Dated rules (2026-12-11)

The claims now use `PE.DwiGrading.gradeOn` with the offense date, 3 May 2003,
which picks the text of § 49.09 as H.B. 2250 (2001) wrote it (`v2003`; S.B. 45
(2003) changed nothing that matters here), with former (e) and (f). The facts
gained the two priors' dates (`record`): judgments of 17 August 1979 and
24 June 1997. The 1979 offense date and the end of its sentence are not given;
the judgment date stands in for both (the 2001 text measures from the latest
of judgment, discharge, parole and confinement; any of those before 3 May 1993
gives the same result, and the court treated the conviction as unusable).

- Claim 1 (the court's result, Class A) now **holds**: the 1979 conviction is
  more than ten years old with no conviction in the ten years after it, so
  former (e) bars it, leaving one prior, § 49.09(a).
- Claim 2 still holds.
- Claim 3 ("As indicted and pleaded: felony of the third degree") now
  **fails**: the dated rule gives Class A. This is the result the court set
  aside, so the failure agrees with the court; the claim is a `#claim`, not a
  `#rejected`, and would read better as `#rejected`.
- The result rests on one reading: that former (e)(1) "a final conviction
  under Subsection (d)" reaches a 1979 conviction, though (d) speaks only of
  convictions from 1 September 1994. Read literally (`literalD := true`), (e)
  does not bar the 1979 conviction and the offense is third degree
  (`literal_d_matters`, open question `remoteFinalUnderD`). The court's
  result is the first reading.
