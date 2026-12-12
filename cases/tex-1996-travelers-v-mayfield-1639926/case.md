# Travelers Indemnity Co. of Connecticut v. Mayfield

- Court: Supreme Court of Texas
- Decided: 8 July 1996 (923 S.W.2d 590)
- CourtListener cluster: 1639926
- Block: `TxLaw.Rules.CP.CommonClaims` § 4 (CPRC §§ 38.001, 38.006)

## Facts (from the opinion)

In a workers' compensation judicial-review suit, the trial court appointed
counsel for the claimant, Reed, and ordered the carrier, Travelers, to pay that
counsel's fees monthly while the suit was pending.

## What the court held

Mandamus: the order was an abuse of discretion. Fees come only from a statute or
a contract; none applied, and Reed could not rely on the compensation policy
because § 38.001 "does not apply to insurance contracts subject to article 21.21
of the Texas Insurance Code."

> "We conclude that placing this burden on Travelers constituted an abuse of
> discretion."

Results checked:

1. Travelers owes no fees on the interim order.
2. Section 38.006 takes Travelers' compensation policy out of chapter 38.

## Formalization notes

- Claim 1: the suit is statutory judicial review (`kind := .other`), not yet won.
- Claim 2: the court's second ground, on a claim on the policy. No listed
  statute gives Reed fees, so `insuranceStatuteGivesFees := false`.
- Filing and presentment dates are not given; stand-ins are used and do not
  affect the results.

## Analysis

Claim 1 holds. Claim 2 is recorded as disputed. The block reads § 38.006 as
*Grapevine Excavation v. Maryland Lloyds*, 35 S.W.3d 1 (Tex. 2000), did: chapter
38 is shut out only when fees are available under another statute. The plain
words of § 38.006 ("This chapter does not apply to a contract issued by an
insurer that is subject to ... Article 21.21") support the 1996 sentence, and
*Grapevine* itself says so; it kept the narrower reading on precedent. The
disagreement is between two Supreme Court opinions, not a block error. If the
field is read as "the listed article has a fee provision at all" (art. 21.21
§ 16 does), the block would agree with *Mayfield*; its docstring ("Fees are
available under one of those insurance provisions") does not say which reading
is meant.

## Update (2026-12-11)

The docstrings of `insurerException` and `insuranceStatuteGivesFees` now say that
"available" means the insurer is liable to this claimant for fees under another
statutory scheme (*Grapevine*'s holding), not that a listed provision has a fee
clause.
