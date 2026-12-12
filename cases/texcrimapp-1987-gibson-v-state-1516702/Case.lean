import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1987-gibson-v-state-1516702/case.md`, formalized. -/

namespace Cases.C1516702

open TxLaw.Rules.CR.PleasAndWaivers

#date "the retrial (approximate)" (date 1979 4 1)
def trialDay : Day := date 1979 4 1

/-- Art. 40.08: the former conviction is not to be alluded to. -/
def formerTrialSecrecy : Right := .otherStatutory

#rules formerTrialSecrecy (Charge.felony) trialDay

#claim "Art. 1.14(a): the art. 40.08 right may be waived, and failing to object lost it" :
  mayWaive formerTrialSecrecy .felony trialDay = true ∧ lostBySilence formerTrialSecrecy = true

end Cases.C1516702
