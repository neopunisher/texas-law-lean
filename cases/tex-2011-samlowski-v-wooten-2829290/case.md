# Samlowski v. Wooten

- Court: Supreme Court of Texas (plurality; judgment of the Court)
- Docket: 08-0667
- Decided: 25 February 2011
- CourtListener cluster: 2829290
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 1, CPRC § 74.351(b), (c))

## Facts (from the opinion)

Wooten was treated by Dr. Samlowski, who performed two surgeries. She sued him
for medical negligence and served Dr. Patman's report 105 days later. The
report discussed the standard of care and where the care fell short, and said
the failures proximately caused later complications; she conceded at oral
argument that it was deficient. Samlowski promptly challenged it on causation
and, after the deadline, moved to dismiss. The trial court dismissed without
granting the extension she asked for. The court of appeals held that denying
the extension was an abuse of discretion.

## What the court decided

The judgment of remand was affirmed as modified, with no majority reasoning.
The plurality found no abuse of discretion on this record but remanded in the
interest of justice.

> "This dismissal requirement is subject to the trial court’s discretion to
> grant one thirty-day extension for the claimant to cure a timely served but
> deficient report."

Results checked:

1. The report was timely.
2. With a timely but deficient report, the case is one where an extension is
   available: dismissal is neither barred nor the only course.

## Formalization notes

- No dates are given but the 105 days. 3 January 2005 is a stand-in filing date;
  the objection is put 10 days after service ("promptly").
- `explainsCausation := false` is the conceded deficiency.
- The block's `extensionAvailable` means the court may grant the extension or
  dismiss. It has no rule for abuse of discretion, so whether the refusal here
  was one, and the remand in the interest of justice, are not tested.
- Cluster 2829288 is Justice Wainwright's separate opinion in the same case.

Not legal advice.
