# Southwestern Bell Telephone, L.P. v. Harris County Toll Road Authority

- Court: Supreme Court of Texas
- Decided: 3 April 2009 (282 S.W.3d 59)
- CourtListener cluster: 1496482
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. I § 17, `compensableHarm`)

## Facts (from the opinion)

Southwestern Bell kept underground telephone lines in a public right-of-way in
Harris County under Utilities Code § 181.082. Building the Westpark Tollway from
2001, the county and its toll road authority required the company to move them.
It did, and billed the county, which refused to pay. The company sued for
inverse condemnation under art. I §§ 17 and 19 and for reimbursement under
Transportation Code § 251.102.

## What the court decided

No taking. The court said the intentional-act and public-use elements were
present, but the company's interest in the right-of-way was a permissive one,
held subject to moving its lines at its own expense when the public needed the
road.

> "We conclude that whatever interest SBC has, that interest did not include the right to require the county to pay for relocation of its facilities."

Results checked:

1. The forced relocation is not a compensable taking.

## Formalization notes

- Governing date: construction began in 2001 (1 July 2001 stands in). The words
  of § 17 that decide this were the same then.
- `knewActWasCausingHarm := true`, `forPublicUse := true`: "the first and third
  elements are present here".
- No consent: the company moved because it was required to, and demanded
  payment. No contract: the lines were there under a statutory license, not an
  agreement. The harm was not one the community in general suffers.
- `claimantsPropertyHarmed := false`: the company's permissive interest gave no
  right to be paid for relocating.
- The immunity and § 251.102 holdings are not modelled. Not legal advice.

## Analysis

The claim holds. § 17 protects the claimant's property ("No person's property
shall be taken, damaged, or destroyed"), and `Harm.claimantsPropertyHarmed`
states whether the claimant held a right that the act took or damaged. The same
element decided other cases that are not formalized here (*Porretto*, 2014: mere
assertions of title; *Hearts Bluff*, 2012: no property right in a federal
permit).
