# Elomary v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 26 September 1990
- CourtListener cluster: 2456385
- Block: `TxLaw.Rules.PE.CriminalMischief`

## Facts (from the opinion)

On 17 January 1988, at a car wash in Houston, Elomary drove his Mercedes into
another driver's Jaguar after telling her he would if she did not move,
denting its left quarter panel. An insurance adjuster, qualified to give the
opinion, put the fair market value of the repairs at $518.40. The owner
testified that the actual repair cost could have been less than $200. The jury
was told to acquit unless the pecuniary loss was over $200 and under $750; it
convicted and fined him $400.

## What the court held

The Sixth Court of Appeals held the evidence of loss insufficient and ordered
an acquittal. The CCA reversed: § 28.06 does not require that the property be
repaired, and the adjuster's estimate supports the Class A misdemeanor.

> "the fair market value of the repair work to be done on Katz’ Jaguar was more than $200 but less than $750"

Results checked:

1. A loss of $518.40 from damaging another's car is Class A misdemeanor
   criminal mischief.

## Formalization notes

- Governing date: the collision, 17 January 1988.
- `loss := 518_40`, the adjuster's estimate, the figure the court held the jury
  could accept. Whether that testimony proves the loss (§ 28.06(b), *Sebree*)
  is the point of the appeal and is not computed by any block: the loss is a
  fact entered.
- `act := .damaged`, no consent, intentional or knowing: the elements the jury
  found, not at issue on review.
- No `#rejected` statement: what the court of appeals held (insufficient
  evidence, acquittal) is a ruling on proof, which the block does not compute.
- The block dates only the 2025 changes to § 28.03 (`committed`, not set
  here; none of them bears on these facts), so it reads today's ladder.

## Analysis

Under today's § 28.03(b) a $518.40 loss is Class B ($100 or more but less than
$750); in 1988 the court treated $200 to $750 as Class A. The claim therefore
fails under today's text and is stale, not a finding: the value bands of
§ 28.03(b) have been amended since 1988. A dated version of the pre-1994 ladder
is needed to check it. Not legal advice.
