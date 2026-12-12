# Bowen v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1607-10
- Decided: 20 June 2012
- CourtListener cluster: 2946495
- Block: `TxLaw.Rules.PE.TheftOfServiceAndMisapplication` (§ 32.45(c))

## Facts (from the opinion)

Bowen was co-trustee (appointed 2004) of a family trust holding $620,065. When
her mother died she paid the whole balance to herself, though half belonged to
her late brother's three children. The indictment named only one of them, Dana
White, as owner, and alleged $200,000 or more. White's share was one sixth,
about $103,344. No lesser offense was charged. The jury convicted of the first
degree felony.

## What the court decided

The court of appeals held the evidence insufficient for $200,000 or more and,
bound by *Collier*, acquitted. The Court of Criminal Appeals overruled
*Collier*, reversed, and ordered the conviction reformed to the second degree.

> "The value of the property misapplied was approximately $103,344, which supports a felony conviction in the second degree."

Results checked:

1. $103,344 misapplied is a second degree felony.
2. It does not support the first degree felony charged.

## Formalization notes

- Date of the offense: not given; 1 January 2005 stands in (after the 2004
  appointment, before the trial). The text then in force, quoted in the court's
  footnote 8, made (c)(6) second degree at $100,000 to under $200,000.
- `victimAge := none`: no finding that White was elderly.
## Analysis of the failing claim

The first claim is left failing. The block has only today's bands, under which
$103,344 is third degree ($30,000 to under $150,000). The court applied the
text then in force, under which it is second degree. Neither the court nor the
formalization is off: the block lacks a dated rule for the § 32.45(c) bands as
they stood before H.B. 1396 (2015). The claim is in substance stale, but the
report counts it as a failure because `results/section-amendments.csv` had no
row for the 2015 change to § 32.45 when this was checked.

## Other notes

- Not modelled: the reformation of a judgment (the point of the case) and
  whose property it was (§ 32.45(b)).
- Cluster 2946496 is the same opinion without the dissent; not formalized again.
