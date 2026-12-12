# Texas Department of Transportation v. A.P.I. Pipe and Supply, L.L.C.

- Court: Supreme Court of Texas
- Decided: 5 April 2013
- Docket / cite: 397 S.W.3d 162; No. 10-1020
- CourtListener cluster: 2828796

## Facts (from the opinion)

In 2005 TxDOT began a drainage project and API, relying on a 2004 judgment nunc
pro tunc, sued for inverse condemnation. TxDOT and the City of Edinburg filed a
(second) plea to the jurisdiction; the trial court denied it and the court of
appeals affirmed, treating API as a good-faith purchaser.

## What the court held

The Supreme Court had jurisdiction over the interlocutory appeal under
§ 22.225(c) because the court of appeals' use of the good-faith purchaser
doctrine was inconsistent with *Wall v. Lubbock* (Tex. Civ. App. 1908, writ
ref'd). On the merits the 2004 judgment was void, so API had no property
interest.

> "We have jurisdiction over this interlocutory appeal under Texas Government Code section 22.225(c)"

## Formalization notes

- Block: `TxLaw.Rules.CP.AppellateJurisdiction`.
- The suit was filed in or after 2005; the order and filing days are stand-ins (the court of appeals decided in 2010).
- The block does not decide whether two decisions conflict. The `conflict` flag is the court's comparison of the two holdings, described above, so the claims test only what the block computes around it: finality of the appeal, the exception to it, the path by which jurisdiction follows and the version of the standard picked by date.
- `inconsistent := true`: the footnote calls the decisions inconsistent.
- TxDOT is the movant in the formalized order; the City (also a governmental unit) gives the same result.
- Not modelled: the validity of the nunc pro tunc judgment and the takings claim.

Not legal advice.
