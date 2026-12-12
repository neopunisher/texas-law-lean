import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-2015-state-v-jackson-2950344/case.md`, formalized. -/

namespace Cases.C2950344

#date "the car was stopped" (date 2011 12 12)
def obtained : Day := date 2011 12 12

/-- The warrantless GPS tracking of the car. -/
def gpsTracking : Evidence := { act := .vehicleSearch }

/-- The drugs and confession: from the tracking, but after Jackson's own speeding
was verified, with no flagrant misconduct. -/
def drugsAndConfession : Evidence :=
  { gpsTracking with interveningEvent := true, flagrantMisconduct := false }

#rules gpsTracking obtained
#rules drugsAndConfession obtained

#claim "The GPS tracking without a warrant was a violation" :
  violation gpsTracking = true

#claim "The taint had dissipated: the drugs and confession are not excluded" :
  excludedOn obtained drugsAndConfession = false

#rejected "Court of appeals: the drugs and confession are excluded" :
  excludedOn obtained drugsAndConfession = true

end Cases.C2950344
