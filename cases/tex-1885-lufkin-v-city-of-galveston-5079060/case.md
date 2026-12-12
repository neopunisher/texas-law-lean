# Lufkin v. City of Galveston

- Court: Supreme Court of Texas
- Decided: 3 March 1885
- CourtListener cluster: 5079060
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. XI § 5, `taxWithinCap`)

## Facts (from the opinion)

For the municipal year beginning 1 March 1884 the Galveston city council levied
99 cents on the $100 of property for general purposes and 7 cents on the $100 as
an emergency fund. Galveston had more than ten thousand inhabitants and was
chartered by special act; its charter of 1876 permitted a levy of $1.50 on the
$100. A taxpayer argued that the 99-cent levy rested on an unconstitutional
grant, because art. VIII § 9 (amended 1883) held city levies to 25 cents, and
that the 7-cent levy exceeded the charter.

## What the court decided

Art. XI § 5, which allows such cities to tax up to 2.5 per cent, is an exception
to the general limit of art. VIII § 9. Both taxes were lawful and the judgment
for the city was affirmed.

> "the levy and collection of that tax was legal and proper"

Results checked:

1. The 99-cent general levy was lawful.
2. Both levies, 99 and 7 cents, were lawful.

## Formalization notes

- Governing date: 1 March 1884, the start of the municipal year of the levy.
- The amounts are stated per $100 of property, so `perHundred` is $100 and the
  levies are 99 and 7 cents. No total property value is needed.
- `taxWithinCap` compares a year's tax with 2.5 per cent. The words of the cap
  quoted in the opinion are the words the block quotes today.
- `City.inhabitants := 10001` is a stand-in; the opinion says only that the city
  has more than ten thousand. It decides nothing here.
- `#rules` is given the city alone. `taxWithinCap` takes bare amounts, and
  `#rules` would feed those to unrelated functions of numbers.

## Limits of this test

This is a narrow test. The point actually fought over, whether art. VIII § 9
(25 cents) displaces art. XI § 5 for larger cities, is not computed by any
block; the claims check only that the levies fall under the § 5 ceiling the
court applied, which 1.06 per cent does by a wide margin. The charter limit and
the charter's authority for the emergency fund are not modelled either.
