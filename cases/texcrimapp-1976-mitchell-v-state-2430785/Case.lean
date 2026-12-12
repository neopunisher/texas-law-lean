import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1976-mitchell-v-state-2430785/case.md`, formalized. -/

namespace Cases.C2430785

#date "the offense was committed (not stated; under the 1974 Penal Code)" (date 1974 1 1)

/-- Aggravated robbery as the indictment alleges it. -/
def aggRobbery : Offense :=
  { mental := .intentional,
    elements := ["in the course of committing theft",
      "intent to obtain and maintain control of the property",
      "threatens the complainant with imminent bodily injury",
      "places the complainant in fear of imminent bodily injury or death",
      "uses a deadly weapon"] }

/-- Aggravated assault by threat with a deadly weapon. -/
def assaultByThreat : Offense :=
  { mental := .knowing,
    elements := ["threatens the complainant with imminent bodily injury",
      "uses a deadly weapon"] }

/-- Aggravated assault by causing serious bodily injury (the stipulation). -/
def assaultByInjury : Offense :=
  { mental := .reckless, injury := 2, victim := "Serafin Calo" }

#rules assaultByInjury aggRobbery

#claim "Aggravated assault by threat with a deadly weapon is included" :
  lesserIncluded assaultByThreat aggRobbery = true

#rejected "Trial court: convicted of aggravated assault by serious bodily injury as a lesser included offense" :
  lesserIncluded assaultByInjury aggRobbery = true

end Cases.C2430785
