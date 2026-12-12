import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1998-giesberg-v-state-2387432/case.md`, formalized. -/

namespace Cases.C2387432

#date "the offense was committed" (date 1990 7 12)

def alibi : Instruction := { subject := .negatingTheory, requested := true }

#rules alibi

#claim "Refusing the requested alibi instruction was not error" :
  isError alibi = false

end Cases.C2387432
