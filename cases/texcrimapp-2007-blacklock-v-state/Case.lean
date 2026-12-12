import TxLaw.Cases.Harness
import TxLaw.Rules.CR.DnaTesting
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.DnaTesting

/-! The facts of `cases/texcrimapp-2007-blacklock-v-state/case.md`, formalized. -/

namespace Cases.BlacklockVState

#date "the motion was filed" (date 2005 6 1)
def filed : Day := date 2005 6 1

/-- Semen from the victim's vaginal smears, tested before the 1995 trial without
result on identity. -/
def smears : Motion :=
  { filed := filed,
    item := { previouslyTested := true, newerTechniqueMoreProbative := true },
    existsAndTestable := true, chainOfCustody := true, likelyHasBiologicalMaterial := true,
    againstIdentity := [.other],  -- the victim knew him and identified him
    exclusionWouldProveInnocence := true, percentNotConvicted := 51 }

#rules smears

#claim "The motion is read under the 2003 text" : versionOn filed = some .v2003

#claim "CCA: identity is an issue although the victim knew him and identified him" :
  identityIssue smears.againstIdentity smears.exclusionWouldProveInnocence = true

#rejected "Court of appeals: identity was not an issue" :
  identityIssue smears.againstIdentity smears.exclusionWouldProveInnocence = false

#claim "CCA: he is entitled to testing" :
  (versionOn filed).map (mustOrderIn · smears) = some true

end Cases.BlacklockVState
