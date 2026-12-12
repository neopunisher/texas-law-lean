import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C10863885

#date "the new trial was granted" (date 2023 12 19)

def newTrialGranted : Day := date 2023 12 19

def newTrialOrder : Order := { kind := .grantsNewTrial }

/-- The first notice, signed by the elected district attorney. -/
def firstNotice : Notice := { filed := date 2024 1 5, signer := .prosecutingAttorney }

#rules newTrialOrder firstNotice newTrialGranted

#claim "The notice of 5 January 2024 invoked the court of appeals' jurisdiction" :
  mayAppeal newTrialGranted newTrialOrder firstNotice = true

#claim "The last day to file was 8 January 2024" :
  lastDayToAppeal newTrialGranted = date 2024 1 8

end Cases.C10863885
