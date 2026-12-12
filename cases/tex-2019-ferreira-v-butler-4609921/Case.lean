import TxLaw.Cases.Harness
import TxLaw.Rules.ES.WillFormalitiesAndProbateDeadline
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2019-ferreira-v-butler-4609921/case.md`, formalized. -/

namespace Cases.C4609921

open TxLaw.Rules.ES

#date "the application for probate was filed" (date 2015 1 1)

/-- Patricia's will, offered by the executor of Norman's estate. Month and day
are not stated; these are the closest the two dates can be. No proof that
Norman was not in default. -/
def asExecutor : WillFormalitiesAndProbateDeadline.Probate :=
  { death := date 2006 12 31, filed := date 2015 1 1, admitted := date 2015 1 1,
    notInDefaultShown := false }

#rules asExecutor

#claim "As executor of Norman's estate, Linda is barred from probating Patricia's will" :
  WillFormalitiesAndProbateDeadline.s003a asExecutor = false

end Cases.C4609921
