# Zorrilla v. Aypco Construction II, LLC

- Court: Supreme Court of Texas
- Docket: 14-0067
- Decided: 12 June 2015 (469 S.W.3d 143)
- CourtListener cluster: 2808162
- Block: `TxLaw.Rules.CP.ExemplaryDamagesCap`

## Facts (from the opinion)

Aypco and Munoz sued Zorrilla over unpaid invoices for construction work of May
2007. The jury found fraud, with $56,654.15 unpaid, and the judgment included
$250,000 in exemplary damages. Zorrilla did not plead the statutory cap and
first asserted it in her motion for new trial. No cap-lifting conduct was
pleaded or proved.

## What the court decided

The cap is not an affirmative defense; it applies when timely invoked. The
court of appeals' affirmance of the $250,000 was reversed.

> "We therefore reverse the court of appeals’ judgment and render judgment
> capping exemplary damages at $200,000."

Results checked:

1. The cap on these findings is $200,000.
2. The $250,000 award is reduced to $200,000.
3. The court of appeals' result, $250,000 allowed, rejected.

## Formalization notes

- Governing date: the May 2007 invoices (1 May 2007).
- Economic damages $56,654.15; no noneconomic damages are mentioned.
- Fraud is not in the list of § 41.008(c), and the Court says no cap-busting
  conduct was pleaded or proved, so `conduct := none`.
- Whether the cap must be pleaded (the main question) is procedural and not
  modelled.
- This opinion is also the block's recorded ruling
  `CaseLaw.excessVerdictReduced_ruling` for `limited`, so claim 2 is not an
  independent test of that choice. Claims 1 and 3 test (b).

Not legal advice.
