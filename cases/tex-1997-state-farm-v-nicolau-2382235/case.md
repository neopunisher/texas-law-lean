# State Farm Lloyds v. Nicolau

- Court: Supreme Court of Texas
- Docket: 94-0287 (951 S.W.2d 444)
- Decided: 9 July 1997 (rehearing overruled 2 October 1997)
- CourtListener cluster: 2382235
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. V § 6)

## Facts (from the opinion)

State Farm denied the Nicolaus' claim for foundation damage, relying on an
engineering firm's view that a plumbing leak had not caused it. A jury found bad
faith and malice; the court of appeals upheld both. In the Supreme Court State
Farm argued there was no evidence to support the findings.

## What the court decided

Some evidence supported bad faith; none supported malice or unconscionability.
The Court reviewed the no-evidence points and declined to reweigh conflicting
evidence, as the dissent would have.

> "the Constitution allocates that task to the jury and prohibits us from
> reweighing the evidence"

Results checked:

1. The Supreme Court may review State Farm's no-evidence points.
2. It may not reweigh the evidence.
3. The course of reweighing it is rejected.

## Formalization notes

- Governing date: the decision.
- `noEvidencePoint := .legalSufficiency`: State Farm's points were that there was
  no evidence. Reweighing is `.factualSufficiency`.
- This is a narrow test of the scope of review. The bad faith standard, the 1987
  definition of malice (§ 41.001) and the DTPA holding are not computed by this
  block.

Not legal advice.
