# Butnaru v. Ford Motor Co.

- Court: Supreme Court of Texas
- Decided: 27 June 2002 (on rehearing)
- Docket / cite: 84 S.W.3d 198
- CourtListener cluster: 1579981

## Facts (from the opinion)

The Butnarus agreed to buy a Ford dealership; Ford exercised a right of first
refusal. They sued Ford and obtained a temporary injunction. The court of
appeals held in part that the Motor Vehicle Commission Code does not violate the
open courts provision and dissolved the injunction. The Dallas court of appeals,
in *David McDavid Nissan v. Subaru*, had held that the Code did violate it. The
Butnarus petitioned the Supreme Court.

## What the court held

An order granting or denying a temporary injunction is typically final in the
court of appeals (former § 22.225(b)), but the conflict with *McDavid Nissan*
gave the Supreme Court jurisdiction under § 22.225(c). It reversed the order
dissolving the injunction.

> "because the court of appeals’ decision here conflicts with another court of appeals’ decision, this Court has jurisdiction."

## Formalization notes

- Block: `TxLaw.Rules.CP.AppellateJurisdiction`.
- Dates are stand-ins: the opinion does not give the filing or injunction dates. The suit followed Ford's October 1999 notice and the court of appeals decided in 2000; any dates before 1 September 2003 (filing) and 2017 (order) give the same results.
- The block does not decide whether two decisions conflict. The `conflict` flag is the court's comparison of the two holdings, described above, so the claims test only what the block computes around it: finality of the appeal, the exception to it, the path by which jurisdiction follows and the version of the standard picked by date.
- `wouldOverrule := true`: the two courts gave opposite answers to whether the same Code provision violates the open courts clause.
- Not modelled: exclusive and primary jurisdiction of the Motor Vehicle Board, and the merits of the injunction.

Not legal advice.
