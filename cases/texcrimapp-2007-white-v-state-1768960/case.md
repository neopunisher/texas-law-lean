# White v. State

- Court: Court of Criminal Appeals of Texas (on petition for discretionary review)
- Decided: 6 June 2007
- CourtListener cluster: 1768960
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16(a))

## Facts (from the opinion)

At the hearing on the defendant's motion for new trial the parties stipulated
that theft charges (theft by check) were pending against two jurors, Jones and
Giddings, when they served. Both said they did not know of the charges then.

## What the court decided

Affirmed. The two were statutorily (absolutely) disqualified, but under art.
44.46 a disqualification found after verdict reverses only on a showing of
significant harm, which was not made; Tex. R. Evid. 606(b) barred the juror
testimony sought.

> "At the hearing on the motion for new trial, appellant and the state stipulated that there were pending theft charges against two of the jurors in this case."

> "Appellant has failed to carry her burden under Article 44.46(2)."

Results checked:

1. A juror with a pending theft-by-check charge was absolutely disqualified.

## Formalization notes

- Governing date: the trial; its date is not given (the court of appeals decided
  in 2005), so 31 December 2004 is used.
- `matters := [misdemeanor theft, charged]`; that the jurors did not know of the
  charge makes no difference in the block.
- The disqualification is the premise of the decision, not the contested point.
  The holding itself (art. 44.46 significant harm and Rule 606(b)) is not
  modelled: the block says so for art. 44.46.
- Theft by check is taken to be misdemeanor theft.
