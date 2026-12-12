import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-2012-black-v-state-2947091/case.md`, formalized. -/

namespace Cases.C2947091

#date "the stop was made" (date 2007 8 8)
def obtained : Day := date 2007 8 8

/-- The failure-to-appear warrant, signed 19 April 2007 by a justice of the
peace before the complaint was sworn. -/
def ftaWarrant : Warrant := { affidavitSworn := false, onMagistratesView := true }

/-- The stop made to execute the warrant, and what it led to. -/
def stopOnWarrant : Evidence := { act := .stop, warrant := some ftaWarrant }

#rules stopOnWarrant obtained
#rules ftaWarrant

#claim "The failure-to-appear warrant was valid" :
  validWarrant ftaWarrant = true

#claim "The evidence that came from the arrest on the warrant was not to be suppressed" :
  excludedOn obtained stopOnWarrant = false

end Cases.C2947091
