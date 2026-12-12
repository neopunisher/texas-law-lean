import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
import TxLaw.Rules.PE.EvadingArrest
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1990-rodriguez-v-state-2381258/case.md`, formalized. -/

namespace Cases.C2381258

open TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules.PE

#date "the offense was committed" (date 1986 1 28)
def committed : Day := date 1986 1 28

/-- Stand-in for the day the information was presented. -/
def presented : Day := date 1986 2 1

/-- The information: no objection before trial. -/
def information : Charging :=
  { presented := presented, defect := .missingElement, objected := none,
    trialDay := date 1986 6 1 }

/-- Exactly what the information alleged: an intentional flight, from a person
known to be a peace officer, who was lawfully attempting to arrest. Nothing
about knowing that she was attempting to arrest, so that knowledge is not
among them. -/
def alleged : EvadingArrest.Conduct :=
  { intentionallyFlees := true, knowsWhoPursuerIs := true, lawfulAttempt := true,
    knowsAttemptingArrestOrDetention := false }

#rules information
#rules alleged committed

#claim "The missing element is forfeited under art. 1.14(b)" :
  forfeited { information with presented := presented } = true

#rejected "Court of appeals: the defect can be raised on appeal; dismiss the information" :
  mayRaiseOnAppeal { information with presented := presented } = true

#claim "The three allegations do not make out every element of evading arrest" :
  EvadingArrest.aOn committed alleged = some false

end Cases.C2381258
