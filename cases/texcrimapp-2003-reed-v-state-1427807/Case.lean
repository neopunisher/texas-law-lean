import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2003-reed-v-state-1427807/case.md`,
formalized. -/

namespace Cases.C1427807

open PE.CulpabilityAndParties

#date "the offense was committed" (date 1999 6 20)

/-- The indictment: "intentionally and knowingly" cause bodily injury. -/
def alleged : List Culpability := [.intentional, .knowing]

/-- The charge: "intentionally or knowingly or recklessly". -/
def submitted : List Culpability := [.intentional, .knowing, .reckless]

/-- The route the charge opened: consciously disregarding the risk that a shot
fired at Robinson would hit someone else. -/
def recklessShot : Mind :=
  { awareOfRisk := true, disregardedRisk := true, riskSubstantialUnjustifiable := true,
    grossDeviation := true }

#rules recklessShot PE.CulpabilityAndParties.Element.result

#claim "The reckless route is neither intentional nor knowing conduct" :
  actsWith .reckless .result recklessShot = true ∧
    actsWith .knowing .result recklessShot = false ∧
    actsWith .intentional .result recklessShot = false

#claim "The charge submitted a state that proves neither state alleged" :
  submitted.all (fun p => alleged.any (fun a => s6_02e p a)) = false

#rejected "court of appeals: recklessly is included in knowingly, so reckless conduct proves what was charged" :
  s6_02e .reckless .knowing = true

end Cases.C1427807
