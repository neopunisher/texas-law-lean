# Fakeye v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 27 June 2007
- CourtListener cluster: 1754070
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Fakeye pleaded guilty to organized criminal activity (underlying offense:
fraudulent use or possession of identifying information); a jury assessed five
years and a fine. It is undisputed that the trial court did not give the art.
26.13(a)(4) deportation admonishment. The record supported an inference that he
was not a United States citizen (he had gone to school in Nigeria, testified he
came from another country, and filed a motion in limine about his immigration
status). Nothing showed that he knew the deportation consequences.

## What the court held

The court of appeals held the omission harmful and reversed. The CCA affirmed:
the whole record could be used to infer that he was not a citizen, a silent
record supports the inference that he did not know the consequences, and
abatement for a hearing is not available.

> "a silent record supports the inference that the defendant was unaware of the
> consequences."

Results checked:

1. The omitted deportation admonishment is reversible error on these facts.
2. The conviction is not upheld.

## Formalization notes

- Governing date of the plea: not stated (the court of appeals decided in 2006;
  he lived in Nigeria as late as 2001). 1 June 2004 stands in; any date from 14
  June 1985 on gives the same result.
- `citizenship := .notCitizen` and `didNotKnow := true` are the inferences the
  court upheld from the record. `removableAnyway := false`: the opinion reports
  nothing that made him removable apart from this plea.
- The block reverses on those two facts alone. The court also named the strength
  of the evidence of guilt as a useful inquiry; the block has no field for it.
- Rule 44.4 abatement is not modelled.
