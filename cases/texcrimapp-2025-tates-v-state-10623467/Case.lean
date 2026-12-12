import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2025-tates-v-state-10623467/case.md`, formalized. -/

namespace Cases.C10623467

open TxLaw.Rules.CR.PleasAndWaivers

#date "the punishment hearing (year assumed)" (date 2021 1 1)
def hearingDay : Day := date 2021 1 1

/-- Art. 33.03: the felony defendant's personal presence at trial. -/
def personalPresence : Right := .personalPresence

#rules personalPresence (Charge.felony) hearingDay

#claim "The right to be personally present was not forfeited by silence" :
  lostBySilence personalPresence = false

end Cases.C10623467
