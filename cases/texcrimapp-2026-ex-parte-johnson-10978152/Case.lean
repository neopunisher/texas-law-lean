import TxLaw.Cases.Harness
import TxLaw.Rules.HS.ControlledSubstancePossession
open TxLaw.Rules TxLaw.Cases

/-! Ex parte Quincy Devon Johnson, WR-96,233-01 (Tex. Crim. App. Sept. 17, 2026).
See case.md. -/

namespace Cases.C10978152

open TxLaw.Rules.HS.ControlledSubstancePossession

#date "the offense was committed" (date 2007 4 5)

/-- The field weight, 1.1 grams. -/
def field : Nat := 1_100
/-- The crime laboratory's report of 6 February 2009, 0.6 grams. -/
def lab2009 : Nat := 600
/-- The confirmation analysis of 13 August 2020, 0.38 grams. -/
def lab2020 : Nat := 380

/- The substance is MDMA (Penalty Group 2) in the concurrence and in the
convicting court's judgment, methamphetamine (Penalty Group 1) in Finley, J.'s
dissent; both are run. -/
#rules Group.pg2 field
#rules Group.pg2 lab2009
#rules Group.pg1 lab2009

#claim "The charge (one to four grams) is a third degree felony, and the field weight falls in it" :
  grade .pg2 field = .third ∧ grade .pg1 field = .third

#claim "On either laboratory weight he possessed less than the amount needed to sustain the charge" :
  sub .pg2 lab2009 = .b ∧ sub .pg2 lab2020 = .b ∧ sub .pg1 lab2009 = .b ∧ sub .pg1 lab2020 = .b

#claim "Less than one gram is a state-jail felony, not a third degree felony" :
  grade .pg2 lab2009 = .stateJail ∧ grade .pg1 lab2009 = .stateJail

end Cases.C10978152
