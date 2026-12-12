# State v. Johnson

- Court: Court of Criminal Appeals of Texas
- Decided: 8 June 2005 (the opinion's text does not give the reporter citation)
- CourtListener cluster: 1369551
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 44.01(a)(5))

## Facts (from the opinion)

The trial court granted the appellee's motion to suppress evidence. The State
timely filed a notice of appeal. Attached to it was the elected district
attorney's affidavit certifying to the trial court that the appeal was not taken
for delay and that the suppressed evidence was of substantial importance. The
court of appeals dismissed because the certification was not in the notice of
appeal.

## What the court held

Reversed. The statute requires only that the State certify to the trial court.

> "In this case, the State complied with all legal requirements for perfecting its appeal."

Results checked:

1. The State may appeal (listed order, made by the prosecuting attorney, in
   time, certified).
2. Rejected: it may not, because the certification was outside the notice.

## Formalization notes

- The dates of the order and of the notice are not given. 1 March 2004 and
  5 March 2004 stand in; the opinion says the notice was timely.
- `certified` is the day of the affidavit filed with the notice. The block has no
  field for where the certification appears, which is the rule of this case (the
  docstring of `Notice.certified` cites it): the answer turns on there being a
  timely certification to the trial court.
- A signed written order is assumed. Jeopardy had not attached (no jury or plea
  is mentioned, and the appeal was brought as one under (a)(5)).
- Not legal advice.
