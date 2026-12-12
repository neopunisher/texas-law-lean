import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-2012-in-re-state-ex-rel-tharp-2945797/case.md`,
formalized. -/

namespace Cases.C2945797

#date "the plea was entered before the jury (stand-in)" (date 2012 6 1)
def pleaded : Day := date 2012 6 1

/-- Felony DWI, plea of guilty; the State refused to consent to a jury waiver. -/
def waiver : Waiver :=
  { charge := .felony, pleadingGuilty := true, stateAgreed := false, stateSigned := false,
    stateFiledBeforePlea := false }

#rules waiver pleaded

#claim "No waiver under art. 1.13 without the State's consent" :
  validWaiver waiver pleaded = false

#claim "The judge may not take the case (here punishment) from the jury" :
  mayTryWithoutJury waiver pleaded = false

#claim "A plea of guilty before the jury makes the trial unitary: no bifurcation" :
  TxLaw.Rules.CR.JuryChargeAndPunishment.bifurcated false true false = false

#rejected "Trial judge: he may assess punishment although the State refuses a jury waiver" :
  mayTryWithoutJury waiver pleaded = true

end Cases.C2945797
