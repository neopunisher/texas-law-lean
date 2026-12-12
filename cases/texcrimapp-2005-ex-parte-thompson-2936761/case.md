# Ex parte Thompson

- Court: Court of Criminal Appeals of Texas
- Docket: AP-75,248
- Decided: 28 September 2005
- CourtListener cluster: 2936761
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

Thompson was serving a sentence for a second degree burglary committed on 10
October 2002. He had a previous first degree burglary conviction for a burglary
of a habitation with intent to commit theft committed on 7 November 1987. The
Department of Criminal Justice held the prior made him ineligible for mandatory
supervision.

## What the court held

The 1987 offense was a first degree felony when committed, but under the law at
the time of the holding offense a habitation burglary with intent to commit
theft was not one, so the prior did not bar mandatory supervision.

> "only those burglaries of a habitation which involved the intent to commit
> (or actual commission of) some felony other than theft were classified as
> first degree felonies."

Results checked:

1. The 1987 conduct: first degree on 7 November 1987.
2. The same conduct on 10 October 2002: second degree.
3. Rejected: that the conduct counts as first degree as of the holding offense.

## Formalization notes

- Two governing dates: 7 November 1987 (the prior) and 10 October 2002 (the
  holding offense, whose law decides eligibility).
- Entry without consent is taken from the conviction; the opinion gives no
  other facts of the 1987 burglary. `armed` and `injuredOrTried` are false (the
  court: not punished under former (d)(2) or (3)).
- The holding offense's own facts are not stated, so it is not formalized.
- Not modelled: Gov't Code § 508.149 (mandatory supervision) and the choice of
  which version of § 30.02 it refers to. The test is of the two degrees.
- Cluster 2936760 is Presiding Judge Keller's concurrence in this case.

Not legal advice.
