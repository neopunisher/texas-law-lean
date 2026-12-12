import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1978-jordan-v-state-2457324/case.md`, formalized. -/

namespace Cases.C2457324

open CR.StatementsAndSuppression

#date "the pat-down search (arrest date not in the opinion; assumed)" (date 1976 1 1)
def obtained : Day := date 1976 1 1

/-- Barnwell's rebuttal testimony: Pruitt told him, just before he went in, that
appellant always carried a .357 Magnum in his left boot and was armed and
dangerous. Outside the club he patted appellant down and found the pistol. -/
def barnwellAccount : Evidence :=
  { act := .personSearch, specificFacts := true, weaponsFrisk := true }

/-- Pruitt's testimony for the defense: she told him no such thing. -/
def pruittAccount : Evidence := { barnwellAccount with specificFacts := false }

#rules barnwellAccount

#claim "On Barnwell's account the pat-down was supported, so art. 38.23 would not exclude the pistol" :
  excludedOn obtained barnwellAccount = false

#claim "Reversible error to refuse the art. 38.23 instruction: Pruitt's testimony raised a fact issue on the pat-down" :
  instruction3823On obtained barnwellAccount pruittAccount true = true

end Cases.C2457324
