# Nitcholas v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 25 June 1975
- CourtListener cluster: 2407693
- Block: `TxLaw.Rules.Theft`

## Facts (from the opinion)

The offenses (burglary and theft) occurred on 9 March 1974. The stolen property
was an unused air-conditioning unit; the owner testified he was aware of its
market value and that it was bought for "five hundred eighty-six dollars and
some odd cents". The indictment alleged a value of $586.95. Trial was to the
court.

## What the court held

The theft conviction, a third degree felony under former § 31.03(d)(4)(A)
($200 or more but less than $10,000), is affirmed.

> "sufficient proof that the air conditioner unit was of the value of more than $200 and less than $10,000"

Results checked:

1. Theft of the unit is a third degree felony (1974 text).

## Formalization notes

- Governing date: the offense, 9 March 1974.
- `value := 586_00`: what the testimony proves without the unstated cents.
- Whether purchase price testimony proves fair market value (§ 31.08(a)) is a
  sufficiency question no block computes; value is a fact entered.
- The burglary conviction and the variance in the owner's name are not
  modelled.

## Analysis

The dated rule has no version of § 31.03 before 1 September 2011, so claim 1 is
reported as not covered. The undated rule reads today's text, which makes $586
a class B misdemeanor ($100 or more but less than $750): stale, not a finding.
A dated version of the 1974 ladder is needed to check this result. Not legal
advice.
