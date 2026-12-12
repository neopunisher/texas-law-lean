import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1990-haggins-v-state-1725945/case.md`,
formalized. -/

namespace Cases.C1725945

open PE.CulpabilityAndParties

#date "the case was decided (the day of the offense is not in the opinion)" (date 1990 3 21)

/-- Injury to a child is "a result-oriented crime" (*Alvarado*, *Beggs*, as the
opinion restates them). -/
def injuryToChild : List Element := [.result]

/-- What the charge given let the jury use: all of § 6.03(a) and (b). -/
def given : List (Culpability × Element) :=
  [(.intentional, .nature), (.intentional, .result),
   (.knowing, .nature), (.knowing, .circumstances), (.knowing, .result)]

/-- What Haggins asked for: the result only. -/
def requested : List (Culpability × Element) := [(.intentional, .result), (.knowing, .result)]

/-- The route the opinion singles out: aware that circumstances exist, not that
the injury was reasonably certain. -/
def awareOfCircumstancesOnly : Mind := { aware := true }

#rules awareOfCircumstancesOnly PE.CulpabilityAndParties.Element.circumstances

#claim "The requested definitions, limited to the result, were proper" :
  requested.all (fun (c, e) => chargeDefinitionProper injuryToChild c e) = true

#rejected "court of appeals: quoting all of § 6.03(a) and (b) was not error" :
  given.all (fun (c, e) => chargeDefinitionProper injuryToChild c e) = true

#claim "Knowingly as to circumstances did not belong in the charge" :
  chargeDefinitionProper injuryToChild .knowing .circumstances = false

#claim "Awareness of circumstances is not knowledge as to the result" :
  meets .knowing .circumstances awareOfCircumstancesOnly = true ∧
    meets .knowing .result awareOfCircumstancesOnly = false

end Cases.C1725945
