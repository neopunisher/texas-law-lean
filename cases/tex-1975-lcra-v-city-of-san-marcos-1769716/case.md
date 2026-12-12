# Lower Colorado River Authority v. City of San Marcos

- Court: Supreme Court of Texas
- Docket: B-4663
- Decided: 7 May 1975 (523 S.W.2d 641), substituted opinion
- CourtListener cluster: 1769716
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (`ordinanceValid`)

## Facts (from the opinion)

San Marcos is a home rule city whose charter authorizes the council to regulate
the rates of every public utility in the city. LCRA, a conservation district,
sold electricity at retail there. Section 8 of the LCRA Act says the LCRA board
"shall establish and collect rates" sufficient to pay expenses and bonds,
reserves the State's power to regulate the rates, and pledges that the State
will not use it to impair bondholders. The Act says nothing about city
regulation. San Marcos adopted a rate ordinance in December 1972 (held void for
lack of notice to LCRA, a point not appealed). LCRA argued the Act withdrew the
city's power over its rates.

## What the court decided

The Act does not limit the city's power, apart from the bondholder proviso; the
city may regulate LCRA's rates. (The judgment was also modified on an open
meetings point about LCRA's 1973 rate increase.)

> "There is no essential conflict or inconsistency in the scheme of regulation provided by the Lower Colorado River Authority Act."

Results checked:

1. A San Marcos ordinance regulating LCRA's rates is not inconsistent with the
   general law.
2. Rejected (the trial court): the city has no jurisdiction over LCRA's rates.

## Formalization notes

- Governing date: the ordinance, 19 December 1972.
- The fields are read from the texts: `statuteOnSameSubject := true` (§ 8 sets
  who establishes rates), `expresslyPreempted := false` (§ 8 does not mention
  cities), `cannotObeyBoth := false` (the city can prescribe rates that also
  meet § 8's sufficiency proviso, and LCRA can charge them).
- This is a thin test. The last field is close to the point the court decided
  ("no essential conflict"), so what the claim really checks is that the block
  does not treat a statute on the same subject as preemption by itself.
  Compare *French v. State* (cluster 1571832): the same field values, the
  opposite result, which the block cannot express.
- The open meetings holding (notice under former art. 6252-17 and no
  retroactive ratification) is not tested: `GV.OpenMeetingsNotice` computes the
  notice periods of today's §§ 551.041-.045, not the sufficiency of a notice's
  subject or the effect of ratification.

Not legal advice.
