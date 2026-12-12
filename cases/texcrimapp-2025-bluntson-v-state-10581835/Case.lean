import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CapitalSentencing
import TxLaw.Rules.PE.CapitalMurder
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2025-bluntson-v-state-10581835/case.md`, formalized. -/

namespace Cases.C10581835

open TxLaw.Rules.CR.CapitalSentencing
open TxLaw.Rules.PE

#date "the offense was committed" (date 2012 6 19)
def committed : Day := date 2012 6 19

/-- The jury's answers as returned and polled: threat "yes" 12, mitigation "no" 12. -/
def votes : Votes := { threatYes := 12, mitigationYes := 0 }

/-- Count one: D.B., twenty-one months old. -/
def countDB : CapitalMurder.Charge :=
  { deaths := [{ age := 1, intentionally := true }], actorAge := 30 }

/-- Count two: J.T., six years old. -/
def countJT : CapitalMurder.Charge :=
  { deaths := [{ age := 6, intentionally := true }], actorAge := 30 }

#rules votes committed
#rules countDB committed

#rejected "Verdict form: ten jurors can answer the mitigation issue \"No\"" :
  answerE 2 10 = some false

#rejected "Verdict form: ten jurors cannot answer the mitigation issue \"Yes\"" :
  answerE 10 2 = none

#claim "Mitigation \"No\" when all twelve agree" : answerE 0 12 = some false

#claim "Future dangerousness \"Yes\" only when unanimous: eleven give no answer" :
  answerB 11 1 = none

#claim "Capital murder of D.B. (child under ten)" :
  CapitalMurder.gradeOn committed countDB = some .capital

#claim "Capital murder of J.T. (six years old)" :
  CapitalMurder.gradeOn committed countJT = some .capital

end Cases.C10581835
