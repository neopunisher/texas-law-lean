# Davis v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 10 June 1925 (motion for rehearing overruled)
- CourtListener cluster: 4151055
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty`

## Facts (from the opinion)

Davis was convicted of perjury for denying to a Williamson County grand jury,
in May 1923, that he had delivered a Klan notice to a witness. The grand jury
was investigating an assault on that witness. The court's charge did not submit
to the trial jury whether the grand jury was in fact investigating that
assault. The State's proof that it was stood uncontradicted: Davis did not
testify, and offered evidence only that he was elsewhere when the notice was
delivered.

## What the court decided

Affirmed. The first opinion held there was no error in the charge, because the
State's proof on the point was uncontradicted. On rehearing Davis argued that
leaving the question out violated art. I § 15. The court said the point was not
in issue, and that even if the omission was error it was harmless under art.
666, C.C.P. 1925, a statute it held consistent with the constitution.

> "It was not an issue but a proven fact."

Results checked:

1. The judge could assume the uncontroverted fact without submitting it to the
   jury.
2. Rejected (appellant): art. I § 15 required that the fact go to the jury.

## Formalization notes

- Words applied: art. I § 15 as it stood before 24 August 1935: "The right of
  trial by jury shall remain inviolate. The Legislature shall pass such laws as
  may be needed to regulate the same, and to maintain its purity and
  efficiency." The 1935 commitment proviso does not touch this question.
- `p := .other true`: a felony perjury trial on a not guilty plea went to a jury
  in 1876.
- `juryDemandedAndNotWaived := true`: he pleaded not guilty and tried the case
  to a jury; a felony jury could not then be waived on that plea.
- `evidenceConflicts := false`: from the opinion's account of the record, not
  from its conclusion about the charge.
- The fact in question is only the subject of the grand jury's investigation.
  Falsity, materiality and whether the testimony was given are not claimed.
- Not modelled: harmless charge error (art. 666 then; art. 36.19 now).
- `judgeMayDecideFact` states the rule from a civil case (*Castleberry*, 1986).
  Davis applies the same rule to a criminal charge. Federal law has since
  required a criminal jury to find every element even if uncontested; federal
  limits are outside this block.

## Analysis

Both claims hold. Read the weight of this with care: the first opinion decides
the charge question without naming § 15, and the § 15 discussion on rehearing
leans on harmless error, which would have affirmed even if the omission had
been error. What is tested is the ground both opinions share: with no conflict
in the evidence there was no jury issue. Not legal advice.
