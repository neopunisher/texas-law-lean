import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.CulpabilityAndParties

/-! The facts of `cases/texcrimapp-1977-tew-v-state-1785089/case.md`, formalized. -/

namespace Cases.C1785089

#date "the offense was committed" (date 1975 5 27)
def committed : Day := date 1975 5 27

/-- Former § 46.05: "if he possesses a firearm away from the premises where he
lives": no mental state named, none expressly excluded. -/
def felonPossession : Definition := {}

#rules felonPossession committed

#claim "§ 46.05 requires a culpable mental state (recklessness or higher)" :
  requiredMensOn committed felonPossession = some .reckless

#claim "Possession with no culpable mental state is not enough" :
  s6_02a (requiredMensOn committed felonPossession) none = false

#rejected "§ 46.05 plainly dispenses with any mental element" :
  requiredMensOn committed felonPossession = none

end Cases.C1785089
