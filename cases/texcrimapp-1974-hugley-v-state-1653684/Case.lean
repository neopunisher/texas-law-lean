import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1653684

open CR.StatementsAndSuppression

#date "the statement was made (not stated)" (date 1972 1 1)
def made : Day := date 1972 1 1

/-- State's Exhibit 2, used on cross-examination with no predicate. -/
def exhibit2 : Statement :=
  { medium := .written
    custody := { formallyArrested := true }
    writing := { showsWarnings := false, showsWaiver := false }
    offeredFor := .impeachment }

#rules exhibit2 made

#claim "The statement was not admissible to impeach her" :
  admissibleOn made exhibit2 = false

end Cases.C1653684
