# Commissioners' Court of Madison County v. Wallace

- Court: Supreme Court of Texas
- Decided: 20 March 1929
- CourtListener cluster: 4193406
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (`obligationValid`)

## Facts (from the opinion)

On 10 August 1925 the Commissioners' Court of Madison County contracted with
A. O. and M. W. Harper for an abstract and maps of land with delinquent taxes.
The Harpers were to get $7,500 in warrants at six per cent, "paid from the
total of the first collections of delinquent taxes, penalty, and interest" due
in 24 months, and 25% of all other delinquent taxes collected. Art. 7335, R.S.
1925, allowed payment for such an abstract out of the taxes to be collected,
contingent on their collection. No tax or sinking fund was provided. Taxpayers
sued to enjoin the contract. The Court of Civil Appeals held it void (art. XI,
§ 7: no debt without a tax and sinking fund).

## What the court decided

No "debt" was created, because payment was to come only out of taxes actually
collected; the contract was valid except the interest on the warrants, which
the statute did not authorize. Reversed; the trial court's dissolution of the
injunction affirmed.

> "no “debt” is incurred here necessitating that “provision” be made"

Results checked:

1. The obligation to pay the Harpers out of collections is valid without a tax
   or sinking fund.
2. Rejected (the Court of Civil Appeals): the contract is void for want of
   provision for interest and sinking fund.

## Formalization notes

- Governing date: the contract, 10 August 1925.
- `principal := 7500_00` (the warrants; the 25% share has no fixed sum).
- `payableFromCurrentRevenue := false`. The field means "to be paid out of
  current revenues of the year or a fund then in hand". The payment was out of
  delinquent taxes of 1885-1925 if and when collected: neither this year's
  revenue nor money in hand when the contract was made.
- `payableOnlyFromCollections := true`: "no payment is to be made except out of
  the taxes actually collected".
- `interestProvided := false`, `yearlySinkingFund := 0`: none was provided.
- The court applied art. XI, § 7 (counties and cities); the "no debt ...
  unless" words are the same as § 5 (cities).
- Not tested: the statutory holding on interest and the diversion of
  constitutional funds.

## Analysis

Both claims hold. Art. XI, § 7 reads: "no debt for any purpose shall ever be
incurred in any manner by any city or county unless provision is made, at the
time of creating the same, for levying and collecting a sufficient tax". The
text turns on whether there is a "debt"; an obligation under which nothing is
owed unless the money is collected is read as none, and
`Obligation.payableOnlyFromCollections` states it.

Not legal advice.
