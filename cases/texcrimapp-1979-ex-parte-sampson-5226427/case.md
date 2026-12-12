# Ex parte Sampson

- Court: Court of Criminal Appeals of Texas
- Decided: 16 May 1979
- CourtListener cluster: 5226427
- Block: `TxLaw.Rules.Theft`

## Facts (from the opinion)

Indicted for theft of property worth over $20 and under $200, with two prior
felony theft convictions alleged (also pleaded as habitual-offender paragraphs
under § 12.42(d)). He pleaded guilty. The court found him guilty and found only
one prior conviction true, and assessed eighteen years.

## What the court held

Relief granted; judgment reformed to a misdemeanor and remanded for
punishment:

> "Without finding true both prior convictions, no felony convicted could
> result."

> "Thus, the record before us supports only a judgment of a Class A misdemeanor
> with a finding of one prior felony conviction."

It also said the indictment, with two priors, "properly alleged a third-degree
felony" (former § 31.03(d)(4)(C): under $200 with two or more prior theft
convictions).

## Formalization notes

- Value: over $20 and under $200; $150 is used, and $50 checked too.
- `priorTheftConvictions := 1`, the number found true.
- Governing date: the offense, not stated; 1 January 1977 is assumed. The theft
  block has no dated rule before 2011, so the claims read today's text.
- Punishment of a Class A misdemeanor with a prior felony (§ 12.43(a), 90 days
  to one year) is not modelled.

## Analysis

The misdemeanor result holds under today's text. The two exact grades do not,
and both are stale, not findings: in 1977 theft of $20 to $200 was Class A and
two prior theft convictions made theft under $200 a third degree felony; today
$100 to $750 is Class B (and under $100 with one prior is Class B), and two
priors make a state jail felony (§ 31.03(e)(2), (e)(4)(D), as amended since).
