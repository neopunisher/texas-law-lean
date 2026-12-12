import TxLaw.Cases.Harness
import TxLaw.Rules.CR.DnaTesting
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.DnaTesting

/-! The facts of `cases/texcrimapp-2017-reed-v-state/case.md`, formalized. -/

namespace Cases.ReedVState

#date "the motion was filed" (date 2014 7 14)
def filed : Day := date 2014 7 14

def condoms : Motion :=
  { filed := filed, item := {},
    existsAndTestable := true, chainOfCustody := true, likelyHasBiologicalMaterial := true,
    percentNotConvicted := 0, madeToDelay := true }

/-- A trial exhibit kept unpackaged and handled without gloves. -/
def exhibit : Motion := { condoms with chainOfCustody := false }

#rules condoms

#claim "The unpackaged exhibits fail the chain of custody step" :
  (versionOn filed).map (findingsA1 · exhibit) = some false

#claim "The condoms pass the findings of art. 64.03(a)(1)" :
  (versionOn filed).map (findingsA1 · condoms) = some true

#claim "He did not make the showing of art. 64.03(a)(2)" : showingA2 condoms = false

#claim "No testing of the condoms" : (versionOn filed).map (mustOrderIn · condoms) = some false

#claim "No testing of the exhibits" : (versionOn filed).map (mustOrderIn · exhibit) = some false

/-- The same motion, not for delay: the failed acquittal showing still bars it. -/
def noDelay : Motion := { condoms with madeToDelay := false }

/-- The same motion with a strong showing: the delay finding still bars it. -/
def strongShowing : Motion := { condoms with percentNotConvicted := 90 }

#claim "The acquittal finding alone bars testing" :
  (versionOn filed).map (mustOrderIn · noDelay) = some false

#claim "The delay finding alone bars testing" :
  (versionOn filed).map (mustOrderIn · strongShowing) = some false

end Cases.ReedVState
