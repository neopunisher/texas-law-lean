import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-2021-in-re-state-ex-rel-ogg-4861774/case.md`,
formalized. -/

namespace Cases.C4861774

#date "the bench trial was ordered (stand-in)" (date 2020 6 1)
def ordered : Day := date 2020 6 1

/-- Misdemeanor, bench trial sought, the State refuses. -/
def waiver : Waiver :=
  { charge := .misdemeanor, pleadingGuilty := false, stateAgreed := false, stateSigned := false,
    stateFiledBeforePlea := false }

#rules waiver ordered

#claim "No valid jury waiver without the State's consent" : validWaiver waiver ordered = false

#claim "The judge has no authority to hold a bench trial" :
  mayTryWithoutJury waiver ordered = false

#rejected "Court of appeals: the trial court could proceed to a bench trial" :
  mayTryWithoutJury waiver ordered = true

end Cases.C4861774
