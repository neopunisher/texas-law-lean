import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1993-marin-v-state-1471238/case.md`, formalized. -/

namespace Cases.C1471238

open TxLaw.Rules.CR.PleasAndWaivers

#date "the trial" (date 1988 5 16)
def trialDay : Day := date 1988 5 16

/-- Art. 1.051(e): appointed counsel's ten days to prepare. -/
def preparationTime : Right := .preparationTime

#rules preparationTime (Charge.felony) trialDay

#claim "Art. 1.14(a): the preparation time may be waived" :
  mayWaive preparationTime .felony trialDay = true

#claim "Waivable only: it may be waived but is not forfeited by failing to object" :
  mayWaive preparationTime .felony trialDay = true ∧ lostBySilence preparationTime = false

end Cases.C1471238
