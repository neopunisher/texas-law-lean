# Safeway Stores, Inc. v. Certainteed Corp.

- Court: Supreme Court of Texas
- Docket: C-3838
- Decided: 7 May 1986; rehearing denied 18 June 1986 (710 S.W.2d 544)
- CourtListener cluster: 2432072
- Block: `TxLaw.Rules.BC.SalesDepositAndLimitations`

## Facts (from the opinion)

Safeway contracted for a warehouse; the roof, using Certainteed's "Dual 80"
material advertised as "bondable up to 20 years", was completed in 1970. Leaks
appeared in 1977. Safeway sued Certainteed for breach of express and implied
warranties in 1979 (the concurrence says 1980). The trial court instructed a
verdict on limitations; the court of appeals affirmed.

## What the court decided

An implied warranty cannot explicitly extend to future performance, so the
implied warranty claim is barred. Whether the express warranty explicitly
extends to future performance is a fact issue; reversed and remanded on it.

> "We hold that Safeway's implied warranty claim is barred by Tex. Bus. & Com.
> Code Ann. § 2.725"

Results checked:

1. The implied warranty claim is barred (accrual on delivery, four years).
2. Rejected (Safeway): it did not accrue until the leaks were discovered.
3. The express warranty claim turns on the fact question: timely if the
   warranty explicitly extends to future performance, barred if not.

## Formalization notes

- Governing date: the suit, 1979. Months are `year * 12 + (month - 1)`.
- Delivery is taken as December 1970 and filing as January 1979, the pair most
  favourable to Safeway; the claim is still 97 months after delivery.
- `explicitFuturePerformance := false` for the implied warranty is the court's
  legal holding that an implied warranty is never explicit; the block takes it
  as an input. What the block computes is the accrual date and the four years.
- Express warranty: both values of the open fact are run. Discovery is taken
  as March 1977 (concurrence; the majority says 1977), with
  `discoveryMustAwait := true` in the explicit case.
- No term of the agreement about the period is mentioned.

Not legal advice.
