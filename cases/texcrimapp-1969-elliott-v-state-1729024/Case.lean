import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1729024

open CR.StatementsAndSuppression

#date "the statement was made" (date 1967 2 28)
def made : Day := date 1967 2 28

/-- The written statement, apart from the telephone call to a lawyer. -/
def statement : Statement :=
  { medium := .written
    custody := { formallyArrested := true, atPoliceStation := true }
    warnings := { fromMagistrate := true, silent := true, usedAtTrial := true,
                  lawyerPresent := true, appointedLawyer := true, terminate := true }
    expresslyWaived := true
    writing := { signed := true, showsWarnings := true, showsWaiver := true } }

/-- The same, with the 4:05 a.m. call to a lawyer before it. -/
def afterCall : Statement :=
  { statement with invocation := .lawyerClear, questionedAfterInvocation := true }

#rules afterCall made

#claim "The warnings and the signed statement satisfied former art. 38.22" :
  statutoryBars made afterCall = []

#claim "Miranda was satisfied" : mirandaViolated made afterCall = false

#claim "The confession was admissible although he had first asked to call a lawyer" :
  admissibleOn made afterCall = true

end Cases.C1729024
