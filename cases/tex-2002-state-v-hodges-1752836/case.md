# State v. Hodges

- Court: Supreme Court of Texas
- Docket: not stated in the text read
- Decided: 21 August 2002
- CourtListener cluster: 1752836
- Block: `TxLaw.Rules.CP.AppellateJurisdiction`

## Facts (from the opinion)

A county court at law judge, nominated in the Democratic primary after voting
in the Republican one, sued to stop a declaration of ineligibility under
Election Code § 162.015. After a non-jury trial the district court held the
statute unconstitutional as applied to him and permanently enjoined the county
party from declaring him ineligible. The State and others appealed directly.

## What the court held

The court has direct appeal jurisdiction; on the merits it reversed and held
the judge ineligible.

> "Accordingly, we have direct appeal jurisdiction to consider the constitutionality of section 162.015 as applied to Judge Hodges."

## Formalization notes

- Governing date: the 2002 judgment.
- Both inputs are features of the judgment: a permanent injunction, granted on
  the ground that a state statute is unconstitutional (as applied).
- "Extended jurisdiction" over the statutory construction point is not
  modelled.
- The report marks the claim *stale*: §§ 22.001 and 22.225 were amended in 2003
  and 2017, and `c_directAppeal` takes no `Day`, so the checker cannot see that
  the rule it computes is unaffected. It holds under today's text.

Not legal advice.
