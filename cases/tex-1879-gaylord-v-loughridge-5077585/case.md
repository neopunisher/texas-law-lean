# Gaylord v. Loughridge

- Court: Supreme Court of Texas
- Decided: 1879 (CourtListener date 1 July 1879)
- CourtListener cluster: 5077585
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. XVI § 50)

## Facts (from the opinion)

E. H. Gaylord borrowed $650 from Loughridge on 2 April 1872 to buy lumber to
complete his dwelling. On 30 August 1872 he alone signed a note for the unpaid
$300, saying it was a lien on the house until paid. The property was community
and was the family homestead. Gaylord died without paying. Loughridge sued the
widow and children. The district court gave judgment for $330.55 and enforced a
lien on the building and lot.

## What the court held

No express lien: the husband alone could not encumber the homestead, "without
the consent of the wife, given as required by statute, to incumber the
homestead". No statutory mechanic's lien either: a lender of money is not one
who furnishes labor or material. Reversed and remanded. The court added that
art. XVI § 50 of 1876 puts the need for consent beyond doubt.

Results checked:

1. The husband's note did not give an improvement lien on the homestead.
2. Rejected: the district court enforced a lien on the building and lot.

## Formalization notes

- Governing date: the note, 30 August 1872.
- **Words that governed:** the Constitution of 1869, art. XII § 15 (forced sale
  of the homestead allowed for "labor and materials expended thereon"), and the
  settled rule that the husband alone could not encumber the homestead. Not the
  current § 50, and not yet the 1876 § 50. For days before 18 April 1876 the
  block asks only for the spouse's consent on a family homestead, which is the
  rule the court applied.
- `writtenContract := true` (the signed note), `familyHomestead := true`,
  `bothSpousesConsented := false` (only E. H. Gaylord signed).
  `newConstruction := true` (to complete the dwelling); it changes nothing before
  1998.
- `excepted` and `debtMaySecureHomestead` date purchase money, taxes and
  improvements from the 1869 Constitution. No claim above uses them.
- Not modelled: the statutory mechanic's lien under the Act of 17 November 1871
  and whether a money lender is within it.
- Not legal advice.
