# Town of Shady Shores v. Swanson

- Court: Supreme Court of Texas (590 S.W.3d 544)
- Decided: 13 December 2019
- CourtListener cluster: 4687178
- Block: `TxLaw.Rules.CP.AppellateJurisdiction`

## Facts (from the opinion)

The Town's council voted on 27 February 2014 to fire its town secretary,
Swanson, who sued. The Town moved for summary judgment (traditional and
no-evidence) asserting immunity; the orders denying it were signed on 21
October 2015, and the Town appealed under § 51.014(a)(8). The court of appeals
held, among other things, that the Open Meetings Act waives immunity for
declaratory relief, against *City of New Braunfels v. Carowest* (Austin 2017).

## What the court held

The appeal was proper:

> "Accordingly, the Town properly took an interlocutory appeal from the orders denying its assertion of immunity."

Former § 22.225 governed an order signed before September 2017, and

> "In light of that conflict, we have jurisdiction over the Town’s petition."

On the merits: a no-evidence motion may be used to challenge jurisdiction, and
the Act does not waive immunity for declaratory relief. Reversed in part.

## Formalization notes

- Governing date: the orders, 21 October 2015. The filing date (1 June 2014)
  stands in; the firing was in February 2014.
- `conflict.inconsistent := true`: the two courts of appeals gave opposite
  answers on the same waiver question.
- The block has a worked example taken from this case.
- Not formalized: the waiver holding. `waivesImmunity` takes as inputs whether
  the Act says immunity is waived and whether it can be read to keep it, which
  is the question decided, so a claim would only repeat the court. Not
  modelled: no-evidence motions on jurisdiction.

The jurisdiction claims are reported stale because the dates are carried in the
facts. Not legal advice.
