# Ex parte Elliott

- Court: Court of Criminal Appeals of Texas
- Decided: 24 February 1988 (746 S.W.2d 762)
- CourtListener cluster: 1521026
- Blocks: `TxLaw.Rules.CR.HabeasCorpus`, `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Elliott was convicted of gambling promotion (conduct of 22 November 1981) and
sentenced to seven years. He served part and was released on parole. By
art. 11.07 he claimed the indictment was fundamentally defective: it did not
allege that he received or recorded "a bet or offer to bet".

## What the court held

A parolee remains in custody for the purpose. A fundamentally defective
indictment may be challenged by habeas corpus; this one omitted an essential
element. Writ granted, prosecution dismissed.

> "Initially, we note that if the indictment in the case at bar is fundamentally defective, so as not to charge an offense against the laws of Texas, such indictment may be challenged in a post-conviction writ of habeas corpus."

Teague, J., dissented, relying on *Ex parte Renier* (no confinement).

## Formalization notes

- `inCustody := true`: on parole, which the field's description counts.
  The custody point is therefore tested only as far as that description.
- `ground := .jurisdiction` (fundamentally defective indictment presented before
  art. 1.14(b) applied); `couldHaveAppealed := true`.
- The day the indictment was presented is not stated; the day of the conduct,
  22 November 1981, stands in. Any day before 1 December 1985 gives the same.
- Filing day not stated; 1 January 1987 stands in.

## Analysis

Both claims hold.
