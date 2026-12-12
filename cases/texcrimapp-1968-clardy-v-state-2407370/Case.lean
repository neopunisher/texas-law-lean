import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1968-clardy-v-state-2407370/case.md`, formalized. -/

namespace Cases.C2407370

#date "the jury was waived and the plea entered" (date 1966 5 2)
def pleaded : Day := date 1966 5 2

/-- Capital murder; the State's written notice that it would not seek death. -/
def waiver : Waiver := { charge := .capitalDeathWaived }

#rules waiver pleaded

#claim "The jury waiver in a capital case with death waived was valid" :
  validWaiver waiver pleaded = true

#claim "The court was authorized to take the plea without a jury" :
  mayTryWithoutJury waiver pleaded = true

end Cases.C2407370
