# Coleman v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 16 March 1983
- CourtListener cluster: 1519819
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

Coleman was arrested in Houston on 5 November 1975 and taken to Grimes County. In
the sheriff's office a magistrate gave him the Miranda warning; he asked for a
lawyer. The magistrate said he could not get one at that hour (12:25 a.m.) and
would honor the request later. Everyone but the sheriff then left, and the sheriff
questioned him about sixteen burglaries. After several hours Coleman offered
statements on four if the others would not be filed; the sheriff agreed. After
another warning he signed four written confessions, one of them to the burglary
tried here (about 6:00 a.m.). No counsel was provided and nothing shows that he
reopened the talk or waived counsel. Punishment: life under Penal Code
§ 12.42(d).

## What the court decided

Reversed and remanded. Reviewing the point as unassigned error, the court applied
Edwards v. Arizona (1981) to the 1975 questioning: after a request for counsel
the sheriff could not initiate interrogation.

> "was obtained in violation of his constitutional rights and should not have
> been admitted in evidence at his trial."

Results checked:

1. Questioning after the request for counsel violated the invocation.
2. The confession is inadmissible on that ground alone.
3. Rejected: the trial court's admission of it.

## Formalization notes

- Date: the statement, taken as 6 November 1975 (arrest on the 5th, questioning
  from about 1:00 a.m.).
- `custody`: under arrest, in the sheriff's office. `warnings`: from a magistrate.
  `answeredAfterWarnings`: he went on to confess after the second warning; the
  court holds this cannot waive the invoked right, which is what `.invocation`
  computes.
- The face of the written statement is not described; `writing` keeps the
  defaults (warnings and waiver shown) apart from the signature.
- The sheriff's agreement not to file other burglaries is in the facts
  (`promise := .specificLeniency`). On it the block also bars the statement as
  `involuntary`, a ground the court did not reach. The block has no input for who
  proposed the bargain (here the accused), which the user may want to verify
  against the case law on solicited promises. The claims on the court's ground
  use `noAgreement`.
- The life sentence under § 12.42(d) was not at issue and is not checked.

Not legal advice.
