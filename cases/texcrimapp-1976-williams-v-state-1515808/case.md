# Williams v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 31 March 1976 (535 S.W.2d 352)
- CourtListener cluster: 1515808
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

On or about 25 May 1974 in Tarrant County, Williams, who needed money, put a
small black pistol in his pocket, went to an establishment, pulled the pistol
out, pointed it at the complainant and told her to give him money. She gave it
to him and he left. She testified that she was in fear of imminent bodily injury
or death. There is no evidence that she received any bodily injury. Williams
made a full judicial confession.

## What the court held

The charge wrongly let the jury convict on causing bodily injury, a theory the
indictment did not allege, but with no objection, no evidence of any injury and
a full confession it was not reversible error. Affirmed. In reaching that the
court applied §§ 29.02 and 29.03 to the facts:

> "the evidence is amply sufficient to support a conviction for the greater offense of aggravated robbery"

Results checked:

1. Aggravated robbery by threat and use or exhibition of a deadly weapon
   (§§ 29.02(a)(2), 29.03(a)(2)), first degree.
2. No robbery by causing bodily injury (§ 29.02(a)(1)) on this evidence.

## Formalization notes

- Governing date: the offense, 25 May 1974.
- `threatened` and `putInFear`: pointing a pistol with a demand for money, and
  her testimony. `threatMental := .intentional`: from his confession that he
  meant to get money this way.
- `harm := {}`: "no evidence that the complainant received any kind of bodily
  injury". Claim 2 therefore restates that fact through (a)(1); claim 1 is the
  substantive test.
- Not modelled: the jury-charge and ineffective-assistance points, and the
  enhancement to life. The harmless-error result was later rejected by
  *Robinson v. State*, 553 S.W.2d 371 (1977), and *Davis v. State* (1977); that
  is a charge-error rule, not tested here.
- Not legal advice.
