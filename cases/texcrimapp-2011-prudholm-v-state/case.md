# Prudholm v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1611-08 · Decided: 16 March 2011
- CourtListener cluster: 2278924
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

A Harris County jury convicted the appellant of sexual assault of a child
(§ 22.011(a)(2)) and found that he had previously been convicted in California of
felony sexual battery (Cal. Penal Code § 243.4(a), a 1996 offense). He received the
automatic life sentence of § 12.42(c)(2). The court of appeals held the California
offense was not "substantially similar" to an offense listed in § 12.42(c)(2)(B).

## What the court said

Affirmed: "sexual battery does not contain elements that are substantially similar to
the elements of aggravated kidnapping or sexual assault", and remanded "for further
punishment proceedings."

Claims: § 12.42(c)(2) life does not apply (CCA); automatic life (trial court, reversed
— should fail).

## Formalization notes

- Offense date not in the opinion (court of appeals decided 2008); 1 January 2006 chosen.
- `c2A := true` (§ 22.011 is listed in (c)(2)(A)); `c2B := false` is the court's holding.
  The block takes (c)(2)(B) as a given fact, so this case tests the block's wiring, not
  the "substantially similar" question.
- The California felony is `other` (§ 12.41(1)). The block then gives § 12.42(b),
  first-degree range; the court did not state the range on remand, so it is not claimed.

## Analysis

All claims are stale: the block has no dated rules and § 12.42 was amended after the governing date (in every case at least by Acts 2025, H.B. 1422 and S.B. 1610, eff. 1 September 2025). The CCA's claim holds; the trial court's (reversed) life sentence fails, as expected, because (c)(2)(B) is not met. Amendments to (c)(2)'s lists since 2006 (e.g. 2007 S.B. 75/H.B. 8, 2011) do not touch § 22.011 or the substantially-similar clause.
