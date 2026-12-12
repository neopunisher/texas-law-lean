import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2438705

open CR.StatementsAndSuppression

#date "the first statement was signed" (date 1973 6 5)
def made : Day := date 1973 6 5

/-- Louis Smith's typed statement for the F.B.I., after the beatings, threats and
promise he testified to. -/
def louis : Statement :=
  { medium := .written
    custody := { formallyArrested := true }
    forceOrThreat := true
    promise := .specificLeniency
    takenBy := .federalOfficer }

#rules louis made

#claim "Louis Smith's confession was involuntary" : Bar.involuntary ∈ barsOn made louis

#claim "Louis Smith's confession was inadmissible" : admissibleOn made louis = false

end Cases.C2438705
