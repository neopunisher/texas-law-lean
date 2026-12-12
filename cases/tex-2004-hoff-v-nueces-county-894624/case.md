# Hoff v. Nueces County

- Court: Supreme Court of Texas
- Decided: 17 December 2004 (per curiam)
- Docket / cite: 153 S.W.3d 45
- CourtListener cluster: 894624

## Facts (from the opinion)

Sheriff's department employees sued Nueces County in district court under the
federal Fair Labor Standards Act. The county's plea to the jurisdiction was
denied and it took an interlocutory appeal. The court of appeals held that the
county had Eleventh Amendment immunity. The petition for review was filed in
July 2003.

## What the court held

Assuming the appeal was interlocutory, the court had jurisdiction because the
decision conflicted with *San Antonio ISD v. McKinney* (cities and counties have
no Eleventh Amendment immunity). The 2003 amendment redefining conflict did not
govern. A footnote adds that if the judgment below were in substance final, the
interlocutory-appeal requirements of § 22.225 would not apply. Reversed.

> "this Court has jurisdiction because the court of appeals’ decision conflicts or holds differently from a prior decision of this Court"

## Formalization notes

- Block: `TxLaw.Rules.CP.AppellateJurisdiction`.
- Dates are stand-ins: only the July 2003 petition date is given. The suit and the order came earlier; the court of appeals decided in 2003.
- The block does not decide whether two decisions conflict. The `conflict` flag is the court's comparison of the two holdings, described above, so the claims test only what the block computes around it: finality of the appeal, the exception to it, the path by which jurisdiction follows and the version of the standard picked by date.
- `wouldOverrule := true`: the court of appeals gave a county the immunity that *McKinney* said it does not have.
- The block reads the 2003 definition of conflict by the day the action was filed; the court's footnote speaks of the petition date. Both give the old standard here.

Not legal advice.
