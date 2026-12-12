# Granger v. State

Court of Criminal Appeals of Texas, 3 S.W.3d 36, No. 1651-98, 29 September
1999 (Meyers, J.; McCormick, P.J., concurring in the result; Keller, J.,
concurring with a note). Text read: CourtListener opinions 9680669 and 9680670.

It is contested because a man who fired into an occupied car was held entitled
to have the jury consider that he thought it was empty, after the court of
appeals had held that no reasonable person could have thought so on this
evidence.

## Facts

In the early hours of 4 February 1995, after being put out of a Dallas
nightclub, Markieth Granger and a companion shot into a parked car across the
street. The driver died of gunshot wounds. Granger's written statement, offered
by the State, said that his companion began shooting and: "I didn't think that
anybody was inside the car so I started shooting at the car also." The charge
included murder, manslaughter and criminally negligent homicide but no
mistake-of-fact instruction, over objection. He was convicted of murder and
sentenced to 55 years. The court of appeals held that the defense was not
raised because nothing showed the belief was reasonable.

## What the court held (results checked)

1. Accepting the statement as true, he could not have intentionally or
   knowingly caused the death, so he was entitled to a § 8.02 instruction.
2. Reasonableness of the belief is for the jury, not the trial judge:
   "Whether appellant's purported belief that the car was unoccupied was
   reasonable and credible was a question for the jury".
3. The court of appeals' contrary holding was error; remanded for a harm
   analysis.

## Formalization notes

- Governing date 4 February 1995. § 8.02 has not changed since 1 September
  1994. The block writes no text of §§ 9.31–9.32 for that date, and this case
  does not use them.
- `mistakenAbout := [personThere]`: his statement.
- `foundReasonable := false` is deliberately the court of appeals' view, so the
  first claim can only pass if raising the defense does not depend on it.
- `homicideAfterMistake` with `.knowing` covers only the culpability of
  § 19.02(b)(1). Recklessness or criminal negligence about whether the car was
  occupied would leave manslaughter or negligent homicide (both were charged as
  lesser offenses); § 8.02(b) is not modelled.
- Keller, J.: there "could be extreme situations in which a defendant's
  mistaken belief was unreasonable as a matter of law". The block does not
  model that exception.

## Analysis

All four claims are proved. The result follows from the words of § 8.02(a) once
the belief is taken as true: the belief that no one was there is inconsistent
with intending or knowing that a person would die. The part the words do not
settle, who decides reasonableness at the instruction stage, is case law, and
the block follows it (`mistakeRaised` does not ask; `s8_02a` does).

This is a reading of a statute against a reported case, not legal advice.
