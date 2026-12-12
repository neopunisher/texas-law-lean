import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1984-williams-v-state-2451650/case.md`, formalized. -/

namespace Cases.C2451650

open TxLaw.Rules.CR.PleasAndWaivers

#date "the offense was committed" (date 1980 10 13)
def pleaDay : Day := date 1980 10 13

def pleaToJury : Conviction :=
  { waiver := { charge := .capitalDeathSought, inPerson := false, inWriting := false,
                inOpenCourt := false, courtApproved := false, onMinutes := false,
                stateAgreed := false, stateSigned := false, stateFiledBeforePlea := false },
    beforeJury := true,
    elements := ["capital murder"],
    evidence := [] }

#rules pleaToJury pleaDay

#claim "Art. 1.14: a jury could not be waived in this capital case" :
  mayWaive .juryTrial .capitalDeathSought pleaDay = false

#claim "A guilty plea before a jury needs no art. 1.15 evidence" :
  evidenceSatisfied pleaToJury pleaDay = true

#claim "Conviction stands although no written jury waiver is in the record" :
  s115Satisfied pleaToJury pleaDay = true

end Cases.C2451650
