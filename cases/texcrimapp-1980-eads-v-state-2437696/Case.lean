import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1980-eads-v-state-2437696/case.md`, formalized. -/

namespace Cases.C2437696

#date "the verdict was returned (stand-in)" (date 1978 1 1)
def tried : Day := date 1978 1 1

/-- Capital murder with death sought. -/
def charge : Charge := .capitalDeathSought

#rules charge tried

#claim "A capital defendant cannot waive the jury" : mayWaive .juryTrial charge tried = false

#claim "The incomplete punishment verdict required a mistrial of the whole case" :
  TxLaw.Rules.CR.JuryChargeAndPunishment.hungOnPunishment tried = .wholeCase

end Cases.C2437696
