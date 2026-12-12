# Lincoln v. Bennett

- Court: Supreme Court of Texas
- Decided: 12 November 1941 (138 Tex. 56)
- CourtListener cluster: 5082016
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (`disclaimerBinds`,
  `debtMaySecureHomestead`)

## Facts (from the opinion)

The Lincolns had occupied a lot on Harwood Street in Dallas as their home since
1907. In May 1922 they gave a deed of trust on it for a $7,000 note and filed a
designation of homestead naming a Lindsley Avenue property that they never
occupied. In 1927 Bennett, at Lincoln's request, took up and extended the note
with a new deed of trust of 31 May 1927. The debt was not for purchase money,
taxes or improvements. The jury found Bennett's attorney did not know the
Harwood Street lot was their homestead.

## What the court decided

The courts below foreclosed the lien. The Supreme Court reversed on that point:
with the family openly in possession, the designation did not defeat the
homestead protection, and Mrs. Lincoln could contest the lien.

> "The possession and occupancy of the property on Harwood Street by Lincoln and his wife was open, certain, and unambiguous"

Results checked:

1. The homestead designation does not bind the owners.
2. No lien for this renewal may stand against the homestead.
3. Rejected (both courts below): the designation lets the lien be foreclosed.

## Formalization notes

- Governing date: the deed of trust in suit, 31 May 1927.
- `inActualUse := true`; `designatesOtherProperty := true`;
  `lenderKnew := false` (jury finding).
- The debt is a renewal and extension, `refinanceOfLien`; the note it renewed
  was itself not for any excepted purpose, so it is also checked as `other`.
- Before 1995 courts allowed renewal of a *valid* lien; the block dates
  `refinanceOfLien` from 1995. The difference does not arise here, since the
  1922 lien was not valid.
- The opinion assumed without deciding that the husband was estopped and rested
  on the wife's homestead right, then denied the lien altogether.

Not legal advice.
