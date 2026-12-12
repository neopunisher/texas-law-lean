import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2006-reata-v-city-of-dallas-1399904/case.md`,
formalized. -/

namespace Cases.C1399904

#date "the suit was filed (stand-in day)" (date 2000 6 1)

def filed : Day := date 2000 6 1

/-- The flood damage blamed on the City's misidentification of the main. -/
def flood (_filed : Day) : CP.CommonClaims.TortFacts :=
  { harm := .propertyDamage, employeeAtFault := true, property := .information }

/-- Sickness from fumes of generators the City did not use. -/
def fumes (_filed : Day) : CP.CommonClaims.TortFacts :=
  { harm := .personalInjury, employeeAtFault := true, property := .none }

/-- The order denying the City's plea to the jurisdiction. -/
def order (d : Day) : CP.AppellateJurisdiction.Order :=
  { signed := date 2001 6 1, actionFiled := d, motion := .pleaToJurisdiction,
    movant := .municipality, grounds := { governmentalImmunity := true },
    outcome := .denied }

#rules (flood filed)
#rules (fumes filed)
#rules (order filed)

#claim "No Tort Claims Act waiver for the flood damage" :
  CP.CommonClaims.immunityWaived (flood filed) = false

#claim "No waiver for sickness from generators the City did not use" :
  CP.CommonClaims.immunityWaived (fumes filed) = false

#claim "The denial of the City's plea was appealable under § 51.014(a)(8)" :
  CP.AppellateJurisdiction.subdivisions (order filed) = [8]

end Cases.C1399904
