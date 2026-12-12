# AC Interests, L.P. v. Texas Commission on Environmental Quality

- Court: Supreme Court of Texas
- Docket: 16-0260
- Decided: 23 March 2018
- CourtListener cluster: 4480923
- Block: `TxLaw.Rules.CP.AppellateJurisdiction` (Government Code § 311.034)

The sample text holds only Justice Boyd's dissent. The Court's holdings below
are taken from the dissent's account of the majority and should be checked
against the majority opinion.

## Facts (from the dissent)

The Commission denied AC Interests' claim to emission-reduction credits. Health
and Safety Code § 382.032 lets a person appeal by petition in Travis County:
the petition "must" be filed within 30 days of the decision, and citation "must"
be served within 30 days after filing. AC Interests filed on time and served
citation 58 days after filing.

## What the court decided

The service deadline is directory, so missing it does not end the appeal; the
filing deadline is jurisdictional.

> "The Court holds that subsection (c)’s deadline is merely “directory,” rather
> than “mandatory,” so AC Interests’s failure to meet the deadline does not
> preclude it from pursuing the appeal."

> "The Court agrees that a party who misses subsection (b)’s filing deadline
> “may not appeal,” because that deadline is “jurisdictional”"

Results checked:

1. The 30-day filing deadline is jurisdictional against the Commission.
2. The 30-day service deadline is not.

## Formalization notes

- `dueBeforeSuit`: the filing deadline is met by the filing itself (true);
  service is due after filing (false). Both are on the face of § 382.032.
- `required := true` for both: the statute says "must". The majority's
  "directory, not mandatory" reading of (c) is not an input.
- Ruling date 23 March 2018.
- Not legal advice.
