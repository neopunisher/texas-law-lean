import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1992-hamilton-v-state-1532345/case.md`, formalized. -/

namespace Cases.C1532345

open CR.StatementsAndSuppression

#date "the arrest and search" (date 1986 5 5)
def obtained : Day := date 1986 5 5

/-- Driving on the wrong side of the road, seen by the officers. -/
def arrest : CR.AppealsArrestAndStrikes.Arrest :=
  { peaceOfficer := true, offense := .classC, perceived := .theOffense }

def stop : Evidence := { act := .stop, sawTrafficViolation := true, offenseInView := true }

/-- The search of the sunglass case, incident to the arrest. -/
def search : Evidence :=
  { act := .personSearch,
    incidentToLawfulArrest := CR.AppealsArrestAndStrikes.authorized1401 arrest }

/-- The same on Hamilton's theory: the arrest was made to look into a car theft. -/
def searchOnPretextTheory : Evidence := { search with flagrantMisconduct := true }

#rules search
#rules arrest

#claim "The traffic stop was justified" :
  justified stop = true

#claim "Warrantless arrest for a traffic offense in view was authorized" :
  CR.AppealsArrestAndStrikes.authorized1401 arrest = true

#claim "The amphetamine was not excluded" :
  excludedOn obtained search = false

#claim "Nor on the pretext theory" :
  excludedOn obtained searchOnPretextTheory = false

#claim "No art. 38.23 instruction on pretext arrest was due" :
  instruction3823On obtained search searchOnPretextTheory true = false

#rejected "Court of appeals: the pretext instruction was required" :
  instruction3823On obtained search searchOnPretextTheory true = true

end Cases.C1532345
