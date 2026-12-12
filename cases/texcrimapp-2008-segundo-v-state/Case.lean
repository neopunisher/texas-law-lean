import TxLaw.Cases.Harness
import TxLaw.Rules.CR.DnaTesting
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.DnaTesting

/-! The facts of `cases/texcrimapp-2008-segundo-v-state/case.md`, formalized. -/

namespace Cases.SegundoVState

#date "the blood sample was taken" (date 2000 2 28)

def inmate : Person := { confinedTdcj := true }

/-- His parole has expired: none of the events that require expunction. -/
def afterSupervision : RecordEvents := {}

#rules inmate
#rules afterSupervision

#claim "A sample is required of a person confined by TDCJ" : sampleUnder148 inmate = true

#claim "Nothing requires expunging the record when supervision ends" :
  mustExpunge afterSupervision = false

#claim "Using the profile to investigate an old offense is a database purpose" :
  permittedUse .investigationExclusionOrProsecutionOrDefense = true

end Cases.SegundoVState
