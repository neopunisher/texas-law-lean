# Higgins v. Bordages

- Court: Supreme Court of Texas
- Decided: 8 April 1895; rehearing refused 29 June 1895
- CourtListener cluster: 4176903
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. XVI § 50)

## Facts (from the opinion)

The City of Beaumont's ordinance required abutting owners to build sidewalks;
if an owner failed to, the city built the walk and claimed a lien on the lot.
William and Mary Higgins, husband and wife, lived on the lot as their
homestead. They did not build the walk after notice; the city built it for $20,
sued in district court to foreclose the lien, took a default judgment and had
the lot sold to Bordages for $35. Bordages then sued in trespass to try title.
He won in the district court and the Court of Civil Appeals.

## What the court held

The sidewalk charge could not be enforced against the homestead. It was not a
debt for purchase money, not work and material contracted for in writing with
the wife's consent, and not "taxes due thereon". With no lien the district court
had no jurisdiction of a $20 demand, the judgment was void and the sale passed
no title. *Lufkin v. City of Galveston* was overruled. Reversed and rendered for
the Higginses. The court said the charge "was not a tax, general or special,
within the meaning of article 16, section 50, of the Constitution".

Results checked:

1. A sidewalk assessment is not a debt for which the homestead may be sold.
2. The city's work did not give an improvement lien: no written contract, no
   consent of the wife.
3. Rejected: the courts below, following *Lufkin*, treated the charge as an
   enforceable lien.

## Formalization notes

- Governing date: the day the lien was claimed. The opinion does not give it;
  1 January 1893 stands in. Any day from 18 April 1876 to the decision gives the
  same answers.
- Words in force: art. XVI § 50 of 1876, which the opinion quotes. The current
  section has been amended many times; the block takes a `Day` for the changes.
- `family := true`: husband and wife occupying the lot.
- `DebtKind.specialAssessment`: the fact is that the charge is a city's charge
  for building a sidewalk. That such a charge is not "taxes" is the rule the
  block states for this kind (citing *City of Wichita Falls v. Williams*, 1930),
  and it is the point this court decided.
- `Improvement`: the city built the walk itself after the owners failed to, so
  there was no written contract and no consent. `newConstruction := true`; it
  changes nothing before 1998.
- Not modelled: the district court's lack of jurisdiction over a $20 demand
  without a lien, and collateral attack on the void judgment.
- Not legal advice.
