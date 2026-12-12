import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.RobberyAndBurglary

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2438438

#date "the offense was committed" (date 1984 10 26)
def committed : Day := date 1984 10 26

/-- The victim's trailer home. -/
def trailer : Premises := { enclosed := true, intendedForUse := true, adaptedForOvernight := true }

/-- Entry through the bathroom window without consent; theft inside; nothing
found about what was intended on entry. -/
def entry : BurglaryFacts :=
  { premises := trailer, bodyInside := true, intentOnEntry := [],
    committed := [{ theft := true }] }

#rules entry

#claim "Burglary under § 30.02(a)(3) although no intent on entry is found" :
  (versionOn committed).map (fun v => s3002a3 entry v) = some true

#claim "Entry without consent and then theft is burglary of the habitation on the day of the offense" :
  burglaryOn committed entry = true

end Cases.C2438438
