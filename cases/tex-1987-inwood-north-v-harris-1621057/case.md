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
- The holding that the covenant runs with the land is property common law that
  no block models.

## Analysis (both claims fail: a gap in the block)

`s41001a` says a homestead is protected from every encumbrance outside the
§ 41.001(b) list, so it gives the court of appeals' result. The court did not
add an item to the list. It held that the protection does not reach a lien that
had already attached when the property became a homestead: "if the lien
attached prior to the claimed homestead right and the lien is an obligation
that would run with the land, there would be a right to foreclose."

The words of § 41.001(a) today are that a homestead is exempt from seizure for
creditors' claims "except for encumbrances properly fixed on homestead
property". They say nothing about a lien fixed before the property was
homestead; the rule is the older case law the court reaffirmed (*Farmer v.
Simpson* (1851), *Gage v. Neblett* (1882)). The block's `Encumbrance` type and
`s41001a` have no input for when the lien attached, and its "Not modelled" note
does not mention this. So the block answers "protected" for a lien the Supreme
Court lets be foreclosed. The court is not off and the facts are not
mis-stated; the block is incomplete. It was not edited.

The checker may mark the claims stale, since § 41.001 has been amended since
1987. Staleness does not explain the failure: no version of the list contains
assessment liens, and the holding rests on timing, not on the list.
