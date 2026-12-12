# Presidio Independent School District v. Scott

- Court: Supreme Court of Texas
- Decided: 23 April 2010
- CourtListener cluster: 895219
- Block: `TxLaw.Rules.CP.AppellateJurisdiction`

## Facts (from the opinion)

The Commissioner of Education reversed a school board's termination of a
teacher. Presidio ISD appealed to a Travis County district court, the teacher
agreeing to that venue. The Commissioner, a party to the appeal, filed a plea to
the jurisdiction: without his consent the court could not hear the case
(Education Code § 21.307; Government Code § 311.034). The trial court denied
the plea. A divided court of appeals reversed on rehearing, one justice
dissenting.

## What the court decided

The Supreme Court had jurisdiction over the interlocutory appeal because of the
dissent. On the merits the Commissioner's consent is not required under
§ 21.307(a)(2); the court did not reach whether it would be a jurisdictional
prerequisite.

> "We have jurisdiction over this interlocutory appeal because there is a
> dissent in the court of appeals."

Results checked:

1. The denial of the Commissioner's plea was appealable by right
   (§ 51.014(a)(8), which the court cites).
2. The Supreme Court had jurisdiction: the court of appeals' judgment was not
   final, there being a dissent (former § 22.225(c)).

## Formalization notes

- The dates of the trial court's order and of the filing of the appeal are not in
  the opinion. Stand-ins: action filed 1 June 2006, order signed 1 June 2007
  (both before the court of appeals' decision and before 1 September 2017, so the
  former §§ 22.001 and 22.225 govern). Any dates from 2005 to 2008 give the same
  results.
- The Commissioner is a state official moving for the agency: `.stateOrAgency`.
  The motion argued that a condition of suit (consent to venue) was missed:
  `missed`, a statutory requirement to be met by the filing. Whether it really
  is one was not decided, and no claim here says so; the block's (a)(8) test
  reads it that way for appealability (`CaseLaw.venueAsPrerequisite`).
- `statuteConstruction := true`: the case turns on § 21.307. It does not by
  itself save jurisdiction over an interlocutory appeal under former § 22.225(b)(3).
- Not modelled: the construction of Education Code § 21.307 (the merits).
- Not legal advice.
