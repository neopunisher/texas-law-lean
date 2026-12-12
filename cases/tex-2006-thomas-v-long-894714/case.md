# Thomas v. Long

- Court: Supreme Court of Texas
- Docket: not stated in the opinion text
- Decided: 21 April 2006
- CourtListener cluster: 894714
- Block: `TxLaw.Rules.CP.AppellateJurisdiction`

## Facts (from the opinion)

Long, a jailer, sued Sheriff Thomas in November 2001 to enforce a civil service
commission's reinstatement order. Thomas moved for summary judgment, arguing
among other things that the court lacked subject matter jurisdiction over those
claims (exclusive jurisdiction of the commission; unexhausted remedies). On 4
March 2002 the court granted Long a declaratory judgment on the merits without
expressly ruling on the jurisdictional point. Thomas appealed. The court of
appeals dismissed: no order granted or denied a plea to the jurisdiction, and
§ 51.014(a) does not reach a denied summary judgment. Courts of appeals were in
conflict on that.

## What the court held

Jurisdiction for conflict. A governmental unit's jurisdictional challenge is
appealable under (a)(8) whatever its vehicle; ruling on the merits implicitly
denied it. The commission had exclusive jurisdiction over reinstatement.

> "The Legislature provided for an interlocutory appeal when a trial court denies a governmental unit’s challenge to subject matter jurisdiction, irrespective of the procedural vehicle used."

## Formalization notes

- Governing date: the orders of 4 March 2002.
- `outcome := .denied` is the court's holding that ruling on the merits denied
  the challenge. The block does not compute implicit denial, so that part is an
  input, not a test. What is tested: that a summary judgment motion raising
  exclusive jurisdiction is a plea within (a)(8).
- A sheriff sued about the office's employee is `officialCapacity`.
- `wouldOverrule := true`: the courts of appeals had reached opposite results.

Not legal advice.
