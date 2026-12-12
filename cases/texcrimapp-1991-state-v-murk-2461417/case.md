# State v. Murk

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 1347-89
- Decided: 17 April 1991 (815 S.W.2d 556)
- CourtListener cluster: 2461417
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Appellant was convicted of public lewdness on an information. The day of trial,
before it began, the State deleted the intent phrase, leaving no culpable mental
state. He did not object to the amendment; at the end of the State's case he
moved for an instructed verdict because the information alleged no offense. The
Court of Appeals held the information did not charge an offense, so the trial
court lacked jurisdiction, and dismissed it.

## What the court decided

Reversed; the trial court's judgment affirmed. A missing element does not stop
an information from vesting jurisdiction, and the error was waived by failure to
raise it. But Murk "is not an Article 1.14(b)" case, because the defect arose on
the day of trial; waiver rested on Tex. R. App. P. 52(a).

> "an indictment or information does not have to allege every element of an offense to invest the trial court with jurisdiction."

## Formalization notes

- The opinion gives no dates. `presented` is taken as 1988 (after the 1 December
  1985 amendments the court applies, before the 1989 appeal); the trial day is a
  stand-in in mid-1988. Only their order matters.
- `offenseIdentifiable := true`: the information alleged sexual contact by
  touching another's genitals in a public place, which identifies public
  lewdness (Penal Code § 21.07).
- `objected := some trialDay`: the only complaint was the motion during trial.
- Block limit: `forfeited` applies art. 1.14(b) to every defect and cannot say
  that a defect first made on the day of trial falls outside 1.14(b). The second
  claim therefore gets the court's result by a route the court said does not
  apply (it used Rule 52(a)).
- Not modelled: art. 28.10 (amendments).
