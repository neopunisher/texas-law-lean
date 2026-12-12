# Bohatch v. Butler & Binion

- Court: Supreme Court of Texas
- Decided: 22 January 1998 (977 S.W.2d 543)
- CourtListener cluster: 1798949
- Block: `TxLaw.Rules.CP.CommonClaims` § 4 (CPRC § 38.001)

## Facts (from the opinion)

Bohatch, a partner in the law firm Butler & Binion, was pushed out after
reporting suspected overbilling. She sued the firm and three partners on 18
October 1991 for breach of fiduciary duty and of the partnership agreement. The
court of appeals rejected the tort claim but rendered judgment for $35,000 in
contract damages plus attorney's fees. The opinion calls the firm and the
partner defendants, collectively, "the firm".

## What the court held

Affirmed, including the fees:

> "because Bohatch’s damages sound in contract, and because she sought
> attorney’s fees at trial under section 38.001(8) of the Texas Civil Practice
> and Remedies Code, we affirm the court of appeals’ award of Bohatch’s
> attorney’s fees."

Results checked:

1. Fees against the individual partner defendants.
2. Fees against the firm, a partnership.

## Formalization notes

- `kind := .contract`, `damages := $35,000`, filed 18 October 1991.
- Presentment is not discussed; 1 September 1991 stands in. The court affirmed
  the award, so § 38.002 is taken as met.

## Analysis

Claim 1 holds. Claim 2 fails: the block, under its assumed answer to
`CaseLaw.oldCorporation` (before September 2021, "individual or corporation"
does not reach a partnership), gives no fees against the firm. The Supreme Court
affirmed an award that ran against a partnership, but the opinion does not
discuss whether a partnership is an "individual or corporation", and nothing in
it shows the point was raised. So this is not a holding against the assumption,
and the individual partners' liability gives the judgment an independent
footing. It is left failing as a real tension to note on that open question.

## Update (2026-12-11)

Claim 2 is now `#disputed`: the former words, "from an individual or
corporation", do not name a partnership, and the opinion does not discuss the
point. `CaseLaw.oldCorporation` now records *Bohatch*.
