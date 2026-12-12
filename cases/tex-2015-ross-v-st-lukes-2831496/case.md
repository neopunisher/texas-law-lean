# Ross v. St. Luke's Episcopal Hospital

- Court: Supreme Court of Texas (462 S.W.3d 496)
- Decided: 1 May 2015
- CourtListener cluster: 2831496
- Blocks: `TxLaw.Rules.CP.CommonClaims`, `TxLaw.Rules.CP.AppellateJurisdiction`

## Facts (from the opinion)

Ross accompanied a friend who was visiting a patient. Leaving through the
lobby, near the exit doors, she slipped and fell where the floor was being
cleaned and buffed. She sued the hospital and its maintenance contractor on a
premises theory. The hospital moved to dismiss because she had served no
expert report; the trial court granted the motion and the court of appeals
affirmed. That court's reading of *Williams* conflicted with *Good Shepherd v.
Twilley* (Texarkana 2013).

## What the court held

Reversed. The Court had jurisdiction because of the conflict:

> "That being so, we have jurisdiction"

Going through the seven considerations, it answered each "no":

> "Under this record Ross’s claim is based on safety standards that have no substantive relationship"

to health care, so it was not a health care liability claim and no report was
required.

## Formalization notes

- Governing date: the order of dismissal, date not stated (1 October 2012
  stands in; filing 1 June 2011, before *Williams* was decided, as the opinion
  says).
- All seven `SafetyFacts` are false: nothing shows the cleaning was to protect
  patients or that patients would be there; she was a visitor, neither seeking
  nor giving care; no professional safety standard, medical instrument or
  agency requirement is shown. With none true, the open question of how many
  suffice (`CaseLaw.rossWeight`) does not matter.
- `defendant := .healthCareProvider`: the hospital. The contractor is not a
  party to the appeal.
- This case is also the source of the block's `SafetyFacts`, so the test checks
  the block against its own authority.

## Disputed: § 51.014(a)(10)

The Court wrote that (a)(10) permits an appeal from an order granting a motion
to dismiss for failure to file an expert report. The text of (a)(10) reaches
an order that "grants relief sought by a motion under Section 74.351(l)", and
(l) is the challenge to the adequacy of a report. A motion to dismiss for want
of any report is made under (b); (a)(9) reaches only its denial. The block
therefore gives no subdivision for this order. Caveats: the opinion does not
say which subsection the motion invoked, nor whether a severance had made the
order final (which would give an appeal without (a)). If the order was
instead interlocutory and no part of (a) reached it, the court of appeals
lacked jurisdiction, so the point is not idle; the opinion does not address it.

The jurisdiction claims are reported stale because the dates are carried in the
facts. Not legal advice.
