# City of Dallas v. Jennings

- Court: Supreme Court of Texas
- Decided: 25 June 2004 (142 S.W.3d 310)
- CourtListener cluster: 894541
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. I § 17, `compensableHarm`)

## Facts (from the opinion)

In 1993 the City of Dallas's water utilities department dislodged a clogged
sewer main. The dislodged material caused another backup and raw sewage flooded
James and Charlotte Jennings's home. The Jenningses sued for nuisance and an
unconstitutional taking. They did not allege negligence. Nothing showed that
the City knew, when it unclogged the line, that any flooding would occur, and
the record showed that unclogging backups does not ordinarily flood homes.

## What the court decided

No intentional taking. A government that physically damages property to confer a
public benefit may be liable under art. I § 17 only if it knows that a specific
act is causing identifiable harm, or that the specific damage is substantially
certain to result. Intending the act alone (the Jenningses' reading) is not
enough. The court of appeals, which had reversed the City's summary judgment, was
reversed.

> "there is no evidence that the City knew, when it unclogged the sewer line, that any flooding damage would occur."

Results checked:

1. The flood is not a compensable taking.
2. Rejected: an intentional unclogging that in fact floods a home is enough.

## Formalization notes

- Governing date: the flood, 1993 (month and day not stated; 1 July 1993
  stands in). Art. I § 17's words on compensation were the same then.
- `knewActWasCausingHarm` and `knewDamageSubstantiallyCertain` are `false`: the
  summary-judgment record held no evidence of either. This is the factual state
  of the record, not the court's legal conclusion; the legal question was
  whether knowledge is needed at all.
- `forPublicUse := true` is assumed in the City's disfavour (maintaining the
  sewer serves the public), so that the result turns on knowledge alone. The
  court also said accidental damage confers no public benefit.
- The nuisance and governmental-immunity holdings are not modelled beyond the
  takings question they depend on. Not legal advice.
