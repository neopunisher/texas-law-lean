import TxLaw.Cases.Harness
import TxLaw.Rules.HS.ControlledSubstancePossession
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2003-melton-v-state-2936084/case.md`, formalized. -/

namespace Cases.C2936084

open TxLaw.Rules.HS

#date "the offense was committed" (date 2000 8 14)

/-- Cocaine is in Penalty Group 1. -/
def group : ControlledSubstancePossession.Group := .pg1

/-- The chemist's net weight of the rocks in the one bag, 5.77 g, in milligrams. -/
def weight : Nat := 5770

#rules group weight

#claim "Possession of four grams or more but less than 200 grams: § 481.115(d)" :
  ControlledSubstancePossession.sub group weight = .d

#claim "A felony of the second degree" :
  ControlledSubstancePossession.grade group weight = .second

#rejected "Court of appeals: only the state jail felony of § 481.115(b)" :
  ControlledSubstancePossession.grade group weight = .stateJail

end Cases.C2936084
