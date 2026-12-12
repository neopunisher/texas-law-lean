import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment

open TxLaw.Rules TxLaw.Cases

/-! *Bignall v. State* (1994); see `case.md`. -/

namespace Cases.C1756851

open CR.JuryChargeAndPunishment

#date "the robbery of the Stop-N-Go" (date 1992 7 23)

/-- Theft, § 31.03(a). -/
def theft : Offense :=
  { mental := .intentional,
    elements := ["appropriates property without consent", "intent to deprive"] }

/-- Aggravated robbery by a deadly weapon, § 29.03(a)(2), with the theft in the
course of which it happens. -/
def aggravatedRobbery : Offense :=
  { mental := .intentional,
    elements := ["appropriates property without consent", "intent to deprive",
      "threatens or places another in fear of imminent bodily injury or death",
      "uses or exhibits a deadly weapon"] }

/-- "no one had a gun that day". -/
def noGun : Account := { denies := ["uses or exhibits a deadly weapon"] }

/-- The same, and so nothing that put the clerk in fear. -/
def noGunNoThreat : Account :=
  { denies := ["uses or exhibits a deadly weapon",
      "threatens or places another in fear of imminent bodily injury or death"] }

#rules theft aggravatedRobbery

#claim "Theft is a lesser included offense of aggravated robbery" :
  lesserIncluded theft aggravatedRobbery = true

#claim "Entitled to the instruction on theft" :
  defenseEntitled true theft aggravatedRobbery [noGun] = true

#claim "Entitled also where the threat goes with the gun (Miller, J., on rehearing)" :
  defenseEntitled true theft aggravatedRobbery [noGunNoThreat] = true

#rejected "Court of appeals: no instruction on theft was owed" :
  defenseEntitled true theft aggravatedRobbery [noGun] = false

end Cases.C1756851
