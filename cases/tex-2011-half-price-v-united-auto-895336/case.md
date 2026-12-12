# 1/2 Price Checks Cashed v. United Automobile Insurance Co.

- Court: Supreme Court of Texas
- Decided: 24 June 2011
- Docket / cite: 344 S.W.3d 378
- CourtListener cluster: 895336

## Facts (from the opinion)

A check casher sued the drawer of a dishonored $1,288.64 check in justice court
and recovered attorney's fees; the drawer appealed de novo to the county court at
law, which again awarded fees. The court of appeals reversed the fee award,
following its own 2005 decision that such a claim is statutory and not on a
contract. Other courts of appeals had held it contractual.

## What the court held

The Supreme Court generally lacks jurisdiction over a suit appealed from a county
court (§ 22.225(b)(1)), but several exceptions apply, including a conflict
between courts of appeals, and the courts of appeals conflicted on fees under
§ 38.001(8). It reversed and remanded.

> "the courts of appeals have reached conflicting decisions on the issue"

## Formalization notes

- Block: `TxLaw.Rules.CP.AppellateJurisdiction`.
- Dates are stand-ins: the opinion does not give them; the court of appeals decided around 2010.
- The block does not decide whether two decisions conflict. The `conflict` flag is the court's comparison of the two holdings, described above, so the claims test only what the block computes around it: finality of the appeal, the exception to it, the path by which jurisdiction follows and the version of the standard picked by date.
- The case also turns on the construction of statutes (§ 3.414 and § 38.001(8)), so `statuteConstruction := true`. The block treats that alone as an exception to county-court finality; the court named only conflict. `countyRoute` drops the flag to test the route the court described.
- Not modelled: whether the holder's claim is on a contract (the merits).

Not legal advice.
