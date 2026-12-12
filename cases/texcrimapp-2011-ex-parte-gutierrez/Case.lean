import TxLaw.Cases.Harness
import TxLaw.Rules.CR.DnaTesting
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.DnaTesting

/-! The facts of `cases/texcrimapp-2011-ex-parte-gutierrez/case.md`, formalized. -/

namespace Cases.ExParteGutierrez

#date "the motion was filed" (date 2010 6 1)
def filed : Day := date 2010 6 1

/-- Scrapings from under the victim's fingernails, untested; testing was
available before trial and not sought. -/
def scrapings : Motion :=
  { filed := filed, item := {},
    existsAndTestable := true, chainOfCustody := true, likelyHasBiologicalMaterial := true,
    againstIdentity := [.other], percentNotConvicted := 0 }

/-- The single loose hair, never recovered as evidence. -/
def hair : Motion := { scrapings with existsAndTestable := false }

#rules scrapings

#claim "Testing was available and forgone: the item does not qualify under former art. 64.01(b)(1)" :
  (versionOn filed).map (eligibleIn · scrapings.item) = some false

#claim "Identity was not an issue" :
  identityIssue scrapings.againstIdentity scrapings.exclusionWouldProveInnocence = false

#claim "No testing of the fingernail scrapings" :
  (versionOn filed).map (mustOrderIn · scrapings) = some false

#claim "No testing of the loose hair" :
  (versionOn filed).map (mustOrderIn · hair) = some false

#rejected "Appellant: testing should be ordered because results might make him ineligible for death" :
  (versionOn filed).map (mustOrderIn · scrapings) = some true

end Cases.ExParteGutierrez
