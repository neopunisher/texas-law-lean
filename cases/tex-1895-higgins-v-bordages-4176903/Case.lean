import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `cases/tex-1895-higgins-v-bordages-4176903/case.md`, formalized. -/

namespace Cases.C4176903

#date "the city claimed the lien (stand-in: the opinion gives no date)" (date 1893 1 1)
def lienDate : Day := date 1893 1 1

/-- The city's $20 charge for building the sidewalk. -/
def charge : DebtKind := .specialAssessment

/-- The city built the walk without any contract with the owners. -/
def walk : Improvement :=
  { newConstruction := true, writtenContract := false, familyHomestead := true,
    bothSpousesConsented := false }

#rules charge lienDate walk

#claim "The homestead may not be sold for the sidewalk assessment" :
  debtMaySecureHomestead lienDate true false charge = false

#claim "The city's work gave no improvement lien on the homestead" :
  improvementLienValid lienDate walk = false

#rejected "Courts below, following Lufkin: the charge is an enforceable lien on the homestead" :
  debtMaySecureHomestead lienDate true false charge = true

end Cases.C4176903
