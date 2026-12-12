# Great American Insurance Co. v. North Austin Municipal Utility District No. 1

- Court: Supreme Court of Texas
- Decided: 16 November 1995 (908 S.W.2d 415)
- CourtListener cluster: 2426768
- Block: `TxLaw.Rules.CP.CommonClaims` § 4 (CPRC §§ 38.001, 38.002, 38.006)

## Facts (from the opinion)

Great American issued a performance bond of $397,503.20 to the District for a
contractor's lift-station work. The station's dry well buckled in March 1989.
The District gave the surety notice on 4 April 1989 and later sued. The surety
was held liable on the bond for the contractor's default.

## What the court held

A surety owes no common-law duty of good faith and fair dealing to the bond
obligee and art. 21.21 does not apply to it, but a claim on the bond is a claim
on a written contract, so the District may recover fees under § 38.001 for the
surety's own default. The conditions of § 38.002 were met (footnote 10).

> "MUD has a right to sue on the surety bond issued by Great American and is
> entitled under section 38.001 of the Texas Civil Practice and Remedies Code to
> recover attorneys’ fees"

Results checked:

1. The surety owes the District attorney's fees.

## Formalization notes

- `payer := .corporation`, `kind := .contract`, `damages` = the bond amount.
- `insurerContract := true` (a bond written by an insurer),
  `insuranceStatuteGivesFees := false` (the court held art. 21.21 inapplicable
  to a commercial surety).
- `presented` is the 4 April 1989 notice. The suit's filing date is not given;
  1 January 1990 stands in (any date before September 2021 gives the same
  result for a corporation).
- Not modelled: the limit of fees for the principal's breach to the penal sum,
  and the method of computing a percentage fee.
