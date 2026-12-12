import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

namespace Cases.C1872693

#date "the plea was taken (stand-in; not stated)" (date 2005 1 1)

/-- The only waiver of confrontation is the art. 1.15 sentence in the plea
papers; no separate one for punishment. -/
def separateWaiver : Bool := false

/-- He pleaded guilty before the judge. -/
def beforeJury : Bool := false

def charge : Charge := .felony
def pleaDay : Day := date 2005 1 1

#rules charge pleaDay

#claim "The art. 1.15 waiver made with the plea did not waive confrontation at punishment" :
  confrontationWaivedAtPunishment separateWaiver = false

#claim "Art. 1.15 applied to the guilt stage of this plea to the court" :
  needsEvidence .felony beforeJury = true

#claim "Art. 1.15 has no application where a jury finds guilt" :
  needsEvidence .felony true = false

#rejected "Court of appeals: the written waiver applied at the punishment hearing" :
  confrontationWaivedAtPunishment separateWaiver = true

end Cases.C1872693
