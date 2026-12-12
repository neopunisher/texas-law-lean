import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C4155350

#date "the assessment (decision day stands in)" (date 1930 4 9)
def assessed : Day := date 1930 4 9

/-- A street improvement assessment against a family's homestead. -/
def paving : DebtKind := .specialAssessment

#rules paving assessed

#claim "A street paving assessment cannot reach the homestead: it is not \"taxes\" under § 50" :
  debtMaySecureHomestead assessed true false paving = false

#rejected "The city's reading: the homestead is subject to the special assessment" :
  debtMaySecureHomestead assessed true false paving = true

end Cases.C4155350
