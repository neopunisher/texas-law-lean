import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.RobberyAndBurglary

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1516801

#date "the offense was committed" (date 1991 8 5)
def committed : Day := date 1991 8 5

/-- Webb and Donoho's apartment. -/
def apartment : Premises := { enclosed := true, intendedForUse := true, adaptedForOvernight := true }

/-- The forced entry and the two attempted murders, leaving the wife's killing out. -/
def entry : BurglaryFacts :=
  { premises := apartment, bodyInside := true,
    committed := [{ felony := true, assault := true }, { felony := true, assault := true }] }

#rules entry

#claim "The separate attempted murders make the entry a burglary of a habitation without the wife's murder" :
  burglaryOn committed entry = true

end Cases.C1516801
