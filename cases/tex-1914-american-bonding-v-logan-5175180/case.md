# American Bonding Co. of Baltimore v. Logan

- Court: Supreme Court of Texas
- Decided: 6 May 1914 (certified question)
- CourtListener cluster: 5175180
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (`debtMaySecureHomestead`)

## Facts (from the opinion)

W. J. Logan, guardian of his daughter Jessie, collected $1,000 for her and never
accounted for it. He died insolvent on 3 May 1908, leaving his wife, Jessie (of
age, unmarried, living with him), a son and an adopted minor daughter on the
family homestead in Dallas. The heirs sold it in December 1909; Jessie received
about $2,100. Sued on the guardian's bond, the surety claimed an offset of what
Jessie had received from her father's estate.

## What the court decided

No offset: the homestead passed to the heirs free of the father's debts, which
were not for purchase money, taxes or improvements, and so did the sale
proceeds.

> "the homestead property passed to the heirs of W. J. Logan free of all claims of his creditors"

Results checked:

1. The father's guardianship debt could not reach the family homestead.
2. Rejected (the surety and the dissenting justice below): the debt could be
   charged against it.

## Formalization notes

- Governing date: the father's death, 3 May 1908.
- The debt is `other` (money of a ward not accounted for): not purchase money,
  taxes or improvements. `family := true`.
- The block asks only whether the debt could reach the family's homestead. That
  the exemption survives the owner's death in favour of an unmarried daughter
  remaining with the family, and follows the proceeds to the heirs, rests on
  art. XVI, § 52 and the probate statutes, which no block models. So the claim
  tests the first step of the court's answer only.

Not legal advice.
