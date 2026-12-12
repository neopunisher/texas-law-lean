# Inwood North Homeowners' Ass'n v. Harris

- Court: Supreme Court of Texas
- Docket: C-5283, C-5285
- Decided: 15 July 1987 (736 S.W.2d 632)
- CourtListener cluster: 1621057
- Block: `TxLaw.Rules.PR.HomesteadSize`

Cluster 5244242 is another copy of the same opinion.

## Facts (from the opinion)

A declaration of covenants recorded in December 1980 made annual and special
assessments a charge on each lot of the Inwood North subdivision, secured by a
"continuing Vendor's Lien". The respondents bought lots in 1981-83, under deeds
referring to the assessments, and lived in them as homesteads. Some did not
pay. The trial court gave judgment for the arrears but refused foreclosure; the
court of appeals affirmed.

## What the court held

Reversed. There was no vendor's lien, but there was a contractual lien that ran
with the land and attached before any homestead right:

> "an encumbrance existing against property cannot be affected by the
> subsequent impression of the homestead exception on the land."

Results checked:

1. The assessment lien may be foreclosed against the homestead.
2. Rejected: homestead law precludes foreclosure.

## Formalization notes

- The lien is `.other`: none of § 41.001(b)(1)–(7). The court itself says it is
  not a purchase-money (vendor's) lien.
- `home` is given only so `#rules` can run; no acreage or location is stated and
  none matters.
- Suit date not given; the decision date is the governing date.
- The opinion gives only "December 1980" for the declaration and 1981-83 for
  the purchases. `timing` uses 31 December 1980 for the lien and 1 January 1981
  for the homestead, the closest days consistent with that; only their order
  matters.
- The holding that the covenant runs with the land is property common law that
  no block models.

## Analysis

§ 41.001(a) excepts only "encumbrances properly fixed on homestead property"
and says nothing of a lien fixed before the property was homestead. The court
held that the protection does not reach such a lien: "if the lien attached prior
to the claimed homestead right and the lien is an obligation that would run with
the land, there would be a right to foreclose."

The block at first had no input for when the lien attached and answered
"protected" for this one, so both claims failed. `s41001a` now takes the days
the lien attached and the property became homestead (`Timing`), with the
court's answer recorded as
`CaseLaw.priorEncumbrance_ruling`. The dissent (Mauzy, J.) read the
constitution's list of debts as exclusive, whenever the lien arose.

The checker may mark the claims stale, since § 41.001 has been amended since
1987. The result turns on timing, not on the amended list.
