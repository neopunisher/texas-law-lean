import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2012-cornet-v-state-2947188/case.md`, formalized. -/

namespace Cases.C2947188

open PE.SexualOffenses

def committed : Day := date 2006 1 1
#date "the offense was committed (not in the opinion; before the June 2006 interview)" committed

/-- Count I on the appellant's own evidence: digital penetration of an
eight-year-old's sexual organ while examining her for injury; no contact with a
mouth, anus or sexual organ of anyone; the actor holds no medical role. -/
def exam : Facts :=
  { victimAge := 8, penetratedSexualOrgan := true, medicalCare := true,
    genitalContactDuringCare := false, role := .none, kin := .step, monthsActorOlder := 240 }

#rules exam committed

#claim "A layperson may have the medical-care defense to aggravated sexual assault" :
  offense22021On committed exam = some false

#claim "The defense turns on the conduct, not the actor's occupation" :
  offense22021On committed { exam with role := .healthCareProvider } =
    offense22021On committed exam

#claim "Without the defense: aggravated sexual assault, first degree" :
  grade22021On committed { exam with medicalCare := false } = some .first

#rejected "Trial court (reversed): only a licensed professional can have the defense" :
  offense22021On committed exam = some true

end Cases.C2947188
