import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-2013-villa-v-state-2947437/case.md`. -/

namespace Cases.C2947437

#date "the offense was committed (not stated; after 1 September 2007)" (date 2009 1 1)
def committed : Day := date 2009 1 1

/-- Villa's account: a finger to the three-year-old's sexual organ while applying
diaper-rash medication, with no contact with anyone's genitals or anus. -/
def hisAccount : Facts :=
  { victimAge := 3, penetratedSexualOrgan := true, medicalCare := true,
    genitalContactDuringCare := false }

/-- The same act, not medical care. -/
def notCare : Facts := { hisAccount with medicalCare := false }

#rules hisAccount committed
#rules notCare committed

#claim "On Villa's account the medical-care defense defeats aggravated sexual assault" :
  offense22021On committed hisAccount = some false

#claim "Without medical care: aggravated sexual assault, first degree" :
  grade22021On committed notCare = some .first

#claim "The range the jury was given began at 25 years" :
  minYears22021On committed notCare = some 25

end Cases.C2947437
