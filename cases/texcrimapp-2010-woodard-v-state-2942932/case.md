# Woodard v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0130-10
- Decided: 6 October 2010
- CourtListener cluster: 2942932
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (arts. 36.19, 37.09)

## Facts (from the opinion)

Indicted for murder. The charge also submitted conspiracy to commit aggravated
robbery, which was not indicted, and Woodard was convicted of it. His counsel
helped prepare the charge. The State objected to an instruction the defense had
requested, on finding him guilty of the conspiracy if in doubt between the two
offenses; the defense argued for it and it stayed. The defense then said it had
no objection. The court of appeals found egregious harm and reversed.

## What the court decided

The conspiracy is not a lesser included offense of the murder charged. But
Woodard bore some responsibility for its submission and may not complain of it
first on appeal. Reversed and remanded.

> "Under these circumstances, we decide that appellant may not be heard to complain for the first time on appeal that the trial court erred to instruct the jury on the unindicted conspiracy to commit aggravated robbery offense."

## Formalization notes

- Elements: the two offenses as statutes and the indictment state them; the
  conspiracy requires an agreement and an overt act that the murder allegation
  does not.
- `defendantAskedForIt := true`: taken from the record (the defense requested,
  and defended, the instruction on convicting of the conspiracy). The court
  itself calls the conduct "somewhere between" a waiver and an express request.
  With the field read as an express request only (`false`), the rules give
  `none` and do not reach the holding.
- The court also said that without that participation the unobjected submission
  of an unindicted offense, followed by conviction of it, would meet the
  egregious-harm standard. The rules give `none` there too: the block has no
  field for conviction of an offense that was neither indicted nor included.
  That statement did not decide the case and is not claimed.
- Trial: verdict 30 January 2008.

Not legal advice.
