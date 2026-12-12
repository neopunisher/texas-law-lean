import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

namespace Cases.C1717180

#date "the trial" (date 1966 2 3)

def trial : Proceeding :=
  { felony := true, courtOfRecord := true, pleaOfGuilty := true, juryWaived := false }

#rules trial

def justiceOrMunicipalMisdemeanor : Bool := false
def juryTrial : Bool := true
def pleaNotGuilty : Bool := false

#claim "Art. 37.07's two-stage procedure does not apply to a plea of guilty before a jury" :
  bifurcated justiceOrMunicipalMisdemeanor juryTrial pleaNotGuilty = false

#claim "Art. 26.14 required a jury to assess punishment, none having been waived" :
  s2614 trial = some true

#rejected "Trial court: punishment was tried separately under art. 37.07" :
  bifurcated justiceOrMunicipalMisdemeanor juryTrial pleaNotGuilty = true

end Cases.C1717180
