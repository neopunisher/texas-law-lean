import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2013-wehrenberg-v-state-2947299/case.md`, formalized. -/

namespace Cases.C2947299

open TxLaw.Rules.CR.StatementsAndSuppression

-- The opinion gives no date for the search; 1 January 2010 stands in (see case.md).
#date "the evidence was obtained (stand-in)" (date 2010 1 1)
def obtained : Day := date 2010 1 1

/-- What the officers got by entering the home at 12:30 a.m. with no warrant,
no consent and (as the trial court found) no exigency. -/
def atEntry : Evidence := { act := .homeSearch }

/-- The drugs and implements, also got by the warrant signed at 1:50 a.m. on an
affidavit that relied only on the informant and did not mention the entry. -/
def underWarrant : Evidence := { atEntry with independentSource := true }

#rules atEntry obtained
#rules underWarrant obtained

#claim "Trial court: what the warrantless entry itself produced is suppressed" :
  excludedOn obtained atEntry = true

#claim "Art. 38.23 does not preclude the independent source doctrine: warrant evidence admissible" :
  excludedOn obtained underWarrant = false

#rejected "Court of appeals: the doctrine is inapplicable in Texas, so the evidence is excluded" :
  excludedOn obtained underWarrant = true

end Cases.C2947299
