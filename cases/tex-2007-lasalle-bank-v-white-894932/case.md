# LaSalle Bank National Ass'n v. White

- Court: Supreme Court of Texas (per curiam)
- Citation: 246 S.W.3d 616
- Decided: 21 December 2007
- CourtListener cluster: 894932
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty`

## Facts (from the opinion)

White took a $260,000 home-equity loan secured by 10.147 acres of her
53.722-acre homestead, land designated for agricultural use. At closing the
lender paid $185,010.51 to retire a valid purchase-money lien and $9,410.96
for a property-tax lien, and $57,518.50 went to White. She defaulted. The
trial court quieted title free of any lien; the court of appeals affirmed,
refusing equitable subrogation.

## What the court decided

The agricultural designation and the violation were not disputed, and the bank
did not challenge forfeiture of the cash-out part. The bank is equitably
subrogated to the liens it paid off. Affirmed in part, reversed in part.

> "does not preclude the lender’s recovery of the refinance portion"

Results checked:

1. The loan was secured by agricultural homestead, contrary to § 50(a)(6)(I).
2. The home-equity lien is invalid.
3. The purchase-money and tax liens paid off could reach the homestead.
4. LaSalle is subrogated for $194,421.47.
5. The court of appeals' refusal of subrogation is rejected.

## Formalization notes

- Governing date: the loan closing, not dated in the opinion. It was after 1
  January 1998 and the loan was in a trust under an agreement of 1 June 1999;
  1 January 1999 stands in. (a)(6)(I) applied throughout.
- Fair market value is not stated and the block requires it. $400,000 is
  assumed so that the loan-to-value limit is met; claim 1 tests only for the
  agricultural defect.
- No cure: none is mentioned.
- Family or single adult is not stated; taken as a single adult.
- `recoverableBySubrogation` returns the sum it is given, so claim 4 checks
  little beyond the absence of any forfeiture offset. Claim 3 is what makes the
  two amounts eligible.
- The block's own example uses facts like these.

Not legal advice.
