import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-2012-miller-v-state-2945763/case.md`, formalized. -/

namespace Cases.C2945763

#date "the search was made" (date 2008 5 8)
def obtained : Day := date 2008 5 8

/-- The officers in the apartment at her invitation. -/
def onEntry : Evidence := { act := .homeSearch, consent := true }

/-- The officers in the apartment after four requests to leave: no warrant, no
consent, no emergency. -/
def afterRevocation : Evidence := { act := .homeSearch, consent := false, emergency := false }

/-- Were the officers where they had a right to be when they saw the items? -/
def officersMayBeThere : Bool := justified afterRevocation

/-- The cigarette and foil seen while waiting for the warrant check. -/
def itemsSeen : Evidence := { afterRevocation with plainView := officersMayBeThere }

#rules onEntry obtained
#rules itemsSeen obtained

#claim "The initial entry, by invitation, was lawful" :
  excludedOn obtained onEntry = false

#claim "The items seen after consent was revoked must be suppressed" :
  excludedOn obtained itemsSeen = true

#rejected "Court of appeals: the items were admissible" :
  excludedOn obtained itemsSeen = false

end Cases.C2945763
