import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2413947

#date "the statement was made (a few days after the arrest of 30 September 1993)" (date 1993 10 3)
def made : Day := date 1993 10 3

/-- Days from the copy of the tape (24 January 1994) to the start of voir dire
(31 January 1994). -/
def daysBeforeVoirDire : Nat := day 1994 1 31 - day 1994 1 24

/-- A tape-recorded statement to police in custody; a copy of the tape reached
the defense seven days before voir dire. -/
def taped : Statement :=
  { custody := { formallyArrested := true },
    warnings := Warnings.full,
    answeredAfterWarnings := true,
    recording := some { copyDaysBefore := some daysBeforeVoirDire } }

#rules taped made

#claim "The recorded statement was inadmissible" : admissibleOn made taped = false

#claim "Only for want of the 20-day copy (§ 3(a)(5))" :
  barsOn made taped = [.recordingRequirements]

end Cases.C2413947
