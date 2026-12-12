# Thompson v. Landry

- Court: Supreme Court of Texas
- Docket: 23-0875
- Decided: 9 May 2025
- CourtListener cluster: 10603731
- Block: `TxLaw.Rules.CN.TaxSaleRedemption`

## Facts (from the opinion)

Taxing authorities sued in February 2004 to foreclose tax liens and took a
default judgment on 9 May 2005. Thompson bought the property at the tax sale in
December 2006; the constable's deed issued on 6 February 2007 and was recorded on
9 February 2007. Landry, who had inherited an interest and lived on the land, was
never the record owner. In 2009 her husband leased the property from Thompson's
husband; the lease in evidence is dated 3 August 2009. Landry sued to set aside
the judgment and sale after the Thompsons sought to evict her in January 2016.

## What the court decided

A former owner's notice of the sale within the limitations and redemption period
defeats a later collateral attack, and a purchaser may raise equitable defenses;
but the date of Landry's notice was not established, so the case was remanded.
The 2009 lease did not show notice within the period because it came after it:

> "outside of the two-year limitations period that began to run on
> February 9, 2007, with the recording of the constable’s deed."

Result checked: 3 August 2009 is outside the two-year period from recording.

## Formalization notes

- Governing date: the day the constable's deed was recorded, 9 February 2007.
- The court's period is the limitations period of Tax Code § 33.54(a), which it
  says is also the redemption period of § 34.21(a) for a homestead. No block used
  here models § 33.54. The claim uses the redemption rule (`aTimely`), which
  counts the same two years from the same filing. It is a narrow test: it checks
  the date arithmetic of the period, not the notice holding.
- Whether the property was Landry's homestead is not decided in the opinion and
  is not put into the facts. The result does not depend on it: the `#rules`
  output shows the 180-day period of § 34.21(e) (`e1Timely`) had also run.
- Not modelled: service by publication, due process, notice, laches and other
  equitable defenses.
