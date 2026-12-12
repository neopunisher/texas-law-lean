# Moore v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 41965
- Decided: 16 April 1969 (440 S.W.2d 643)
- CourtListener cluster: 1566507
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (former art. 38.22, *Miranda*)

## Facts (from the opinion)

A constable saw appellant get out of the deceased's station wagon at a Fort
Worth service station, on the Monday after the killing (10 April 1967). The
constable told him he was under arrest and that anything he said may be used
against him. Appellant at once said "I'm glad you got me", and, told to turn
around, "God, I'm glad you got me". No question had been asked. Asked then why
he was so glad, he said he had killed a man he did not know. The jury was told
not to consider anything but the first two statements. All came within a minute
of appellant first seeing the officer. No other warnings were given.

## What the court held

Admitting the statements was not error under *Miranda* or former art. 38.22:
they were res gestae of the arrest. Judgment affirmed.

> "all three of the statements at the time of arrest were spontaneous and
> within one minute after the time appellant first saw the arresting officer."

Results checked:

1. The two "glad you got me" statements are not barred.
2. They needed no *Miranda* warnings.

## Formalization notes

- Governing date: the arrest, 10 April 1967 (the opinion gives "the following
  Monday" after Sunday 9 April 1967).
- `prompt := .volunteered`: both came before any question.
- `spontaneousAtOffenseOrArrest := true`: blurted within a minute of first
  seeing the officer, as he was being arrested. This field is close to the
  court's own characterization ("res gestae"), so claim 1 tests little beyond
  the other layers (voluntariness, *Miranda*, custody); claim 2 rests only on
  the absence of a question.
- `warnings.usedAtTrial := true` only, from the constable's words.
- The third statement is not claimed. The jury was told to disregard it, and the
  court said only that admitting it would have been no reversible error, citing
  res gestae answers to inquiries. The block would bar it under *Miranda*
  (custody, a question, no full warnings); it has no notion of a follow-up
  question that is not interrogation.
