import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.CulpabilityAndParties

/-! The facts of `cases/texcrimapp-2022-ex-parte-rion-6458073/case.md`, formalized. -/

namespace Cases.C6458073

#date "the collision" (date 2015 8 1)

/-- Every ingredient of § 6.03(c) present. -/
def reckless : Mind :=
  { awareOfRisk := true, disregardedRisk := true, riskSubstantialUnjustifiable := true,
    grossDeviation := true }

/-- Intent and knowledge about the conduct itself. -/
def deliberate : Mind := { consciousObjective := true, aware := true }

/-- What the manslaughter acquittal decided, as to the death: no awareness of
the risk. -/
def acquittedOfDeath : Mind := { reckless with awareOfRisk := false }

#rules reckless

#rejected "Court of appeals: the verdict decided he was not reckless as to the conduct that caused the collision (so one can be reckless as to the nature of conduct)" :
  meets .reckless .nature reckless = true

#claim "§ 6.03(a)-(b): intent and knowledge do attach to the nature of conduct" :
  (meets .intentional .nature deliberate && meets .knowing .nature deliberate) = true

#claim "Recklessness attaches to a result of conduct" :
  meets .reckless .result reckless = true

#claim "Not aware of the risk of death, he was not reckless as to the death" :
  actsWith .reckless .result acquittedOfDeath = false

#claim "A recklessness definition about the nature of conduct does not belong in a charge for a result-of-conduct offense" :
  chargeDefinitionProper [.result] .reckless .nature = false

end Cases.C6458073
