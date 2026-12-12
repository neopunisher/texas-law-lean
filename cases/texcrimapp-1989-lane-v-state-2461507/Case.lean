import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RobberyAndBurglary

/-! The facts of `cases/texcrimapp-1989-lane-v-state-2461507/case.md`, formalized. -/

namespace Cases.C2461507

#date "the offense was committed" (date 1985 4 6)
def committed : Day := date 1985 4 6

/-- A struggle over a wallet: pain and a bruise on the wrist, no blow. -/
def walletStruggle : RobberyFacts :=
  { timing := .duringTheft, harm := { physicalPain := true }, harmMental := .knowing }

#rules walletStruggle committed

#claim "Robbery by causing bodily injury: second degree felony" :
  robberyGradeOn committed walletStruggle = some .second

#claim "The robbery is one under § 29.02(a)(1) on the day of the offense" :
  (robberyOn committed walletStruggle && s2902a1 walletStruggle) = true

#rejected "Court of appeals: pulling and twisting a wallet is not robbery" :
  robberyGradeOn committed walletStruggle = none

end Cases.C2461507
