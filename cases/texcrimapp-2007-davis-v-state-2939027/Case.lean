import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-2007-davis-v-state-2939027/case.md`. -/

namespace Cases.C2939027

#date "the statements were made" (date 2001 6 5)
def made : Day := date 2001 6 5

/-- Where he was before the admission: came voluntarily, not restrained. -/
def before : Custody := { atPoliceStation := true }

/-- After he admitted the strangling: the same, with probable cause now supplied
by his own words. -/
def after : Custody := { atPoliceStation := true, probableCauseManifested := true }

/-- The written statement, after the Miranda warnings were given again. -/
def written : Statement :=
  { medium := .written,
    custody := after,
    warnings := Warnings.full,
    answeredAfterWarnings := true,
    offenseSection := "19.03",
    inPlaceOfDetention := true }

#rules made written

#claim "Not in custody before the admission" : inCustody before = false

#claim "Not in custody when he gave the written statement" : inCustody after = false

end Cases.C2939027
