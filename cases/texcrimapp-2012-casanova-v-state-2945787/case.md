# Casanova v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1521-11
- Decided: 21 November 2012
- CourtListener cluster: 2945787
- Blocks: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14),
  `TxLaw.Rules.CR.JuryChargeAndPunishment` (arts. 36.14, 36.19)

## Facts (from the opinion)

Casanova was tried for possession of less than one gram of cocaine, a state
jail felony. His wife, Esther Garza, the State's principal witness, had already
been indicted for, and pleaded guilty to, possession of the same cocaine. The
charge had no accomplice-witness instruction and he did not object. The trial
court also did not read the charge aloud; it told the jury to have the
presiding juror read it in the jury room. There was evidence independent of
Garza, and evidence the other way. The court of appeals found both errors
egregiously harmful and reversed.

## What the court held

Garza was an accomplice as a matter of law and the omission was error, but
without an objection only egregious harm reverses, and neither error caused it.
Judgment of the court of appeals reversed.

> "She was therefore an accomplice as a matter of law, and it was error for the trial court to fail to submit an accomplice-witness instruction to the jury."

## Formalization notes

- `chargedSameOrLesser := true`: Garza was indicted for possessing the
  identical cocaine.
- `complaint := none`: no objection.
- `accompliceHarm true true`: there was other evidence and a basis to
  disbelieve it (the appellant's own evidence), so the court had to weigh it.
  The rules give no degree, and the weighing that decided the case is not
  computed. No claim states the degree the court found.
- Trial date: not stated; 2009 stands in. No result turns on it.
- Not reading the charge aloud (arts. 36.14, 36.16) is not modelled. The claim
  about it only checks that the rules do not reverse it automatically.

Not legal advice.

The same opinion is also in the sample as cluster 2945788, formalized in
`cases/texcrimapp-2012-casanova-v-state-2945788/`.
