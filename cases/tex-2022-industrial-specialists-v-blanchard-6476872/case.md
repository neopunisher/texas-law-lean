# Industrial Specialists, LLC v. Blanchard Refining Co.

- Court: Supreme Court of Texas (plurality in part; the holding on the refusal
  is joined by the concurrence)
- Decided: 10 June 2022
- CourtListener cluster: 6476872
- Block: `TxLaw.Rules.CP.AppellateJurisdiction`

## Facts (from the opinion)

Blanchard sued Industrial Specialists for contractual indemnity after settling
injury claims. Both sides moved for summary judgment; the trial court denied
both without reasons and permitted an appeal under § 51.014(d). In 2019 the
court of appeals refused it in a one-page opinion saying the petition did not
establish each requirement.

## What the court held

Affirmed:

> "the court of appeals did not abuse its discretion by refusing to accept this permissive interlocutory appeal"

It may refuse even when both requirements are met, and

> "rule 47 requires the courts to state only their basic reasons"

The Supreme Court could still review:

> "we may review an interlocutory appeal that a trial court has permitted even when the court of appeals has refused to hear it"

but chose not to.

## Formalization notes

- Governing date: the application in the court of appeals, 2019 (1 June stands
  in; the order permitted to be appealed is put a week earlier). The filing
  date of the suit (1 January 2016) is a placeholder.
- `g_mustStateReason` with `applied` in 2019: § 51.014(g), which requires a
  specific reason, reaches applications filed from 1 September 2023. The Court
  found no duty in the statute then and only Rule 47's "basic reasons".
- The holding that the court of appeals has discretion even when (d) is met has
  no function to fail: `f_mayAccept` returns only "may", and calling it would
  need the two requirements as inputs, which the Court did not decide.
- `finalInCourtOfAppeals` is false here because the order was signed after
  September 2017. The Court reached the same place through *Sabre Travel* and
  § 22.001(a).
- Not modelled: Tex. R. App. P. 47; the Court's own discretion.

Not legal advice.
