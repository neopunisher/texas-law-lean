# Anson v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: No. 741-96 (959 S.W.2d 203)
- Decided: 8 October 1997
- CourtListener cluster: 1785330
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16, preservation)

## Facts (from the opinion)

At Anson's trial for aggravated sexual assault of a child, the court did not let
defense counsel question three prospective jurors further at the bench. Counsel
struck all three with peremptory challenges, used all of his peremptories, and
did not request more.

## What the court held

Harm from a prohibited question to an individual juror is judged as for a denied
challenge for cause: the defendant must have exhausted his peremptories, asked
for more, been refused, and identify an objectionable juror who sat (*Janecka*).
Anson asked for none. Affirmed.

> "appellant has suffered no harm from the trial court's refusal to permit questioning"

Result checked: on these steps the complaint is not preserved (no harm).

## Formalization notes

- Governing date: the trial, about 1992 (the court of appeals number is
  14-92-00731-CR); 1 January 1992 stands in. The offense date is not given.
- The error is the refusal of questions, not the denial of a challenge. The
  block computes only the latter's steps (`preserved`), which is the test the
  court said it applies to both.
- `objectionableJurorSat := true` is the most favorable assumption to Anson; the
  opinion does not say. The result does not depend on it, since he asked for no
  more challenges.
- `refusedMore := false`: with no request there was no refusal.
- Art. 35.16's grounds are not tested: the court did not decide whether any of
  the three was challengeable.
