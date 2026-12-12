import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1977-escamilla-v-state-1794024/case.md`, formalized. -/

namespace Cases.C1794024

open CR.StatementsAndSuppression

def obtained : Day := date 1975 10 3
#date "the blood was drawn" obtained

/-- The Rule 167a order on the State's unsworn motion. -/
def order : Warrant := { affidavitSworn := false }

/-- The blood sample drawn under the order. -/
def blood : Evidence :=
  { getter := .peaceOfficer, act := .bloodDraw, warrant := some order,
    consent := false, emergency := false, incidentToLawfulArrest := false }

#rules blood obtained

#claim "The blood-test results should not have been admitted" :
  excludedOn obtained blood = true

#claim "The order on an unsworn motion was no search warrant" :
  validWarrant order = false

end Cases.C1794024
