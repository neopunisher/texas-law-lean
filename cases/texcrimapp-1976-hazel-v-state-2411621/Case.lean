import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1976-hazel-v-state-2411621/case.md`, formalized. -/

namespace Cases.C2411621

#date "the offense (date not in the opinion; assumed, under the 1974 code)" (date 1975 1 1)
def committed : Day := date 1975 1 1

/-- Former § 46.05(a), felon in possession: its words name no mental state. -/
def possessionDefinition : PE.CulpabilityAndParties.Definition := {}

/-- § 46.02(a) as quoted: "intentionally, knowingly, or recklessly". -/
def carryingDefinition : PE.CulpabilityAndParties.Definition := { prescribes := some .reckless }

/-- The offense charged, § 46.05, with the elements the indictment alleges. -/
def charged : CR.JuryChargeAndPunishment.Offense :=
  { mental := .intentional,
    elements := ["possesses the pistol (a handgun, a firearm)",
      "away from the premises where he lives",
      "previously convicted of a felony involving violence (robbery)"] }

/-- § 46.02(a), unlawfully carrying: its statutory elements. -/
def carrying : CR.JuryChargeAndPunishment.Offense :=
  { mental := .reckless,
    elements := ["possesses the pistol (a handgun, a firearm)",
      "carries it on or about his person"] }

#rules possessionDefinition committed
#rules carrying charged

#claim "Former § 46.05, silent on mental state, still requires one (§ 6.02(b), (c))" :
  PE.CulpabilityAndParties.requiredMensOn committed possessionDefinition = some .reckless

#claim "§ 46.02 requires intent, knowledge or recklessness" :
  PE.CulpabilityAndParties.requiredMensOn committed carryingDefinition = some .reckless

#disputed "Unlawfully carrying a handgun is a lesser included offense of felon in possession (art. 37.09(1))"
  "art. 37.09(1) compares the facts required to establish the offense charged, here as alleged; 'on or about the person' is not alleged and possession does not require it. The court took it from the trial evidence (pistol on the floorboard), the case-by-case test of Day v. State that Hall v. State (2007) abandoned." :
  CR.JuryChargeAndPunishment.lesserIncluded carrying charged = true

end Cases.C2411621
