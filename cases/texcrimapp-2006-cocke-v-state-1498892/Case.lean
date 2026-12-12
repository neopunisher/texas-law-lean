import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! Cocke v. State, No. PD-1351-05 (Tex. Crim. App. 2006). See case.md. -/

namespace Cases.C1498892

open TxLaw.Rules.CR.StatementsAndSuppression

#date "the burglary was committed" (date 2003 5 1)

/-- Bundrant: got two of the rifles as "rent" after appellant already had them,
suspected the truck might be stolen, took no part in the burglary, did not know
the rifles were stolen. Not charged. -/
def bundrant : Witness :=
  { chargedSameOrLesser := false, affirmativeAct := false, sharedIntent := false,
    onlyPresentKnewOrHelpedAfter := true }

/-- Sneed: bought a rifle and a handgun below market value from appellant after
appellant already had them, took no part in the burglary, did not know they were
stolen. Not charged. -/
def sneed : Witness :=
  { chargedSameOrLesser := false, affirmativeAct := false, sharedIntent := false,
    onlyPresentKnewOrHelpedAfter := true }

#rules bundrant
#rules sneed

#claim "Bundrant is not an accomplice as a matter of law or of fact" :
  accompliceStatus bundrant = .notAccomplice

#claim "Sneed is not an accomplice as a matter of law or of fact" :
  accompliceStatus sneed = .notAccomplice

#claim "No accomplice-witness instruction on Bundrant was due" :
  accompliceCharge bundrant = .none

#claim "No accomplice-witness instruction on Sneed was due" :
  accompliceCharge sneed = .none

#rejected "Court of appeals (reversed): the evidence raised the accomplice instruction" :
  accompliceCharge bundrant ≠ .none ∨ accompliceCharge sneed ≠ .none

end Cases.C1498892
