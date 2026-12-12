# Saunders v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 442-94
- Decided: 6 December 1995 (913 S.W.2d 564)
- CourtListener cluster: 2405694
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09, art. 36.19)

## Facts (from the opinion)

Saunders was indicted for the murder of a five-month-old, Darrell McFadden, on
or about 17 October 1987 under Penal Code § 19.02(a)(2): with intent to cause
serious bodily injury he committed an act clearly dangerous to human life
(squeezing the baby's head) that caused death. The charge included involuntary
manslaughter but, over his complaint, not criminally negligent homicide. The
jury convicted of murder and assessed 75 years. The Court had already held
(1992) that the evidence raised negligent homicide.

## What the court decided

Affirmed. Negligent homicide is included in involuntary manslaughter and in
murder, but on this record the failure to submit it was harmless, because the
jury had involuntary manslaughter and rejected it. That does not follow
automatically in every case.

> "Negligent homicide is a lesser included offense of involuntary manslaughter
> by the terms of Article 37.09(3)"

Results checked:

1. Negligent homicide is a lesser included offense of involuntary manslaughter,
   under art. 37.09(3).
2. It is a lesser included offense of murder.
3. Rejected: that rejecting one lesser offense always makes refusing another
   harmless (the court of appeals' reasoning, which the court disavowed).
4. Rejected: that refusal of a raised lesser is automatically reversible when
   another lesser was submitted (the appellant's side).

## Formalization notes

- Governing date: the offense, 17 October 1987.
- Murder under (a)(2): `mental := .intentional` (intent to cause serious bodily
  injury), death, plus the act clearly dangerous to human life. Involuntary
  manslaughter: reckless, death. Negligent homicide: criminal negligence, death.
- `refusedLesserReverses true true`: preserved (the court applied the "some
  harm" standard) and another lesser offense submitted. The block gives `none`
  (the court weighs the record), which is what the opinion says.
- Not claimed: the second step for negligent homicide (decided in the 1992
  opinion; filling in the mental state the evidence allows would put that
  conclusion into the facts), and the finding that the error was harmless,
  which is a weighing of the whole record.

## Staleness

The checker marks the claims *stale* only because the block's heading also names
art. 37.07, amended often since the offense. These claims rest on arts. 37.09
and 36.19, which have not been amended since, so the results stand.
