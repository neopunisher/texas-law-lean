import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

namespace Cases.C2459930

#date "the plea was taken (stand-in; not stated)" (date 1994 1 1)
def pleaDay : Day := date 1994 1 1

def elements : List String :=
  ["specific intent to commit murder", "act beyond mere preparation that failed to kill"]

/-- The stipulation: the witnesses would testify that he committed every
allegation of the indictment. The plea of no contest is listed beside it. -/
def stipulation : Evidence := { form := .writtenStipulation, covers := elements }
def plea : Evidence := { form := .pleaItself, covers := elements }

def conviction : Conviction := { elements := elements, evidence := [stipulation, plea] }

#rules conviction pleaDay

#claim "The stipulated testimony is sufficient evidence under art. 1.15" :
  evidenceSatisfied conviction pleaDay = true

#rejected "Court of appeals: a stipulation that does not concede the truth of the testimony is inadequate" :
  evidenceSatisfied conviction pleaDay = false

end Cases.C2459930
