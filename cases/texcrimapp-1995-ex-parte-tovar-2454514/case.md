# Ex parte Tovar

- Court: Court of Criminal Appeals of Texas (en banc), No. 72,117
- Decided: 21 June 1995 (901 S.W.2d 484)
- CourtListener cluster: 2454514
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Tovar pleaded guilty to aggravated sexual assault and got forty-five years; no
appeal. He complained for the first time by art. 11.07 application that due
process was violated because the court did not give the deportation
admonishment of art. 26.13(a)(4). He did not allege that this made his plea
involuntary; the habeas judge found the plea voluntary.

## What the court decided

Relief denied: the omission alone is an irregularity, not a question of
constitutional dimension; the applicant must plead and prove that it affected
his decision to plead.

> "This writ application does not present such a question of constitutional dimension; it involves an irregularity in the proceedings in the trial court."

## Formalization notes

- Governing date: the application; not given, 1 January 1995 stands in.
- `ground := .constitutional`, as the applicant pleaded it (due process).
  Entering `statutoryOnly` would put the court's conclusion into the facts.
  `couldHaveAppealed := true`: the omission shows on the plea record.
- The block reaches the result by the forfeiture rule (*Townsend*, 2004), not by
  the court's reason. With `couldHaveAppealed := false` it would say `merits`.
