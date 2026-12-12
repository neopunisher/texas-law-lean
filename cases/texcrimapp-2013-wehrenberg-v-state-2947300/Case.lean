import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-2013-wehrenberg-v-state-2947300/case.md`, formalized.
The day of the search is not stated; 1 January 2010 is assumed. -/

namespace Cases.C2947300

#date "the house was searched (assumed)" (date 2010 1 1)
def obtained : Day := date 2010 1 1

/-- The warrantless night entry. -/
def initialEntry : Evidence := { act := .homeSearch }

/-- Evidence of the house also obtained through the informant's information,
owing nothing to the entry. -/
def laterSeizure : Evidence := { act := .homeSearch, independentSource := true }

#rules initialEntry obtained
#rules laterSeizure obtained

#claim "What was obtained by the warrantless entry alone is excluded" :
  excludedOn obtained initialEntry = true

#claim "Evidence obtained from an independent lawful source is not excluded" :
  excludedOn obtained laterSeizure = false

#rejected "Court of appeals: art. 38.23 excludes it despite an independent source" :
  excludedOn obtained laterSeizure = true

end Cases.C2947300
