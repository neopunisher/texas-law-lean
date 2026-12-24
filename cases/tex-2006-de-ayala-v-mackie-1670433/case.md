# De Ayala v. Mackie

- Court: Supreme Court of Texas
- Citation: 193 S.W.3d 575
- Decided: 9 June 2006 (substituted on rehearing for the opinion of 21 April
  2006)
- CourtListener cluster: 1670433
- Block: `TxLaw.Rules.CP.AppellateJurisdiction` (CPRC § 51.014(a)(2), (d))

## Facts (from the opinion)

An ancillary probate proceeding was opened in Webb County in August 2000 (the
suit is given as filed 3 August 2000). A daughter of the testator, Ayala, moved
to dismiss it for want of subject-matter jurisdiction or, alternatively, to
remove the executor. The trial court (the "probate court") denied the motion
and she took an interlocutory appeal. The court of appeals held the order
appealable as concluding a phase of the probate proceeding.

## What the court decided

The order was interlocutory and no statute allowed the appeal; in particular
§ 51.014(a)(2), on motions to vacate orders appointing receivers or trustees,
does not reach a refusal to remove an executor. In a footnote, the permissive
appeal of § 51.014(d) was unavailable because of the filing date. Judgment
reversed and appeal dismissed.

> "That avenue is unavailable to the parties in this case, however, as this
> suit was filed August 3, 2000, and the statute applies only to suits filed on
> or after the statute's September 1, 2001 effective date."

Results checked:

1. The refusal to remove the executor was not appealable by right.
2. No permissive appeal under § 51.014(d) was available, the suit having been
   filed before 1 September 2001.

## Formalization notes

- The day the order was signed is not stated; 1 June 2002 is a stand-in (the
  court of appeals reported its decision in 131 S.W.3d 3).
- The opinion does not say what kind of court the probate court was. For result
  1 any court listed in (a) gives the same answer. For result 2 the court's
  reason is the filing date alone, so it must hold whatever the trial court
  was; it is tested with a district court, the court to which the 2001 text
  gives the permissive appeal. With `county` or `countyAtLaw` the block would
  also answer "no", but only because county courts were added in 2005.
- For result 2 everything else (d) asked for is assumed in the parties' favour:
  written permission, agreement, a controlling question and a material advance.
- The motion's jurisdictional branch is not claimed: the holding on it rests on
  the probate finality rule, which no block computes.
- Not legal advice.

## Finding: result 2 fails (suspected block error)

`d_mayBePermitted` answers `true` for a suit filed 3 August 2000. For actions
filed before 1 September 2011 the block tests
`date 2001 9 1 ≤ p.signed`, the day the order was signed. According to the
court, the 2001 act that added (d) (Act of May 17, 2001, 77th Leg., R.S.,
ch. 1389, § 3) applies only to suits filed on or after 1 September 2001. The
test should read `p.actionFiled`. The text of ch. 1389 is not in
`data/raw/session-laws/`, so the effective-date clause is taken from the
opinion's statement of it. The block also dates the 2005 addition of county
courts by the signing day; that was not checked.

## Block change since the analysis above (December 2026)

`d_mayBePermitted` now tests the day the action was filed against 1 September
2001, and dates the addition of county courts by H.B. 1294, § 3(b) (orders
signed from 18 June 2005). Both results are proved; the suspected error
described above is fixed.
