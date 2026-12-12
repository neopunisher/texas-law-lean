import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1773695

open CR.StatementsAndSuppression

#date "the statement was signed" (date 1976 7 12)
def made : Day := date 1976 7 12

/-- The statement signed at 6:20 a.m., after "probably ought to talk to a
lawyer". -/
def confession : Statement :=
  { medium := .written
    custody := { formallyArrested := true, physicallyRestrained := true }
    warnings := { fromMagistrate := true, silent := true, usedAtTrial := true,
                  lawyerPresent := true, appointedLawyer := true }
    invocation := .lawyerEquivocal
    questionedAfterInvocation := true }

#rules confession made

#claim "His remarks invoked counsel, so further questioning was a violation" :
  (barsOn made confession).contains .invocation = true

#claim "The confession was inadmissible" : admissibleOn made confession = false

end Cases.C1773695
