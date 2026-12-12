# Evans v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 16 July 1980 (601 S.W.2d 943)
- CourtListener cluster: 1514997
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Evans was convicted of capital murder for shooting a jewelry store manager during
a robbery. At punishment his counsel stated to the court, on the record, an
"objection to the Court's charge", asking it to submit the third special issue
(provocation) under art. 37.071 because the evidence was sufficient to answer
it. He tendered no written special charge. The request was denied. The State
argued that it did not comply with art. 36.15.

## What the court decided

Reversed. The objection was sufficient under art. 36.14, which does not require
a special requested charge; the provocation issue was raised by the evidence.
The judgment was also reversed for an indictment defect.

> "Appellant's objection to the charge was sufficient to preserve error under Article 36.14, supra."

## Formalization notes

- `means := .dictated`: the objection was spoken into the record at the charge
  conference. `specifiesGround := true`: the quoted words give the ground (the
  evidence before the jury is enough to answer the issue). Specificity was not
  disputed; the State's point was the form.
- `specialRequest := false`: the court treated it as an objection.
- Offense and trial dates are not stated. 1978 stands in; dictated objections
  have preserved error since 1 September 1975 (`preservesOn`).
- Art. 37.071's special issues and the indictment point are not modelled. The
  reversal itself turns on weighing the omission, so only the State's "nothing
  preserved, affirm" result is rejected.

Not legal advice.
